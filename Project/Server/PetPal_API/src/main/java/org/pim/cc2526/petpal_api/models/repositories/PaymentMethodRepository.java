package org.pim.cc2526.petpal_api.models.repositories;

import org.pim.cc2526.petpal_api.models.entities.PaymentMethod;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.data.repository.CrudRepository;

import java.util.List;
import java.util.Optional;

public interface PaymentMethodRepository extends CrudRepository<PaymentMethod, Long> {
    Slice<PaymentMethod> findAllByUserId(Long userId, Pageable pageable);
    Optional<PaymentMethod> findByIdAndUserId(Long id, Long userId);

    List<PaymentMethod> getPaymentMethodsByUserId(Long userId);
}
