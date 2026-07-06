# Testing And Verification

## Local Commands

Windows:

```powershell
cd Project\Server\PetPal_API
.\mvnw.cmd test
```

macOS or Linux:

```bash
cd Project/Server/PetPal_API
./mvnw test
```

## Test Scope

The backend test suite avoids requiring a real database by default. It focuses on service behavior, DTO validation, auth refresh handling, error response shape, stock checks, visit status rules, payment masking, and role mapping.

## CI

The backend workflow runs Java 17 and `./mvnw test` from `Project/Server/PetPal_API`. Frontend CI is intentionally not part of this pass.

## Manual API Review

Use the Bruno collection at `Project/Server/PetPal_API_Bruno_Collection`. Select the `api_var` environment, run the token generation requests, then run the feature folders against `http://localhost:8080/api`.
