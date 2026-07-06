package org.pim.cc2526.petpal_api.models.repositories;

import org.pim.cc2526.petpal_api.models.entities.Order;
import org.pim.cc2526.petpal_api.models.entities.PaymentMethod;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.CrudRepository;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface OrderRepository extends CrudRepository<Order, Long> {
    Slice<Order> findAllByUserId(Long userId, Pageable pageable);

    @Query("""
        SELECT CASE WHEN COUNT(op) > 0 THEN true ELSE false END
        FROM OrdersProduct op
        WHERE op.order.user.id = :userId
          AND op.product.id      = :productId
          AND op.order.delivery.status.status = 'DELIVERED'
        """)
    boolean hasUserPurchasedProduct(
            @Param("userId")    Long userId,
            @Param("productId") Long productId
    );

    List<Order> findByPaymentMethod_Id(Long id);

    List<Order> findByPaymentMethod(PaymentMethod paymentMethod);
}