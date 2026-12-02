<?php

namespace App\Exceptions;

use RuntimeException;

class BusinessException extends RuntimeException
{
    public function __construct(
        public readonly string $errorCode,
        string $message,
        public readonly int $statusCode = 409,
        public readonly mixed $errors = null,
    ) {
        parent::__construct($message, $statusCode);
    }
}
