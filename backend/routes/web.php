<?php

use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| Web Routes (LoPed frontend)
|--------------------------------------------------------------------------
|
| These routes render the Blade frontend. All competition data is loaded
| from the versioned REST API (/api/v1) using the Sanctum bearer token
| stored by the browser after login/registration.
|
*/

Route::view('/', 'explore')->name('explore');

Route::view('/my-competitions', 'my-competitions')->name('my-competitions');

Route::view('/history', 'history')->name('history');

Route::view('/competitions/create', 'competitions.create')->name('competitions.create');

Route::get('/competitions/{lomba}', function (string $lomba) {
    return view('competitions.show', ['lombaId' => $lomba]);
})->whereNumber('lomba')->name('competitions.show');
