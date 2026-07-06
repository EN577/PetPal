package org.pim.cc2526.petpal_api.models.repositories;

import org.pim.cc2526.petpal_api.models.entities.Breed;
import org.springframework.data.repository.CrudRepository;

import java.util.List;

public interface BreedRepository extends CrudRepository<Breed, Long> {
    List<Breed> findAllByAnimalType_Id(Long id);

    @Override
    List<Breed> findAll();
}
