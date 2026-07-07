package org.pim.cc2526.petpal_api.models.repositories;

import org.pim.cc2526.petpal_api.models.entities.Product;
import org.pim.cc2526.petpal_api.utils.projections.RatingStats;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.CrudRepository;
import org.springframework.data.repository.query.Param;

public interface ProductRepository extends CrudRepository<Product, Long> {
    @Query("""
            SELECT p, COALESCE(AVG(r.rating), 0), COUNT(r)
            FROM Product p
            LEFT JOIN p.category c
            LEFT JOIN Review r ON r.idProduct = p
            WHERE
                (:categoryId IS NULL OR c.id = :categoryId)
              AND
                (:keyword IS NULL
                    OR LOWER(p.productName) LIKE LOWER(CONCAT('%', CAST(:keyword AS string), '%'))
                    OR LOWER(p.description) LIKE LOWER(CONCAT('%', CAST(:keyword AS string), '%'))
                )
            GROUP BY p
            """)
    Slice<Object[]> searchProducts(
            @Param("keyword") String keyword,
            @Param("categoryId") Long categoryId,
            Pageable pageable
    );

    @Query("""
            SELECT COALESCE(AVG(r.rating), 0), COUNT(r)
            FROM Review r
            WHERE r.idProduct.id = :productId
            """)
    RatingStats getRatingStats(@Param("productId") Long productId);

    @Modifying
    @Query("""
            UPDATE Product p
            SET p.stock = p.stock - :quantity
            WHERE p.id = :productId AND p.stock >= :quantity
            """)
    int decreaseStockIfAvailable(
            @Param("productId") Long productId,
            @Param("quantity") int quantity
    );
}
