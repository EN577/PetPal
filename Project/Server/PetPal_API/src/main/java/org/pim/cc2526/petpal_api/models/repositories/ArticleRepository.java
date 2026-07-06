package org.pim.cc2526.petpal_api.models.repositories;

import org.pim.cc2526.petpal_api.models.entities.Article;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.CrudRepository;
import org.springframework.data.repository.query.Param;

public interface ArticleRepository extends CrudRepository<Article, Long> {
    @Query("""
        SELECT a FROM Article a
        LEFT JOIN FETCH a.animalType
        WHERE (:animalTypeId IS NULL OR a.animalType.id = :animalTypeId)
          AND (:keyword    IS NULL OR LOWER(a.title) LIKE LOWER(CONCAT('%', CAST(:keyword AS string), '%')))
        """)
    Slice<Article> findAllWithFilters(
            @Param("animalTypeId") Long animalTypeId,
            @Param("keyword")      String keyword,
            Pageable pageable);
}
