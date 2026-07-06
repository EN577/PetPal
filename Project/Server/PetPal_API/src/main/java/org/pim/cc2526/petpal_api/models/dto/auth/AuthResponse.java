package org.pim.cc2526.petpal_api.models.dto.auth;

public record AuthResponse(String token, String refreshToken, boolean tokenUpdated) {}
