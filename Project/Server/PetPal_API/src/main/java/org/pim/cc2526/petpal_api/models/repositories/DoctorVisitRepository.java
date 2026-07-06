package org.pim.cc2526.petpal_api.models.repositories;

import org.pim.cc2526.petpal_api.models.entities.DoctorVisit;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.CrudRepository;
import org.springframework.data.repository.query.Param;

import java.time.Instant;

public interface DoctorVisitRepository extends CrudRepository<DoctorVisit, Long> {
    Slice<DoctorVisit> findAllByUser_Id(Long id, Pageable pageable);

    @Query("""
        SELECT v FROM DoctorVisit v
        WHERE v.user.id = :userId
          AND v.visitDatetime < :now
          AND v.status = :status
        ORDER BY v.visitDatetime DESC
        """)
    Slice<DoctorVisit> findHistoryByUserId(
            @Param("userId") Long userId,
            @Param("now") Instant now,
            @Param("status") String status,
            Pageable pageable);
}
