package org.pim.cc2526.petpal_api.models.repositories;

import org.pim.cc2526.petpal_api.models.entities.Caretaker;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.CrudRepository;
import org.springframework.data.repository.query.Param;

public interface CaretakerRepository extends CrudRepository<Caretaker, Long> {

    @Query("""
        SELECT c FROM Caretaker c
        LEFT JOIN c.type t
        WHERE
            (:typeId  IS NULL OR t.id = :typeId)
          AND
            (:keyword IS NULL
                OR LOWER(c.firstName)     LIKE LOWER(CONCAT('%',CAST(:keyword AS string),'%'))
                OR LOWER(c.lastName)      LIKE LOWER(CONCAT('%',CAST(:keyword AS string),'%'))
                OR LOWER(c.caretakerTitle) LIKE LOWER(CONCAT('%',CAST(:keyword AS string),'%'))
                OR LOWER(c.description)   LIKE LOWER(CONCAT('%',CAST(:keyword AS string),'%'))
            )
        """)
    Slice<Caretaker> searchCaretakers(
            @Param("keyword") String keyword,
            @Param("typeId")  Long typeId,
            Pageable pageable
    );
}