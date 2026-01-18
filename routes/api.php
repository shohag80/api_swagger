<?php

use App\Http\Controllers\api\AuthController;
use Illuminate\Support\Facades\Route;

/**
 * System Auth with Passport
 * @author shohag<shohag@atilited.net>
 * @since 18.01.26
 */
Route::post('/registration', [AuthController::class, 'registration']);
Route::post('/login', [AuthController::class, 'login']);