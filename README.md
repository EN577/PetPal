<div align="center">
  <img src="assets/logo.png" alt="PetPal Logo" width="180"/>

  # PetPal

  A full-featured pet care mobile application, built with Flutter and Spring Boot.

  ![Java](https://img.shields.io/badge/Java-17-orange?style=flat-square)
  ![Spring Boot](https://img.shields.io/badge/Spring%20Boot-3-brightgreen?style=flat-square)
  ![Flutter](https://img.shields.io/badge/Flutter-3.x-blue?style=flat-square)
  ![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Supabase-blue?style=flat-square)
  ![License](https://img.shields.io/badge/License-MIT-yellow?style=flat-square)
</div>

---

## Overview

PetPal is a mobile application for pet owners and animal enthusiasts that centralizes everything related to pet care in a single platform. From booking veterinary appointments to shopping for pet products, finding caretakers, and exploring an animal encyclopedia — PetPal is a complete ecosystem for the animal-loving community.

This repository contains both the **backend API** (Spring Boot) and the **mobile frontend** (Flutter). The API exposes a RESTful interface consumed by the Flutter app, with JWT-based authentication, role-based access control, and a PostgreSQL database hosted on Supabase.

---

## Table of Contents

- [Features](#features)
- [Tech Stack](#tech-stack)
- [Architecture](#architecture)
- [Modules](#modules)
- [Frontend](#frontend)
- [API Design](#api-design)
- [Database](#database)
- [Security](#security)
- [Getting Started](#getting-started)
  - [Backend Setup](#backend-setup)
  - [Frontend Setup](#frontend-setup)
- [Environment Variables](#environment-variables)
- [Authors](#authors)
- [License](#license)

---

## Features

- **JWT Authentication** — Secure login, registration, token refresh
- **Role-based access control** — `ROLE_USER` and `ROLE_ADMIN` enforced across all endpoints
- **PetCare24** — Vet clinic search, doctor listings, and appointment booking with history
- **Pet-Topía** — Caretaker and accommodation search with booking management
- **PetPalPedia** — Public animal encyclopedia with articles filtered by species
- **PetMarkt** — Full e-commerce flow with cart, wishlist, checkout, orders, and reviews
- **Favorites** — Users can save clinics, caretakers, accommodations, and articles
- **Pet profiles** — Register and manage pets with breed, species, and birthday tracking
- **Payment methods** — Securely store masked payment details; raw card data never persisted
- **News feed** — Home screen pulls live animal-related news via GNews API
- **Image uploads** — Admin can upload cover images via Supabase S3-compatible storage
- **Slice-based pagination** — Optimized for mobile infinite scroll across all list endpoints
- **Structured error responses** — Consistent JSON error format via global `@ControllerAdvice`
- **Bruno test collection** — Full API test suite included in the repository

---

## Tech Stack

### Backend

| Layer           | Technology                                      |
|-----------------|-------------------------------------------------|
| Language        | Java 17                                         |
| Framework       | Spring Boot 3, Spring Data JPA, Spring Security |
| Database        | PostgreSQL hosted on Supabase                   |
| Auth            | JWT — access tokens + refresh tokens            |
| Storage         | Supabase S3-compatible object storage           |
| Build Tool      | Maven                                           |
| API Testing     | Bruno HTTP client                               |
| Version Control | Git with GitFlow branching strategy             |

### Frontend

| Layer           | Technology                        |
|-----------------|-----------------------------------|
| Framework       | Flutter (Dart SDK ^3.10.7)        |
| State Management| Provider                          |
| HTTP Client     | `http` package                    |
| Secure Storage  | `flutter_secure_storage`          |
| Image Handling  | `image_picker`                    |
| External Links  | `url_launcher`                    |
| Typography      | Poppins, Inter                    |

---

## Architecture

PetPal follows a decoupled client-server architecture. The Flutter mobile app communicates exclusively through the REST API. The backend handles all business logic, authentication, and data persistence.

![Architecture Diagram](assets/architecture-diagram.png)

**Request lifecycle:**
1. Flutter sends an HTTP request with a Bearer JWT token via `ApiClient`
2. `SessionManager` handles token storage using `flutter_secure_storage` and refreshes tokens automatically on startup
3. `JwtAuthenticationFilter` validates the token and loads the user into the `SecurityContext`
4. Spring Security enforces role-based access on the endpoint
5. The controller delegates to the service layer, which applies ownership checks
6. The repository executes JPA queries against PostgreSQL
7. A structured DTO response is returned and parsed into Flutter models

---

## Modules

### PetCare24 — Veterinary Care

Enables users to find veterinary clinics, browse available doctors, and manage their appointments.

**Key capabilities:**
- Search clinics by city and keyword
- Browse doctors by clinic
- Book, update, and cancel veterinary appointments
- View appointment history (completed visits)
- Save favourite clinics
- Admin panel for clinic and doctor management

**Screens:** Main, Search, Hospital detail, Add appointment, Appointment detail, Admin panel

**API:** `/api/vet-clinics`, `/api/doctors`, `/api/doctor-visits`

---

### Pet-Topía — Caretakers & Accommodations

Connects pet owners with professional caretakers and pet-friendly accommodations.

**Key capabilities:**
- Search caretakers and accommodations separately with keyword filters
- Caretaker types: individual persons or hotel/accommodation facilities
- Book and manage care stays with date ranges
- View booking history (completed stays)
- Save favourite caretakers
- Admin panel for caretaker management

**Screens:** Main, Search (accommodations / caretakers), Accommodation detail, Caretaker detail, Add appointment, Appointment detail, Admin panel

**API:** `/api/caretakers`, `/api/caretaker-visits`, `/api/favorites/caretakers`

---

### PetPalPedia — Animal Encyclopedia

A publicly accessible knowledge base about animal species, breeds, and care content.

**Key capabilities:**
- Browse articles filtered by animal type
- Hierarchical taxonomy: kingdoms → animal types → breeds
- Admin-managed article content with image upload support

**Screens:** Encyclopedia main, Article detail, Admin article list, Admin article form

**API:** `/api/articles`, `/api/animal-types`, `/api/animal-kingdoms`, `/api/breeds`

---

### PetMarkt — Pet Product Store

A full e-commerce module for pet products, from browsing to checkout.

**Key capabilities:**
- Product catalogue with search by keyword and category
- Average rating shown on all product listings via aggregated query
- Shopping cart with per-item quantity management
- Wishlist for saving products for later
- Full checkout flow with delivery address and payment handling
- Masked payment method storage — raw card data never persisted
- Order history with line-item detail
- Review system — only users with a completed and delivered order can review a product, once per product
- Admin moderation for products and orders

**Screens:** Market main, Product detail, Search, Cart, Confirm order, Orders history, Wishlist, Admin panel, Admin product form

**API:** `/api/products`, `/api/product-categories`, `/api/cart`, `/api/wishlist`, `/api/orders`, `/api/payment-methods`

---

## Frontend

The Flutter app follows a feature-based folder structure with Provider for state management.

```
petpal_app/lib/
├── core/
│   ├── network/          # ApiClient — singleton HTTP client with JWT injection and auto-refresh
│   ├── services/         # SupabaseStorage — image upload to SupabaseStorage
│   ├── theme/            # AppTheme, AppColors, AppTextStyles
│   └── utils/            # SessionManager — secure token storage and refresh logic
├── data/
│   ├── datasource/
│   │   ├── mock/         # Mock data for offline/demo development
│   │   └── sources/      # Remote data sources per module (PetCare24, PetMarkt, PetTopía, etc.)
│   ├── models/           # Dart model classes with JSON serialization
│   └── repository/       # User repository
├── presentation/
│   └── features/
│       ├── auth/         # Login, register, forgot/reset password
│       ├── home/         # Home screen, news feed, article viewer
│       ├── account/      # Account settings, pet list, pet detail
│       ├── petcare24/    # Full PetCare24 user and admin screens
│       ├── petpalpedia/  # Encyclopedia and admin article management
│       ├── petmarkt/     # Full PetMarkt user and admin screens
│       ├── pettopia/     # Full Pet-Topía user and admin screens
│       └── settings/     # App settings
└── routes/
    └── app_routes.dart   # Centralized named route definitions
```

**Key frontend patterns:**
- `ApiClient` is a singleton that automatically injects the Bearer token on every authenticated request
- `SessionManager` uses `flutter_secure_storage` with Android encrypted shared preferences for secure token persistence
- On app startup, the session is validated and the access token is silently refreshed if needed — the user is only redirected to login when the refresh token itself has expired
- Each module has its own `Provider` class managing state and API calls, registered at the root `MultiProvider` in `main.dart`
- Mock data sources are available per module for development without a live backend

---

## API Design

### Conventions
- All endpoints follow REST naming conventions
- Request and response bodies use DTOs exclusively — JPA entities are never exposed
- All request DTOs are validated with `@Valid` and Bean Validation annotations
- Ownership is enforced in the service layer — user ID is always extracted from the JWT, never from the request body
- Authenticated user is accessed via `@AuthenticationPrincipal CustomUserDetails`

### Pagination
All list endpoints support `page` and `size` query parameters. Responses use Spring's `Slice` rather than `Page`, avoiding an extra `COUNT(*)` query — optimised for mobile infinite scroll. The client checks the `last` field to determine if more pages exist.

### Error Responses
All errors return a consistent JSON structure:

```json
{
  "status": 404,
  "message": "Clinic not found: 42",
  "timestamp": "2026-06-01T10:00:00.000Z"
}
```

### Bruno Collection
A full Bruno HTTP test collection is included under `PetPal_API_Bruno_Collection`. It covers all endpoints with validation, ownership, and not-found scenarios. Collection variables `{{baseApi}}` and `{{accessToken}}` are used throughout.

---

## Database

The database runs on **PostgreSQL via Supabase** under the `petpal_db` schema.

![Entity Relationship Diagram](assets/erd.png)

### Schema highlights

| Area            | Tables                                                                                    |
|-----------------|-------------------------------------------------------------------------------------------|
| Users & Auth    | `users`, `roles`, `user_roles`, `refresh_tokens`                                          |
| Pets            | `pets`, `breeds`, `animal_types`, `animal_kingdoms`                                       |
| PetCare24       | `vet_clinics`, `doctors`, `doctor_visits`, `favorite_clinics`                             |
| Pet-Topía       | `caretakers`, `caretaker_type`, `caretaker_visits`, `favorite_caretakers`                 |
| PetPalPedia     | `articles`                                                                                |
| PetMarkt        | `products`, `product_categories`, `reviews`, `cart`, `cart_items`, `wishlist`, `wishlist_items`, `orders`, `orders_products`, `deliveries`, `delivery_status`, `payment_methods` |

### Setup scripts
SQL scripts are provided in the `/DB` directory:
- `DB/PetPal_DB_CREATE.sql` — full schema creation with seed data for roles, delivery statuses, and caretaker types
- `DB/PetPal_DB_SAMPLE_DATA.sql` — sample data for development and demo

> Before running the sample data script, replace the `{HASH_PASSWORD1}`, `{HASH_PASSWORD2}`, and `{HASH_ADMINPASS}` placeholders with real BCrypt hashes. Generate them with `new BCryptPasswordEncoder(12).encode("yourpassword")` in a Spring Boot context.

---

## Security

- **JWT authentication** — stateless, with access tokens and refresh tokens. Tokens are validated on every request by a custom `OncePerRequestFilter`.
- **Role-based access** — `ROLE_USER` and `ROLE_ADMIN` enforced via `@PreAuthorize` annotations and Spring Security's filter chain.
- **Ownership enforcement** — every user-scoped resource verifies the authenticated user matches the resource owner before returning or mutating data.
- **Password hashing** — BCrypt with cost factor 12.
- **Payment data** — only masked details stored (last 4 digits, expiry, cardholder name). Raw card numbers and CVVs are never persisted. Payment details are snapshotted onto the order at checkout to preserve history even if the payment method is later deleted.
- **Secure token storage (Flutter)** — JWT tokens are stored using `flutter_secure_storage` with Android encrypted shared preferences. Tokens are never written to plain SharedPreferences or disk.
- **Structured 401/403 responses** — custom `AuthenticationEntryPoint` and `AccessDeniedHandler` return consistent JSON instead of Spring's default HTML error pages.

---

## Getting Started

### Backend Setup

**Prerequisites:**
- Java 17 or higher
- Maven 3.8+
- A PostgreSQL database (local or Supabase project)

**Steps:**

1. **Clone the repository**
   ```bash
   git clone https://github.com/EN577/PetPal.git
   cd petpal
   ```

2. **Configure environment**
   ```bash
   cp src/main/resources/application.properties.example \
      src/main/resources/application.properties
   ```
   Fill in your values — see [Environment Variables](#environment-variables).

3. **Create the database schema**
   ```bash
   psql -U your_user -d your_database -f DB/PetPal_DB_CREATE.sql
   ```

4. **Load sample data** *(optional)*
   ```bash
   psql -U your_user -d your_database -f DB/PetPal_DB_SAMPLE_DATA.sql
   ```
   > Replace `{HASH_*}` placeholders in the script with real BCrypt hashes before running.

5. **Run the application**
   ```bash
   mvn spring-boot:run
   ```

The API will be available at `http://localhost:8080`.

---

### Frontend Setup

**Prerequisites:**
- Flutter SDK ^3.10.7
- Android Studio or Xcode for device/emulator

**Steps:**

1. **Navigate to the Flutter project**
   ```bash
   cd petpal_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure the API base URL**

   Open `lib/core/network/api_client.dart` and update `kBaseUrl` to point to your running backend:
   ```dart
   // Android emulator (points to host machine localhost)
   const String kBaseUrl = 'http://10.0.2.2:8080/api';

   // Physical device on the same WiFi network
   const String kBaseUrl = 'http://YOUR_LOCAL_IP:8080/api';
   ```

4. **Configure Supabase Storage** *(required for image uploads)*

   Open `lib/core/services/supabase_storage.dart` and fill in your Supabase credentials:
   ```dart
   static const String _projectId = 'YOUR_PROJECT_ID';
   static const String _serviceKey = 'YOUR_SERVICE_ROLE_KEY';
   static const String _bucket = 'petpal-images';
   ```

5. **Run the app**
   ```bash
   flutter run
   ```

---

## Environment Variables

Copy `src/main/resources/application.properties.example` and fill in the values below:

| Variable                       | Description                              | Example                          |
|--------------------------------|------------------------------------------|----------------------------------|
| `spring.datasource.url`        | PostgreSQL JDBC connection URL           | `jdbc:postgresql://...`          |
| `spring.datasource.username`   | Database username                        | `postgres`                       |
| `spring.datasource.password`   | Database password                        | —                                |
| `jwt.secret`                   | JWT signing secret (min 256-bit)         | —                                |
| `jwt.expiration`               | Access token expiry in milliseconds      | `900000`                         |

---

## Authors

<table>
  <tr>
    <td align="center">
      <b>Backend & DB Developer</b><br/>
      <b>Chiril Climenco</b><br/>
      <a href="https://github.com/EN577">@EN577</a><br/>
      <a href="https://www.linkedin.com/in/chiril-climenco-32ab8b275/">LinkedIn</a>
    </td>
    <td align="center">
      <b>Frontend Developer</b><br/>
      <b>Iván Said Nazi García</b><br/>
      <a href="https://github.com/Porticon007">@Porticon007</a><br/>
      <a href="https://www.linkedin.com/in/iván-said-nazi-garcía-6a13552a5/">LinkedIn</a>
    </td>
  </tr>
</table>

---

## License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.
