package org.pim.cc2526.petpal_api.services.petmarkt;

import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.exceptions.NotFoundException;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.payment_info.PaymentInfoDto;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.payment_info.PaymentMethodResponseDto;
import org.pim.cc2526.petpal_api.models.entities.Order;
import org.pim.cc2526.petpal_api.models.entities.PaymentMethod;
import org.pim.cc2526.petpal_api.models.repositories.OrderRepository;
import org.pim.cc2526.petpal_api.models.repositories.PaymentMethodRepository;
import org.pim.cc2526.petpal_api.security.CustomUserDetails;
import org.pim.cc2526.petpal_api.utils.mappers.PaymentMethodMapper;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class PaymentMethodsService {
    private final PaymentMethodRepository paymentMethodRepository;
    private final OrderRepository orderRepository;
    private final PaymentMethodMapper mapper;

    public List<PaymentMethodResponseDto> getPaymentMethods(Long userId) {
        return paymentMethodRepository.getPaymentMethodsByUserId(userId).stream().map(
                mapper::toResponse
        ).toList();
    }

    public void deletePaymentMethods(Long userId) {
        List<PaymentMethod> paymentMethods = paymentMethodRepository.getPaymentMethodsByUserId(userId);

        paymentMethods.forEach(
                paymentMethod -> deleteOnePaymentMethod(userId, paymentMethod)
        );
    }

    public void deleteOnePaymentMethod(Long userId, Long paymentMethodId) {
        deleteOnePaymentMethod(
                userId,
                paymentMethodRepository.findById(paymentMethodId)
                        .orElseThrow(() -> new NotFoundException("PaymentMethod not found"))
        );
    }

    public void deleteOnePaymentMethod(Long userId, PaymentMethod paymentMethod) {
        Long pmUserId = paymentMethod.getUser().getId();
        if (!pmUserId.equals(userId)) {
            throw new AccessDeniedException("This Payment Method does not belong to this User");
        }

        List<Order> orders = orderRepository.findByPaymentMethod(paymentMethod);

        orders.forEach(order -> {
            order.setPaymentMethod(null);
            order.setPaymentDetails(paymentMethod.getDetails());
        });

        paymentMethodRepository.delete(paymentMethod);
    }
}
