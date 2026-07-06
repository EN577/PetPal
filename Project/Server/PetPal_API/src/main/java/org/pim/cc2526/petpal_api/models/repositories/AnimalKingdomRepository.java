package org.pim.cc2526.petpal_api.models.repositories;

import org.pim.cc2526.petpal_api.models.entities.AnimalKingdom;
import org.springframework.data.repository.CrudRepository;

import java.util.List;

public interface AnimalKingdomRepository extends CrudRepository<AnimalKingdom, Long> {
    @Override
    List<AnimalKingdom> findAll();
}
