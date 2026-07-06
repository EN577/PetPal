package org.pim.cc2526.petpal_api.models.repositories;

import org.pim.cc2526.petpal_api.models.entities.VetClinic;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.CrudRepository;
import org.springframework.data.repository.query.Param;

public interface VetClinicRepository extends CrudRepository<VetClinic, Long> {
    @Query("""
        SELECT c FROM VetClinic c
        WHERE (:keyword IS NULL OR LOWER(c.clinicName) LIKE LOWER(CONCAT('%',CAST(:keyword AS string),'%')))
        """)
    Slice<VetClinic> searchClinics(
            @Param("keyword") String keyword,
            Pageable pageable);
}
