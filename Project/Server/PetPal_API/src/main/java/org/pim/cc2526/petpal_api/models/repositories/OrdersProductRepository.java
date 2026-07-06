package org.pim.cc2526.petpal_api.models.repositories;

import org.pim.cc2526.petpal_api.models.entities.OrdersProduct;
import org.springframework.data.repository.CrudRepository;

import java.util.List;

public interface OrdersProductRepository extends CrudRepository<OrdersProduct, Long> {
    List<OrdersProduct> findAllByOrderId(Long orderId);
}
