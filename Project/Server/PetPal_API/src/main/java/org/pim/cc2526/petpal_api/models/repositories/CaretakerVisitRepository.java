package org.pim.cc2526.petpal_api.models.repositories;

import org.pim.cc2526.petpal_api.models.entities.CaretakerVisit;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.CrudRepository;
import org.springframework.data.repository.query.Param;

public interface CaretakerVisitRepository extends CrudRepository<CaretakerVisit, Long> {

    Slice<CaretakerVisit> findAllByUserId(Long userId, Pageable pageable);

    @Query("""
        SELECT v FROM CaretakerVisit v
        WHERE v.user.id = :userId
          AND v.status  = :status
        ORDER BY v.startDate DESC
        """)
    Slice<CaretakerVisit> findHistoryByUserId(
            @Param("userId") Long userId,
            @Param("status") String status,
            Pageable pageable
    );
}