package org.pim.cc2526.petpal_api.models.dto.user;

public record UpdateUserRequest(String firstName, String lastName, String email, String image) {
}
