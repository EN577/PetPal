package org.pim.cc2526.petpal_api.models.dto;

import jakarta.validation.Validation;
import jakarta.validation.Validator;
import org.junit.jupiter.api.Test;
import org.pim.cc2526.petpal_api.models.dto.auth.LoginRequest;
import org.pim.cc2526.petpal_api.models.dto.auth.RefreshTokenRequest;
import org.pim.cc2526.petpal_api.models.dto.auth.RegisterRequest;
import org.pim.cc2526.petpal_api.models.dto.user.ChangePasswordRequest;
import org.pim.cc2526.petpal_api.models.dto.user.UpdateUserRequest;

import static org.assertj.core.api.Assertions.assertThat;

class RequestValidationTest {

    private final Validator validator = Validation.buildDefaultValidatorFactory().getValidator();

    @Test
    void loginRequiresEmailAndPassword() {
        var violations = validator.validate(new LoginRequest("not-an-email", ""));

        assertThat(violations)
                .extracting(v -> v.getPropertyPath().toString())
                .contains("email", "password");
    }

    @Test
    void registerRequiresValidIdentityFields() {
        var violations = validator.validate(new RegisterRequest("", "123", "", ""));

        assertThat(violations)
                .extracting(v -> v.getPropertyPath().toString())
                .contains("email", "password", "firstName", "lastName");
    }

    @Test
    void refreshRequiresRefreshToken() {
        var violations = validator.validate(new RefreshTokenRequest(""));

        assertThat(violations)
                .extracting(v -> v.getPropertyPath().toString())
                .containsExactly("refreshToken");
    }

    @Test
    void updateUserValidatesProvidedEmail() {
        var violations = validator.validate(new UpdateUserRequest("Ana", "Garcia", "bad-email", null));

        assertThat(violations)
                .extracting(v -> v.getPropertyPath().toString())
                .containsExactly("email");
    }

    @Test
    void changePasswordRequiresOldAndStrongerNewPassword() {
        var violations = validator.validate(new ChangePasswordRequest("", "123"));

        assertThat(violations)
                .extracting(v -> v.getPropertyPath().toString())
                .contains("oldPassword", "newPassword");
    }

    @Test
    void passwordsRejectValuesLongerThanBcryptLimit() {
        var registerViolations = validator.validate(
                new RegisterRequest("ana@example.com", "x".repeat(73), "Ana", "Garcia"));
        var changePasswordViolations = validator.validate(
                new ChangePasswordRequest("old-password", "x".repeat(73)));

        assertThat(registerViolations)
                .extracting(v -> v.getPropertyPath().toString())
                .containsExactly("password");
        assertThat(changePasswordViolations)
                .extracting(v -> v.getPropertyPath().toString())
                .containsExactly("newPassword");
    }
}
