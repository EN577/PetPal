package org.pim.cc2526.petpal_api.models.repositories;

import org.pim.cc2526.petpal_api.models.entities.Pet;
import org.pim.cc2526.petpal_api.models.entities.User;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.data.repository.CrudRepository;

import java.util.Optional;

public interface PetRepository extends CrudRepository<Pet, Long> {
    Slice<Pet> findAllByOwner_Id(Long ownerId, Pageable pageable);

    Slice<Pet> findAllByOwner(User user, Pageable pageable);

    Optional<Pet> findByIdAndOwner_Id(Long id, Long ownerId);

    boolean existsByIdAndOwner_Id(Long id, Long ownerId);
}
