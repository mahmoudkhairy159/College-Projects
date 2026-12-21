<?php

use Illuminate\Support\Facades\Route;

Route::namespace('api')->group(function () {
    Route::post('/login', 'UserController@login')->middleware('throttle:10,1');
    Route::post('/register', 'UserController@register');
    Route::get('email/verify/{id}', 'VerificationController@verify')->name('verification.verify');
});

Route::namespace('api')->middleware('auth:sanctum')->group(function () {
    Route::post('/logout', 'UserController@logout');
    Route::post('email/resend', 'VerificationController@resend')->name('verification.resend');
    Route::get('/notifications', 'NotificationController@showNotifications');
    Route::get('/getUnReadNotificationsCount', 'NotificationController@getUnReadNotificationsCount');
    Route::post('/review', 'UserController@calcUserTotalReview');
    Route::get('/user', 'UserController@getById');
    Route::put('/user', 'UserController@edit');
    Route::delete('/user', 'UserController@destroy');
    Route::post('updateProfilePicture', 'UserController@updateProfilePicture');


    Route::get('/allRequests', 'RequestsController@index');
    Route::post('/request', 'RequestsController@store');
    Route::put('/sendRequest', 'RequestsController@sendRequest');
    Route::put('/request', 'RequestsController@update');
    Route::delete('/request', 'RequestsController@destroy');
    Route::put('/rejectRequest', 'RequestsController@reject');

    Route::get('/allRides', 'RidesController@index');
    Route::get('/availableRides', 'RidesController@viewAvailableRides');
    Route::put('/acceptRequest', 'RequestsController@acceptRequest');
    Route::put('/cancelRequest', 'RequestsController@cancelRequest');
    Route::put('/cancelRide', 'RidesController@cancelRide');
    Route::post('/ride', 'RidesController@store');
    Route::delete('/ride', 'RidesController@destroy');
    Route::put('/ride', 'RidesController@update');

    Route::post('/userLocation', 'UserController@send');
});
