package org.pim.cc2526.petpal_api.models.dto.user;

import org.pim.cc2526.petpal_api.models.entities.Role;
import org.pim.cc2526.petpal_api.models.entities.User;

import java.time.Instant;
import java.util.Set;

public record UserDTO (
        Long id,
        String firstName,
        String lastName,
        String email,
        Instant createdAt,
        Set<Role> roles,
        String image
) {
    public UserDTO (User user) {
        this(
                user.getId(),
                user.getFirstName(),
                user.getLastName(),
                user.getEmail(),
                user.getCreatedAt(),
                user.getRoles(),
                user.getImage()
        );
    }
}
