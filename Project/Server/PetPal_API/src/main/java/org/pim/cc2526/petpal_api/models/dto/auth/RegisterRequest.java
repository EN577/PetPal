package org.pim.cc2526.petpal_api.models.dto.auth;

public record RegisterRequest(
        String email,
        String password,
        String firstName,
        String lastName
) {
}
