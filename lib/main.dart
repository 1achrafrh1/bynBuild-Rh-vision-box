import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:permission_handler/permission_handler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final html = await rootBundle.loadString('web/index.html');
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(VisionBoxApp(html: html));
}

class VisionBoxApp extends StatelessWidget {
  const VisionBoxApp({super.key, required this.html});
  final String html;

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Vision Box',
        theme: ThemeData.dark(useMaterial3: true).copyWith(
          scaffoldBackgroundColor: const Color(0xff05070b),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xff65d9ff),
            brightness: Brightness.dark,
          ),
        ),
        home: CinemaPage(html: html),
      );
}

class CinemaPage extends StatefulWidget {
  const CinemaPage({super.key, required this.html});
  final String html;

  @override
  State<CinemaPage> createState() => _CinemaPageState();
}

class _CinemaPageState extends State<CinemaPage> {
  InAppWebViewController? controller;
  bool loading = true;
  String? error;
  String? pendingVideoId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: false,
        child: Stack(
          children: [
            InAppWebView(
              initialData: InAppWebViewInitialData(
                data: widget.html,
                baseUrl: WebUri('https://localhost/'),
                mimeType: 'text/html',
                encoding: 'utf-8',
              ),
              initialSettings: InAppWebViewSettings(
                javaScriptEnabled: true,
                mediaPlaybackRequiresUserGesture: false,
                allowsInlineMediaPlayback: true,
                iframeAllow: 'camera; microphone; autoplay; gyroscope; accelerometer',
                iframeAllowFullscreen: true,
                supportZoom: false,
                transparentBackground: true,
                allowsBackForwardNavigationGestures: false,
                useShouldOverrideUrlLoading: true,
                domStorageEnabled: true,
                databaseEnabled: true,
                thirdPartyCookiesEnabled: true,
                safeBrowsingEnabled: true,
              ),
              onWebViewCreated: (c) => controller = c,
              onPermissionRequest: (c, request) async {
                final needsCamera = request.resources
                    .contains(PermissionResourceType.CAMERA);
                if (needsCamera) {
                  final result = await Permission.camera.request();
                  if (!result.isGranted) {
                    return PermissionResponse(
                      resources: request.resources,
                      action: PermissionResponseAction.DENY,
                    );
                  }
                }
                return PermissionResponse(
                  resources: request.resources,
                  action: PermissionResponseAction.GRANT,
                );
              },
              onLoadStart: (c, url) => setState(() {
                loading = true;
                error = null;
              }),
              onLoadStop: (c, url) async {
                setState(() => loading = false);
                final id = pendingVideoId;
                if (id != null) {
                  pendingVideoId = null;
                  await c.evaluateJavascript(source: "window.visionPlay && window.visionPlay('$id');");
                }
              },
              onReceivedError: (c, request, e) {
                if (request.isForMainFrame ?? false) {
                  setState(() {
                    loading = false;
                    error = 'تعذر تحميل واجهة التطبيق. تحقق من اتصال الإنترنت ثم أعد المحاولة.';
                  });
                }
              },
              shouldOverrideUrlLoading: (c, action) async {
                final raw = action.request.url?.toString();
                final uri = raw == null ? null : Uri.tryParse(raw);
                if (uri == null) return NavigationActionPolicy.CANCEL;
                if (uri.host.contains('youtube.com') &&
                    (uri.path == '/watch' || uri.path.startsWith('/shorts/'))) {
                  final id = uri.queryParameters['v'] ??
                      (uri.path.startsWith('/shorts/') ? (uri.path.split('/').length > 2 ? uri.path.split('/')[2] : null) : null);
                  if (id != null && RegExp(r'^[\w-]{11}$').hasMatch(id)) {
                    pendingVideoId = id;
                    await c.loadData(
                      data: widget.html,
                      baseUrl: WebUri('https://localhost/'),
                      mimeType: 'text/html',
                      encoding: 'utf-8',
                    );
                  }
                  return NavigationActionPolicy.CANCEL;
                }
                if (uri.scheme != 'file' && uri.scheme != 'https' &&
                    uri.scheme != 'http' && uri.scheme != 'about') {
                  return NavigationActionPolicy.CANCEL;
                }
                return NavigationActionPolicy.ALLOW;
              },
            ),
            if (loading)
              const Center(
                child: CircularProgressIndicator(color: Color(0xff65d9ff)),
              ),
            if (error != null)
              Positioned.fill(
                child: ColoredBox(
                  color: const Color(0xff05070b),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.wifi_off_rounded, size: 48),
                          const SizedBox(height: 16),
                          Text(error!, textAlign: TextAlign.center),
                          const SizedBox(height: 18),
                          FilledButton(
                            onPressed: () => controller?.reload(),
                            child: const Text('إعادة المحاولة'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
