<?php

declare(strict_types=1);

namespace EvoStream;

/** A JSON object from the app, whose fields are checked as they are read. */
final class Input
{
    private const MAX_INT = 2147483647;
    private const MAX_TIME = 253402300799999;

    public function __construct(private readonly object $data)
    {
    }

    public static function parse(string $json): self
    {
        $data = json_decode($json);
        if (!is_object($data)) {
            throw new ApiError(400, 'bad_request', 'The body is not a JSON object');
        }
        return new self($data);
    }

    public function has(string $key): bool
    {
        return isset($this->data->$key);
    }

    /** Counts [$max] in bytes. */
    public function text(string $key, int $max = 65535): string
    {
        $value = $this->data->$key ?? null;
        return is_string($value) && strlen($value) <= $max ? $value : $this->fail($key);
    }

    public function bool(string $key): bool
    {
        $value = $this->data->$key ?? null;
        return is_bool($value) ? $value : $this->fail($key);
    }

    public function int(string $key, int $max = self::MAX_INT): int
    {
        $value = $this->data->$key ?? null;
        return is_int($value) && $value >= 0 && $value <= $max ? $value : $this->fail($key);
    }

    public function intOrNull(string $key, int $max = self::MAX_INT): ?int
    {
        return $this->has($key) ? $this->int($key, $max) : null;
    }

    public function timeOrNull(string $key): ?int
    {
        return $this->intOrNull($key, self::MAX_TIME);
    }

    /** @param list<string> $values */
    public function oneOf(string $key, array $values): string
    {
        $value = $this->data->$key ?? null;
        return in_array($value, $values, true) ? $value : $this->fail($key);
    }

    public function uuid(string $key): string
    {
        $value = $this->data->$key ?? null;
        return self::isUuid($value) ? $value : $this->fail($key);
    }

    public function uuidOrNull(string $key): ?string
    {
        return $this->has($key) ? $this->uuid($key) : null;
    }

    /**
     * Sorted and without repeats, as their order means nothing.
     *
     * @return list<string>
     */
    public function uuids(string $key): array
    {
        $values = $this->items($key);
        if (array_filter($values, self::isUuid(...)) !== $values) {
            $this->fail($key);
        }
        $values = array_values(array_unique($values));
        sort($values);
        return $values;
    }

    /** @return list<mixed> */
    public function items(string $key): array
    {
        $value = $this->data->$key ?? null;
        return is_array($value) ? $value : $this->fail($key);
    }

    /** @return list<self> */
    public function objects(string $key): array
    {
        return array_map(
            fn ($item) => is_object($item) ? new self($item) : $this->fail($key),
            $this->items($key),
        );
    }

    public function object(string $key): object
    {
        $value = $this->data->$key ?? null;
        return is_object($value) ? $value : $this->fail($key);
    }

    public function objectOrNull(string $key): ?object
    {
        return $this->has($key) ? $this->object($key) : null;
    }

    private static function isUuid(mixed $value): bool
    {
        return is_string($value)
            && preg_match('/^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$/D', $value) === 1;
    }

    private function fail(string $key): never
    {
        throw ApiError::invalid("Missing or wrong: $key");
    }
}
