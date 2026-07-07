<div align="center">
  <img src="assets/logo.png" alt="PetPal logo" width="180"/>

  # PetPal

![Java](https://img.shields.io/badge/Java-17-orange?style=flat-square)
![Spring Boot](https://img.shields.io/badge/Spring%20Boot-4.0.3-brightgreen?style=flat-square)
![Flutter](https://img.shields.io/badge/Flutter-3.x-blue?style=flat-square)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Supabase-blue?style=flat-square)
![License](https://img.shields.io/badge/License-MIT-yellow?style=flat-square)

</div>

PetPal is an academic team project for pet owners and animal-care services. It combines a Flutter mobile application with a Spring Boot REST API and a PostgreSQL database. The backend and frontend are both first-class parts of the project: the mobile app provides the user experience, and the API owns authentication, business rules, and persistence.

## Repository Layout

```text
Project/
  Client/petpal_app/                    Flutter mobile application
  Server/PetPal_API/                    Spring Boot backend API
  Server/PetPal_API_Bruno_Collection/   Bruno API collection
  DB/                                   PostgreSQL schema and seed scripts
assets/                                 Images used by repository documentation
docs/                                   Additional technical notes
```

## Features

### Mobile App

- Account registration, login, session storage, and profile management.
- Pet profile management with species, breed, birthday, and image data.
- PetCare24 screens for veterinary clinics, doctors, appointments, favorites, and admin management.
- PetTopia screens for caretakers, accommodations, bookings, favorites, and admin management.
- PetPalPedia screens for browsing animal encyclopedia articles.
- PetMarkt screens for products, cart, wishlist, checkout, orders, reviews, and admin product management.
- Provider-based state management and feature-oriented Flutter structure.

### Backend API

- JWT login, registration, refresh tokens, logout, and role-based access control.
- User, pet, article, clinic, doctor, caretaker, product, cart, wishlist, order, review, and payment endpoints.
- DTO-based request and response models with validation on auth and user-facing update requests.
- Consistent `ApiError` responses for validation, authentication, authorization, not-found, and server errors.
- Service-layer ownership checks for user-scoped resources.
- Stock validation in cart and checkout flows, with atomic stock decrement during order creation.
- Masked payment storage; raw card numbers and CVVs are not persisted.

## Tech Stack

| Area | Technology |
| --- | --- |
| Mobile | Flutter, Dart, Provider, `http`, `flutter_secure_storage` |
| Backend | Java 17, Spring Boot 4.0.3, Spring Web MVC, Spring Security, Spring Data JPA |
| Database | PostgreSQL with schema `petpal_db` |
| Auth | JWT access tokens and persisted refresh tokens |
| API checks | Maven tests and Bruno collection |
| Local services | Docker Compose for PostgreSQL |

OpenAPI/Swagger is not included. Before adding generated API documentation, verify Spring Boot 4 compatibility for the chosen springdoc release.

## Architecture

PetPal follows a client-server architecture:

![PetPal architecture diagram](assets/architecture-diagram.png)

1. The Flutter app sends requests through its shared API client.
2. The backend validates JWT access tokens and loads the authenticated user.
3. Spring Security and service-layer checks enforce roles and ownership.
4. Services apply domain rules for visits, cart changes, checkout, payment masking, and content management.
5. Repositories persist data in PostgreSQL under the `petpal_db` schema.
6. The API returns DTOs that the Flutter app maps into feature models and screens.

Additional technical notes are available in:

- [docs/architecture.md](docs/architecture.md)
- [docs/security.md](docs/security.md)
- [docs/testing.md](docs/testing.md)

## Backend Setup

Prerequisites:

- Java 17
- Docker Desktop or another Docker Compose runtime
- Optional: `psql` if you prefer running SQL scripts outside Docker

### Windows PowerShell

From the repository root:

```powershell
docker compose up -d db
docker compose exec db psql -U petpal -d petpal -c "CREATE SCHEMA IF NOT EXISTS petpal_db;"
Get-Content Project\DB\PetPal_DB_CREATE.sql | docker compose exec -T db psql -U petpal -d petpal
```

Optional seed data:

```powershell
Get-Content Project\DB\PetPal_DB_SEED.sql | docker compose exec -T db psql -U petpal -d petpal
```

Before importing seed data, replace any password-hash placeholders in the SQL with real BCrypt hashes.

Create a local Spring profile file:

```powershell
Copy-Item Project\Server\PetPal_API\src\main\resources\application-local.properties.example `
  Project\Server\PetPal_API\src\main\resources\application-local.properties
```

Run the backend:

```powershell
cd Project\Server\PetPal_API
.\mvnw.cmd spring-boot:run -Dspring-boot.run.profiles=local
```

### macOS / Linux Bash

From the repository root:

```bash
docker compose up -d db
docker compose exec db psql -U petpal -d petpal -c "CREATE SCHEMA IF NOT EXISTS petpal_db;"
cat Project/DB/PetPal_DB_CREATE.sql | docker compose exec -T db psql -U petpal -d petpal
```

Optional seed data:

```bash
cat Project/DB/PetPal_DB_SEED.sql | docker compose exec -T db psql -U petpal -d petpal
```

Before importing seed data, replace any password-hash placeholders in the SQL with real BCrypt hashes.

Create a local Spring profile file:

```bash
cp Project/Server/PetPal_API/src/main/resources/application-local.properties.example \
   Project/Server/PetPal_API/src/main/resources/application-local.properties
```

Run the backend:

```bash
cd Project/Server/PetPal_API
./mvnw spring-boot:run -Dspring-boot.run.profiles=local
```

If `./mvnw` is not executable on macOS/Linux, run `chmod +x mvnw` inside `Project/Server/PetPal_API`.

The API is available at `http://localhost:8080/api`.

## Frontend Setup

Prerequisites:

- Flutter SDK compatible with the app project
- Android Studio, Xcode, or another supported Flutter device target
- A running backend API

Install dependencies and run the app:

```powershell
cd Project\Client\petpal_app
flutter pub get
flutter run
```

The mobile client is included as part of the academic team project. Public mobile builds should not include privileged storage credentials inside the app bundle.

Image uploads need a secure storage flow before public distribution.

## API Collection

The Bruno collection is located at:

```text
Project/Server/PetPal_API_Bruno_Collection
```

Use the `api_var` environment. Run the login requests first so Bruno fills `accessToken`, `adminToken`, and `refreshToken`. The refresh request uses this JSON body:

```json
{
  "refreshToken": "{{refreshToken}}"
}
```

The backend still accepts the legacy refresh-token query parameter used by the original mobile client. New API clients should use the JSON request body.

## Database

The database uses PostgreSQL with the `petpal_db` schema.

![PetPal entity relationship diagram](assets/erd.png)

## Database Scripts

Database scripts live under `Project/DB`:

- `PetPal_DB_CREATE.sql` creates the schema objects and reference rows.
- `PetPal_DB_SEED.sql` adds sample data for local demo usage.

The Spring backend uses schema `petpal_db`; create that schema before running the scripts if your database is new.

## Verification

Backend tests on Windows:

```powershell
cd Project\Server\PetPal_API
.\mvnw.cmd test
```

Backend tests on macOS or Linux:

```bash
cd Project/Server/PetPal_API
./mvnw test
```

Flutter checks:

```powershell
cd Project\Client\petpal_app
flutter analyze
flutter test
```

GitHub Actions runs the backend Maven test suite. Flutter checks can be run locally from the client project.

## Error Shape

API errors use the shared `ApiError` body:

```json
{
  "status": 400,
  "message": "email: must be a well-formed email address",
  "timestamp": "2026-07-06T12:00:00Z"
}
```

Expected status families:

- `400` for validation and malformed request input.
- `401` for bad credentials and invalid or expired authentication.
- `403` for authenticated users without permission.
- `404` for missing resources.
- `500` for unexpected server errors without internal exception details.

## Known Limitations

- Database setup is script-based; Flyway or Liquibase migrations are not included.
- Some mobile configuration values are local-development settings and should be adapted for deployed environments.
- Image uploads require a production-safe storage design before public mobile distribution.
- Generated OpenAPI documentation is deferred until Spring Boot 4 compatibility is confirmed.
- Automated CI covers backend tests; Flutter verification is documented for local runs.

## Authors & Contributions

This was an academic team project. The repository contains both the Spring Boot backend and the Flutter mobile client.

### Chiril Climenco — Backend & Database

- Spring Boot REST API and authentication flow
- PostgreSQL schema and seed scripts
- Role-based access control and user-owned resource checks
- Backend support for cart, orders, reviews, and payment method snapshots
- Project documentation and repository maintenance
- [GitHub](https://github.com/EN577), [LinkedIn](https://www.linkedin.com/in/chiril-climenco-32ab8b275/)

### Ivan Said Nazi Garcia — Mobile Frontend

- Flutter mobile application and UI implementation
- Feature screens for PetCare24, PetTopia, PetPalPedia, and PetMarkt
- Provider-based state management
- API integration from the mobile client
- App navigation and visual design
- [GitHub](https://github.com/Porticon007), [LinkedIn](https://www.linkedin.com/in/iv%C3%A1n-said-nazi-garc%C3%ADa-6a13552a5/)

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE).
