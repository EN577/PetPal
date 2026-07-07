# Security Notes

## Authentication

The backend issues JWT access tokens and persisted refresh tokens. Access tokens are validated by the request filter before protected controllers run. Refresh tokens are stored server-side and can be revoked during logout.

## Authorization

Role checks use Spring Security with `ROLE_USER` and `ROLE_ADMIN`. User-scoped resources also perform ownership checks in the service layer so request bodies cannot select another user's data.

## Error Handling

The API returns the shared `ApiError` response shape. Authentication failures return `401`, forbidden access returns `403`, validation failures return `400`, not-found cases return `404`, and unexpected server errors return `500` without exposing exception details.

## Payment Data

Checkout validates payment input and stores only masked details. Raw card numbers and CVVs are not persisted. Masked details are serialized as JSON using an object mapper.

## Storage Credentials

Privileged storage credentials should not be placed in a distributed mobile app. The current image upload path is a demo limitation until uploads are routed through a backend-mediated flow.
