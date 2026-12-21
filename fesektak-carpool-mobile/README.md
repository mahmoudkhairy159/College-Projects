# Fe Sektak mobile app

Drivers offer rides and passengers request seats. The Flutter app connects to the [Laravel API](../fesektak-carpool-api/) for profiles, booking, notifications, location updates and reviews.

## Local setup

Use Flutter 3.50.3 with Dart 3.14.3. Android builds require JDK 17 and the Android SDK. The minimum Android API level is 24. For iOS 15 or later use macOS, Xcode and CocoaPods. Run `flutter pub get` in this directory. The Android debug build uses the emulator's host address at `http://10.0.2.2:8000/api/` by default. Start the API locally with `php artisan serve` before running the app.

- For Android Maps, supply a platform-restricted key in place of `YOUR_GOOGLE_MAPS_API_KEY` in `android/app/src/main/AndroidManifest.xml`. The iOS target uses `ios/Runner/AppDelegate.swift`. Keep actual values out of commits.
- For driver tracking, set `PUSHER_APP_KEY` and `PUSHER_APP_CLUSTER` with Flutter's `--dart-define` flags. Match the backend cluster. The default cluster is `eu`. Only the backend uses the Pusher secret.
- For physical devices or iOS, set `API_BASE_URL` to a reachable HTTPS test endpoint ending in `/api/`. Use disposable data in a private test environment. The app stores the Laravel Sanctum token in secure storage. Sign in again after upgrading or when the 30-day token expires. Driver tracking uses a private channel for each ride. Only the driver and accepted passengers can subscribe.

~~~sh
flutter run --dart-define=API_BASE_URL=https://example.test/api/ --dart-define=PUSHER_APP_KEY=your-client-key --dart-define=PUSHER_APP_CLUSTER=eu
~~~

## Checks

~~~sh
flutter analyze
flutter test
flutter build bundle
python integration/run.py
~~~

The last command requires Python 3.8+, Flutter and PHP 8.4 on PATH, PDO SQLite, and `composer install` in the sibling API project. It starts Laravel on a temporary loopback port, creates an isolated SQLite database and runs the Flutter HTTP clients through a booking and cancellation. Use a checkout without cached Laravel configuration. Email and external broadcasting are disabled for this run.

The default bundle check requires the Android SDK. For a portable check of assets and Dart compilation without an Android SDK, use `flutter build bundle --target-platform=linux-x64`. This does not produce an APK or exercise mobile plugins. Native builds still require an Android SDK or macOS with Xcode. Check camera, location permission prompts, Maps, Pusher and photo selection on a configured device.

<h1>First Login</h1>
<img src="./blob/1.jpg" width="300">

<h1>Don't have account?</h1>
<p>
<img src="./blob/2.jpg" width="300">
<img src="./blob/3.jpg" width="300">
</p>

<h1>Profile</h1>
<p>
<img src="./blob/6.jpg" width="300">
<img src="./blob/7.jpg" width="300">
</p>

<h1>Home</h1>
<p>
<img src="./blob/4.jpg" width="300">
<img src="./blob/5.jpg" width="300">
</p>

<h1>Now create a request</h1>
<p>
<img src="./blob/8.jpg" width="300">
<img src="./blob/9.jpg" width="300">
<img src="./blob/10.jpg" width="300">
<img src="./blob/11.jpg" width="300">
</p>

<h1>On the other hand For the driver</h1>
<p>
<img src="./blob/28.jpg" width="300">
<img src="./blob/29.jpg" width="300">
</p>

<h1>Access requests and catch up a ride</h1>
<p>
<img src="./blob/12.jpg" width="300">
<img src="./blob/13.jpg" width="300">
<img src="./blob/14.jpg" width="300">
</p>

<h1>On the other side</h1>
<p>
<img src="./blob/15.jpg" width="300">
<img src="./blob/16.jpg" width="300">
</p>

<h1>Rides</h1>
<p>
<img src="./blob/17.jpg" width="300">
<img src="./blob/18.jpg" width="300">
<img src="./blob/19.jpg" width="300">
</p>

<h1>Now we are on</h1>
<p>
<img src="./blob/20.jpg" width="300">
<img src="./blob/21.jpg" width="300">
</p>


<h1>Tracking user</h1>
<p>
<img src="./blob/22.jpg" width="300">
<img src="./blob/23.jpg" width="300">
<img src="./blob/24.jpg" width="300">
</p>

<h1>Now looking for my destination</h1>
<p>
<img src="./blob/25.jpg" width="300">
<img src="./blob/26.jpg" width="300">
</p>

<h1>Time to review the driver</h1>
<p>
<img src="./blob/27.jpg" width="300">
</p>

<h1>On the other hand For the driver</h1>
<p>
<img src="./blob/30.jpg" width="300">
<img src="./blob/31.jpg" width="300">
</p>
