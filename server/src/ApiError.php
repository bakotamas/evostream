<?php

declare(strict_types=1);

namespace EvoStream;

/** Ends the request with an error the app knows by its [$error] code. */
final class ApiError extends \Exception
{
    public function __construct(
        public readonly int $status,
        public readonly string $error,
        string $detail = '',
    ) {
        parent::__construct($detail);
    }

    public static function invalid(string $detail): self
    {
        return new self(422, 'invalid', $detail);
    }
}
