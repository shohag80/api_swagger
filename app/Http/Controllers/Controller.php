<?php

namespace App\Http\Controllers;

use Symfony\Component\HttpFoundation\Response;
use Throwable;

abstract class Controller
{
    public function successResponse(
        string $message = 'Action performed successfully!',
        mixed $data = null,
        array|object|null $metaData = null,
        int $httpCode = Response::HTTP_OK
    )
    {
        return response()->json([
            'success' => true,
            'code' => $httpCode,
            'message' => $message,
            'data' => $data,
            'meta' => $metaData,
        ], $httpCode);
    }

    public function errorResponse($errors)
    {
        return response()->json([
            'errors' => $errors
        ]);
    }
}
