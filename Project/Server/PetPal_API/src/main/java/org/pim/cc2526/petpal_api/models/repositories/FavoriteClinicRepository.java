package org.pim.cc2526.petpal_api.models.repositories;

import org.pim.cc2526.petpal_api.models.entities.FavoriteClinic;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.data.repository.CrudRepository;

import java.util.Optional;

public interface FavoriteClinicRepository extends CrudRepository<FavoriteClinic, Long> {
    Slice<FavoriteClinic> findAllByUser_Id(Long userId, Pageable pageable);
    boolean existsByUser_IdAndClinic_Id(Long userId, Long clinicId);
    Optional<FavoriteClinic> findByIdAndUser_Id(Long userId, Long clinicId);
}
