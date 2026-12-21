# Fe Sektak

## Local regression tests

Use PHP 7.4 with PDO SQLite, GD, Fileinfo, mbstring and the extensions required by Composer. From this directory, run the following in a clean development checkout with no cached Laravel configuration.

~~~sh
composer install
php vendor/bin/phpunit
~~~

The test configuration selects an in-memory SQLite database and an in-memory mail transport. The feature tests exercise registration, verification, login, profile uploads, ride matching, booking, cancellation, notifications, reviews, location event dispatch and web forms. They require no live mail or Pusher account. Run only with disposable test data. This coursework uses legacy dependencies and should stay in an isolated development environment.

## Run locally

Copy `.env.example` to `.env` and configure an empty development database, local mail transport and any Pusher settings. Run `php artisan key:generate`, `php artisan migrate`, `php artisan storage:link` and `php artisan serve`. Keep the server on loopback. For the mobile integration test, see the [Flutter instructions](../fesektak-carpool-mobile/README.md).

The original API accepts client-supplied user IDs and broadcasts locations over public channels. Use synthetic data only. Review `composer audit --locked` and plan a supported framework upgrade before considering deployment.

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
