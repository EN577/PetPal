# Backend Architecture

PetPal uses a client-server architecture. The Flutter client calls the Spring Boot API, and the backend owns authentication, authorization, business rules, and persistence.

## Backend Layers

- Controllers expose REST endpoints under `/api`.
- DTOs isolate HTTP request and response bodies from JPA entities.
- Services enforce ownership, status transitions, stock rules, and payment masking.
- Repositories provide Spring Data JPA access to PostgreSQL tables in schema `petpal_db`.
- Security filters validate JWT access tokens and populate Spring Security context.

## Main Domains

- Auth and users: registration, login, refresh tokens, profile updates, password changes.
- PetCare24: veterinary clinics, doctors, doctor visits, favorite clinics.
- PetTopia: caretakers, caretaker visits, favorite caretakers.
- PetPalPedia: animal kingdoms, types, breeds, and articles.
- PetMarkt: products, categories, cart, wishlist, orders, reviews, and payment methods.

## Compatibility Notes

`POST /api/refresh` accepts a JSON body with `refreshToken`. A query-parameter fallback remains in place so the existing mobile client can continue to run until the client can be updated separately.
