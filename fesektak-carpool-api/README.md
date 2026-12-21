# Fe Sektak

## Local regression tests

Use PHP 8.4 or 8.5 and Composer 2 with PDO SQLite, GD, Fileinfo, mbstring and the extensions required by Composer. From this directory, run the following in a clean development checkout with no cached Laravel configuration.

~~~sh
composer install
composer audit --locked
php vendor/bin/phpunit
~~~

The test configuration selects an in-memory SQLite database and an in-memory mail transport. The feature tests exercise registration, verification, login, profile uploads, ride matching, booking, cancellation, notifications, reviews, location event dispatch and web forms. They require no live mail or Pusher account. Run only with disposable test data. Private channel tests use synthetic credentials and sign authorizations locally.

## Run locally

For a new installation, copy `.env.example` to `.env`, configure an empty development database and set `APP_URL` to the server URL. Run `php artisan key:generate`, `php artisan migrate`, `php artisan storage:link` and `php artisan serve`. Keep the development server on loopback. The example environment writes verification mail to local logs and disables broadcasting. Do not share verification links or test logs.

For an existing installation, back up the database first. Keep your existing `APP_KEY`, review the mail and broadcast settings, install the locked dependencies and run `php artisan migrate`. The additional migration creates Sanctum's personal access token table. The migration leaves existing user, ride and booking records in place. Previous mobile sessions need a fresh sign-in.

## Web assets

Run `npm ci` and `npm run build` with Node.js 24 to rebuild Bootstrap 5, Sass and JavaScript in `public/css/app.css` and `public/js/app.js`. Run `npm audit` to check the locked packages.

## Mobile API

Laravel 13 uses Sanctum for the mobile client. Send `Accept: application/json` with API requests. Registration, signed email verification and login are public. Send the email and password to `POST /api/login` in the request body. A verified login returns `user` and `token`. Send `Authorization: Bearer <token>` on subsequent calls. Tokens expire after 30 days. `POST /api/logout` revokes the current token. Mobile clients should return to sign-in on HTTP 401. Use HTTPS outside isolated local tests.

For live driver updates, set `BROADCAST_DRIVER=pusher` and configure the Pusher app ID, key, secret and cluster on the server. Keep the secret on the server. The driver and accepted passengers can authorize a subscription to `private-ride.{id}` via `POST /api/broadcasting/auth`. See the [Flutter instructions](../fesektak-carpool-mobile/README.md) for the client configuration and integration checks.

<h1>First Login</h1>
<img src="../fesektak-carpool-mobile/blob/1.jpg" width="300">

<h1>Don't have account?</h1>
<p>
<img src="../fesektak-carpool-mobile/blob/2.jpg" width="300">
<img src="../fesektak-carpool-mobile/blob/3.jpg" width="300">
</p>

<h1>Profile</h1>
<p>
<img src="../fesektak-carpool-mobile/blob/6.jpg" width="300">
<img src="../fesektak-carpool-mobile/blob/7.jpg" width="300">
</p>

<h1>Home</h1>
<p>
<img src="../fesektak-carpool-mobile/blob/4.jpg" width="300">
<img src="../fesektak-carpool-mobile/blob/5.jpg" width="300">
</p>

<h1>Now create a request</h1>
<p>
<img src="../fesektak-carpool-mobile/blob/8.jpg" width="300">
<img src="../fesektak-carpool-mobile/blob/9.jpg" width="300">
<img src="../fesektak-carpool-mobile/blob/10.jpg" width="300">
<img src="../fesektak-carpool-mobile/blob/11.jpg" width="300">
</p>

<h1>On the other hand For the driver</h1>
<p>
<img src="../fesektak-carpool-mobile/blob/28.jpg" width="300">
<img src="../fesektak-carpool-mobile/blob/29.jpg" width="300">
</p>

<h1>Access requests and catch up a ride</h1>
<p>
<img src="../fesektak-carpool-mobile/blob/12.jpg" width="300">
<img src="../fesektak-carpool-mobile/blob/13.jpg" width="300">
<img src="../fesektak-carpool-mobile/blob/14.jpg" width="300">
</p>

<h1>On the other side</h1>
<p>
<img src="../fesektak-carpool-mobile/blob/15.jpg" width="300">
<img src="../fesektak-carpool-mobile/blob/16.jpg" width="300">
</p>

<h1>Rides</h1>
<p>
<img src="../fesektak-carpool-mobile/blob/17.jpg" width="300">
<img src="../fesektak-carpool-mobile/blob/18.jpg" width="300">
<img src="../fesektak-carpool-mobile/blob/19.jpg" width="300">
</p>

<h1>Now we are on</h1>
<p>
<img src="../fesektak-carpool-mobile/blob/20.jpg" width="300">
<img src="../fesektak-carpool-mobile/blob/21.jpg" width="300">
</p>


<h1>Tracking user</h1>
<p>
<img src="../fesektak-carpool-mobile/blob/22.jpg" width="300">
<img src="../fesektak-carpool-mobile/blob/23.jpg" width="300">
<img src="../fesektak-carpool-mobile/blob/24.jpg" width="300">
</p>

<h1>Now looking for my destination</h1>
<p>
<img src="../fesektak-carpool-mobile/blob/25.jpg" width="300">
<img src="../fesektak-carpool-mobile/blob/26.jpg" width="300">
</p>

<h1>Time to review the driver</h1>
<p>
<img src="../fesektak-carpool-mobile/blob/27.jpg" width="300">
</p>

<h1>On the other hand For the driver</h1>
<p>
<img src="../fesektak-carpool-mobile/blob/30.jpg" width="300">
<img src="../fesektak-carpool-mobile/blob/31.jpg" width="300">
</p>
