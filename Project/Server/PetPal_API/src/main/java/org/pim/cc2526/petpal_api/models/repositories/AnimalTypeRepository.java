package org.pim.cc2526.petpal_api.models.repositories;

import org.pim.cc2526.petpal_api.models.entities.AnimalType;
import org.springframework.data.repository.CrudRepository;

import java.util.List;

public interface AnimalTypeRepository extends CrudRepository<AnimalType, Long> {
    List<AnimalType> findAllByKingdom_Id(Long id);

    @Override
    List<AnimalType> findAll();
}
