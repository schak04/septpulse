# API Design

SeptPulse exposes a REST API for managing monitored services and retrieving their health-check results.

**Base path:** `/api/v1`

**Content type:** `application/json`

## Service Endpoints

### Register a service

`POST /api/v1/services`

Registers a new service for monitoring.

**Request body:**

```json
{
  "name": "Some API",
  "url": "https://something.example.com/health",
  "check_interval_seconds": 30,
  "request_timeout_ms": 5000,
  "expected_status_min": 200,
  "expected_status_max": 299
}
```

**Success response: `201 Created`**

```json
{
  "id": 1,
  "name": "Some API",
  "url": "https://something.example.com/health",
  "check_interval_seconds": 30,
  "request_timeout_ms": 5000,
  "expected_status_min": 200,
  "expected_status_max": 299,
  "enabled": true,
  "current_status": "unknown",
  "created_at": "2026-12-14T10:00:00Z",
  "updated_at": "2026-12-14T10:00:00Z"
}
```

> Newly registered services have an initial monitoring status of `unknown`.

### List registered services

`GET /api/v1/services`

Retrieves all registered services.

**Success response: `200 OK`**

```json
{
  "services": [
    {
      "id": 1,
      "name": "Some API",
      "url": "https://something.example.com/health",
      "check_interval_seconds": 30,
      "request_timeout_ms": 5000,
      "expected_status_min": 200,
      "expected_status_max": 299,
      "enabled": true,
      "current_status": "healthy"
    }
  ]
}
```

> If no services are registered, `services` is an empty array.

### Retrieve a service

`GET /api/v1/services/{id}`

Retrieves a service's configuration and current monitoring status.

The current status is determined by its most recently completed health check. If no health check has completed, the status is `unknown`.

**Success response: `200 OK`**

Returns the service representation shown in the registration response.

### Update service configuration

`PATCH /api/v1/services/{id}`

Partially updates a service's configuration.

Only the fields being updated need to be provided.

An omitted field remains unchanged. An explicitly supplied `false` sets `enabled` to false; `null` is not valid for configuration fields.

**Request body:**

```json
{
  "check_interval_seconds": 60,
  "request_timeout_ms": 10000
}
```

**Success response: `200 OK`**

Returns the updated service representation.

The `enabled` field can also be updated through this endpoint to enable or disable monitoring.

An empty update request is rejected.

### Delete a service

`DELETE /api/v1/services/{id}`

Deletes a registered service and its associated health-check history.

**Success response: `204 No Content`**

## Health-check Result Endpoints

Health-check results are generated internally by the monitoring system. Clients cannot directly create or modify them through the API.

### Retrieve health-check history for a specific service

`GET /api/v1/services/{id}/results`

Retrieves historical health-check results for a service.

**Query parameters:**

| Parameter | Description                                | Default |
| --------- | ------------------------------------------ | ------- |
| `limit`   | Number of results to return, from 1 to 100 | 20      |
| `offset`  | Number of results to skip                  | 0       |

Results are ordered by `checked_at` descending, with result ID as a secondary descending sort key.

**Success response: `200 OK`**

```json
{
  "results": [
    {
      "id": 102,
      "service_id": 1,
      "status": "healthy",
      "checked_at": "2026-12-14T10:05:00Z",
      "response_time_ms": 145,
      "http_status_code": 200,
      "error_message": null
    },
    {
      "id": 101,
      "service_id": 1,
      "status": "unhealthy",
      "checked_at": "2026-12-14T10:04:30Z",
      "response_time_ms": 24,
      "http_status_code": null,
      "error_message": "Connection timeout"
    }
  ],
  "limit": 20,
  "offset": 0
}
```

> If no results exist, `results` is an empty array.

### Retrieve the latest health-check result of a specific service

`GET /api/v1/services/{id}/results/latest`

Retrieves the most recently completed health-check result.

**Success response: `200 OK`**

Returns a single health-check result.

If the service exists but has no completed health check, return `404 Not Found` with error code `NO_COMPLETED_CHECK`. If the service does not exist, return `404 Not Found` with error code `SERVICE_NOT_FOUND`.

## Validation Rules

### Service configuration

- `name` must contain between 1 and 255 characters.
- `url` must be an absolute HTTP or HTTPS URL with a valid host and structure. URLs with embedded credentials are rejected.
- Before each request, the destination must resolve only to public IP addresses. Loopback, private, link-local, and unspecified addresses are rejected. Redirect destinations are subject to the same checks.
- `check_interval_seconds` must be positive.
- `request_timeout_ms` must be positive.
- Expected HTTP status codes must be between 100 and 599.
- `expected_status_min` must not exceed `expected_status_max`.
- `enabled` must be a boolean.
- Unknown fields and invalid field types are rejected.
- `PATCH` requests must contain at least one supported field.

### Health result queries

- Service IDs must be valid.
- `limit` must be an integer from 1 to 100; values outside this range are rejected with `400 Bad Request`.
- `offset` must be a non-negative integer; invalid values are rejected with `400 Bad Request`.
- Invalid service IDs are rejected with `400 Bad Request`.

Response time is the elapsed time for a health-check attempt. It is recorded for successful and failed requests whenever measurable; it is `null` only when no duration can be measured. The HTTP status code is `null` when no HTTP response is received.

## HTTP Status Codes

| Status code                  | Meaning                                  | Usage                                             |
| ---------------------------- | ---------------------------------------- | ------------------------------------------------- |
| `200 OK`                     | Successful request                       | Retrieval and updates                             |
| `201 Created`                | Resource created                         | Service registration                              |
| `204 No Content`             | Successful request without response body | Service deletion                                  |
| `400 Bad Request`            | Malformed request                        | Invalid JSON or query parameters                  |
| `404 Not Found`              | Resource not found                       | Non-existent service or unavailable latest result |
| `405 Method Not Allowed`     | Unsupported HTTP method                  | Invalid operation on a resource                   |
| `413 Content Too Large`      | Request body exceeds allowed size        | Oversized request                                 |
| `415 Unsupported Media Type` | Unsupported content type                 | Non-JSON request body                             |
| `422 Unprocessable Content`  | Invalid configuration                    | Validation failures                               |
| `500 Internal Server Error`  | Unexpected server failure                | Internal application or database errors           |

## Error Response Convention

All API errors use a consistent JSON structure.

**Example: `422 Unprocessable Content`**

```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Invalid service configuration",
    "details": [
      {
        "field": "check_interval_seconds",
        "message": "Must be greater than zero"
      }
    ]
  }
}
```

Error codes are stable machine-readable identifiers. Messages provide human-readable explanations.

Internal implementation details and sensitive information must not be exposed in error responses.

## Design Decisions

### API Versioning

All endpoints use the `/api/v1` prefix.

Future breaking API changes can be introduced under a new version without breaking existing clients.

### Pagination

The MVP uses offset-based pagination. Cursor-based pagination can be considered if history retrieval becomes a performance concern.

### Authentication

Authentication and authorization are outside the scope of the MVP.
