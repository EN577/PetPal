package org.pim.cc2526.petpal_api.models.repositories;

import org.pim.cc2526.petpal_api.models.entities.Role;
import org.springframework.data.repository.CrudRepository;

import java.util.Optional;

public interface RoleRepository extends CrudRepository<Role, Long> {
    Optional<Role> findByName(String name);
}
