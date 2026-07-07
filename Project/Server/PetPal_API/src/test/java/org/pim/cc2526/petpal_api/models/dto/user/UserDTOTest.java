package org.pim.cc2526.petpal_api.models.dto.user;

import org.junit.jupiter.api.Test;
import org.pim.cc2526.petpal_api.models.entities.Role;
import org.pim.cc2526.petpal_api.models.entities.User;

import java.util.Set;

import static org.assertj.core.api.Assertions.assertThat;

class UserDTOTest {

    @Test
    void mapsRolesToRoleNamesOnly() {
        Role role = new Role();
        role.setName("ROLE_USER");
        User user = new User();
        user.setRoles(Set.of(role));

        UserDTO dto = new UserDTO(user);

        assertThat(dto.roles()).containsExactly("ROLE_USER");
    }
}
