package org.pim.cc2526.petpal_api.models.dto.user;

public record ChangePasswordRequest(String oldPassword, String newPassword) {
}
