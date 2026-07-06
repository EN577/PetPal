package org.pim.cc2526.petpal_api.models.dto.user;

import org.pim.cc2526.petpal_api.models.entities.User;

import java.time.Instant;
import java.util.Set;
import java.util.stream.Collectors;

public record UserDTO (
        Long id,
        String firstName,
        String lastName,
        String email,
        Instant createdAt,
        Set<String> roles,
        String image
) {
    public UserDTO (User user) {
        this(
                user.getId(),
                user.getFirstName(),
                user.getLastName(),
                user.getEmail(),
                user.getCreatedAt(),
                user.getRoles().stream()
                        .map(role -> role.getName())
                        .collect(Collectors.toSet()),
                user.getImage()
        );
    }
}
