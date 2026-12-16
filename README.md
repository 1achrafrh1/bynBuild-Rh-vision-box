# Vision Box

Flutter Android app that displays a floating YouTube screen with flat/stereo VR modes, camera passthrough, device orientation and optional on-device hand tracking.

## Build
Push this repository to GitHub, then open **Actions → Build Vision Box APK** and run the workflow (or push to `main`/`master`). Download `vision-box-release-apk` from the workflow artifacts.

## Notes
- Internet is required for YouTube and for loading MediaPipe's WASM/model assets. No API key or custom server is used.
- Camera access is requested only when selecting room passthrough or hand tracking.
- YouTube playback is embedded and subject to YouTube's playback, login, ads and regional restrictions.
- Search opens YouTube's own results page inside the app; choosing a standard YouTube watch result returns to the floating player automatically. A share URL can also be pasted.
- Stereo mode duplicates the complete application interface into left and right eye views; the right-side YouTube player is muted to avoid doubled audio. Actual depth/3D is not synthesized from ordinary 2D videos.
- Hand pinch uses thumb-index distance relative to palm size: close fingers to press, keep them together to hold/drag the floating screen, and separate them to release. A custom bottom seek bar supports pinch-and-drag seeking; this avoids trying to inject gestures into YouTube’s cross-origin iframe controls.
- Hand tracking uses the rear camera. It runs locally on-device after downloading the MediaPipe runtime/model.
