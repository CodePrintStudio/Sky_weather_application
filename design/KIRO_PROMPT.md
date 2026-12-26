# Build SKYSCAPE with Flutter and Dart

You are my senior Flutter engineer. Build an Instagram-ready weather showcase from the **actual supplied PNG and GLB assets and UI references**, not a generic dashboard. Start by inspecting the repository and the files in this kit. Preserve existing project files unless necessary; do not overwrite unrelated work.

## Goal and visual direction
SKYSCAPE is a tactile, dark navy weather experience with a floating miniature Kuala Lumpur city. The sunny, cloudy, storm and night experience should feel like a premium 3D product showcase, while all functional text remains accessible and live. The supplied city scenes are for sunny, cloudy, rain (thunderstorm) and clear night; do not invent an additional sunrise asset. Start with the sunny home reference. Match `design/home_sunny.png` and `design/forecast.png` precisely in composition.

## MVP screens
1. **Today:** top safe area, wordmark, city name and location/search; very prominent current temperature, weather label, feels-like, high/low; 3D city hero; subtle "3D WEATHER VIEW" interaction label; a horizontal 5-cell hourly strip; three atmosphere cards (humidity, wind and UV); persistent Today / Forecast / Places navigation. Make the hero a real image widget, not a background screenshot.
2. **Forecast:** weekly title, next-day summary, storm miniature, seven-day rows with low/high temperatures and range bars. Use native scroll, responsive text sizing and the same typography/rounded cards as Today.
3. **Places:** match `design/places.png`: a city picker with search and saved places. Keep this functional but simple; default Kuala Lumpur and use local mock cities for demo. Explain offline sample status. Avoid unnecessary permissions or accounts.

## Assets and theme
- Read `design/tokens.json` and `design/demo_weather.json`; use consistent palette/theme tokens.
- PNGs map: sunny = `assets/images/kl_sunny.png`, rain = `assets/images/kl_rain.png`, cloudy = `assets/images/kl_cloudy.png`, night = `assets/images/kl_night.png`. They already have transparency, so use BoxFit.contain in a constrained area. Do not remove alpha, scale unevenly, or redraw the city.
- Files `assets/models/kl_*.glb` are glTF models (Y-up, PBR, geometry only; no animations). Optional 3D hero: after verifying package compatibility, render one model locally, camera orbit locked to a comfortable range, use the corresponding PNG as placeholder/fallback. Do not download or require an untested dependency just for MVP. The four-state PNG implementation is required first; real-time 3D is a clearly separate enhancement.
- Use the bundled Space Grotesk (display) and DM Sans (UI) regular/bold fonts from assets/fonts/, retaining their OFL notices; register in pubspec.yaml as shown in README.
- Layout baseline 390 × 844 logical pixels. Use SafeArea, LayoutBuilder / responsive sizing, vertical scrolling, and 16–24 logical px spacing. No absolute-positioned coordinates for content outside the hero.
- Recreate weather icons with simple vector/CustomPainter or existing Flutter iconography. Temperature is visually largest; never bake UI text into a PNG.

## Motion
- On first load, animate hero opacity 0→1 and vertical offset 12→0 over 550 ms, easeOutCubic.
- When the preview condition is switched, cross-fade hero + background (450–650 ms), stagger forecast cards by ~50 ms, update all displayed sample values together. A hidden developer preview selector or clearly marked demo controls are fine.
- Use a subtle slow floating hero (-4 to +4 logical pixels, 4–5 s cycle). Do not rotate a raster as if it is a 3D model; when using GLB implement orbit only through the actual renderer.
- Rain overlay optional in Flutter CustomPainter: small translucent falling drops constrained to hero; no lightning flicker more than gentle single transition.
- Respect media accessibility reduced-motion settings and pause continuous animations when hidden/backgrounded. Target 60 fps; wrap hero in RepaintBoundary and avoid rebuilding the entire screen every tick.

## Architecture
- Use Dart null safety and a clear feature-based structure. Prefer existing project state management; otherwise use BLoC/Cubit or a simple notifier, with immutable WeatherSnapshot.
- Separate presentation, repository and models. WeatherRepository interface with MockWeatherRepository first. Use typed hourly/weekly data, units, state and loading/error handling.
- Add real weather only once mock UI is verified. If adding a provider, verify official API terms, attribution, current endpoint and availability; no secret committed into code. Location permissions must be optional with city selection fallback.
- Add accessibility semantics, adequate contrast, scalable text, sensible empty/error/retry states.
- No paid APIs, tracking, sign-up, store publishing or real geolocation request without a separate clear requirement.

## Acceptance checks
- `flutter analyze` clean; unit tests for weather mapping, model parsing, temperature/range labels; widget tests for weather condition and tab switching, error fallback, small viewport and large text.
- All four PNG heroes load from bundled assets offline. No broken images, overflow or unreadable text. Test iOS and Android as available; report untested devices.
- Capture screenshots of the runnable app for Today sunny, Today storm and Forecast. Verify compared to UI references.
- Give me a concise summary of changes, run commands and actual test result. Do not claim tests were executed unless they were.

## Portfolio reel
Record in portrait. Hook: "I built weather you can explore with Flutter." 0–3 sec: city appears / 29°. 3–7 sec: show sunny → cloudy → rain transition. 7–11 sec: night mode, then swipe hourly strip. 11–15 sec: Forecast and app name. Use truthful demo labels; use your own original or platform-authorized audio.
