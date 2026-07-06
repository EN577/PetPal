package org.pim.cc2526.petpal_api.models.repositories;

import org.pim.cc2526.petpal_api.models.entities.DeliveryStatus;
import org.springframework.data.repository.CrudRepository;

import java.util.Optional;

public interface DeliveryStatusRepository extends CrudRepository<DeliveryStatus, Long> {
    Optional<DeliveryStatus> findByStatus(String status);
}
