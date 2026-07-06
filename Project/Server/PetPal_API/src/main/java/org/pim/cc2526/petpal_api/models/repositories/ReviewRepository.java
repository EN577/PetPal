package org.pim.cc2526.petpal_api.models.repositories;

import org.pim.cc2526.petpal_api.models.entities.Review;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.CrudRepository;
import org.springframework.data.repository.query.Param;

public interface ReviewRepository extends CrudRepository<Review, Long> {

    Slice<Review> findAllByIdProductId(Long productId, Pageable pageable);

    boolean existsByUserIdAndIdProductId(Long userId, Long productId);

    @Query("""
        SELECT COUNT(r) > 0 FROM Review r
        WHERE r.user.id = :userId
          AND r.idProduct.id = :productId
        """)
    boolean hasUserReviewedProduct(
            @Param("userId")    Long userId,
            @Param("productId") Long productId
    );
}