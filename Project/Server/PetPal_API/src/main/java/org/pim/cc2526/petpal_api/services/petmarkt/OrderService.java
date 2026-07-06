package org.pim.cc2526.petpal_api.services.petmarkt;

import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.exceptions.AlreadyExistsException;
import org.pim.cc2526.petpal_api.exceptions.NotFoundException;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.order.OrderRequestDto;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.order.OrderResponseDto;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.payment_info.PaymentInfoDto;
import org.pim.cc2526.petpal_api.models.entities.*;
import org.pim.cc2526.petpal_api.models.repositories.*;
import org.pim.cc2526.petpal_api.utils.Consts;
import org.pim.cc2526.petpal_api.utils.mappers.OrderMapper;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import tools.jackson.databind.ObjectMapper;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
@Transactional
public class OrderService {

    public static final String CREDIT_CARD = "CREDIT_CARD";
    public static final String PAYPAL = "PAYPAL";
    private final OrderRepository orderRepo;
    private final OrdersProductRepository ordersProductRepo;
    private final CartRepository cartRepo;
    private final CartItemRepository cartItemRepo;
    private final ProductRepository productRepo;
    private final PaymentMethodRepository paymentMethodRepo;
    private final DeliveryStatusRepository deliveryStatusRepo;
    private final DeliveryRepository deliveryRepo;
    private final OrderMapper mapper;
    private final UserRepository userRepository;
    private final ObjectMapper objectMapper = new ObjectMapper();


    public OrderResponseDto getOwn(Long userId, Long orderId) {
        Order order = orderRepo.findById(orderId)
                .orElseThrow(() -> new NotFoundException("Order not found: " + orderId));
        if (!order.getUser().getId().equals(userId))
            throw new AccessDeniedException("Order does not belong to you");
        List<OrdersProduct> lines = ordersProductRepo.findAllByOrderId(order.getId());
        return mapper.toResponse(order, lines);
    }

    public Slice<OrderResponseDto> listOwn(Long userId, Pageable pageable) {
        return orderRepo.findAllByUserId(userId, pageable)
                .map(order -> {
                    List<OrdersProduct> lines = ordersProductRepo.findAllByOrderId(order.getId());
                    return mapper.toResponse(order, lines);
                });
    }

    public OrderResponseDto createOrder(Long userId, OrderRequestDto req) {
        Cart cart = cartRepo.findByUserId(userId)
                .orElseThrow(() -> new NotFoundException("Cart not found"));
        List<CartItem> items = cartItemRepo.findAllByCartId(cart.getId());
        if (items.isEmpty())
            throw new IllegalArgumentException("Cart is empty");

        validatePaymentRequest(userId, req);

        BigDecimal total = BigDecimal.ZERO;
        for (CartItem item : items) {
            Product product = item.getProduct();
            if (product.getStock() < item.getQuantity())
                throw new IllegalArgumentException(
                        "Insufficient stock for: " + product.getProductName());
            total = total.add(product.getUnitPrice()
                    .multiply(BigDecimal.valueOf(item.getQuantity())));
        }

        DeliveryStatus pendingStatus = deliveryStatusRepo.findByStatus(Consts.DELIVERY_STATUS_PENDING)
                .orElseThrow(() -> new IllegalStateException("Delivery status PENDING not found"));

        Delivery delivery = new Delivery();
        delivery.setAddress(req.getAddress());
        delivery.setCountry(req.getCountry());
        delivery.setPostalCode(req.getPostalCode());
        delivery.setStatus(pendingStatus);
        deliveryRepo.save(delivery);

        Order order = new Order();
        order.setUser(findOrThrowUser(userId));
        order.setDelivery(delivery);
        order.setTotalPrice(total);
        order.setCreatedAt(Instant.now());

        if (req.getPaymentMethodId() != null) {
            PaymentMethod saved = paymentMethodRepo.findByIdAndUserId(req.getPaymentMethodId(), userId)
                    .orElseThrow(() -> new NotFoundException("Payment method not found or not yours"));
            order.setPaymentMethod(saved);
        } else {
            PaymentInfoDto info = req.getPaymentInfo();

            if (Boolean.TRUE.equals(info.getSaveMethod())) {
                PaymentMethod method = buildPaymentMethod(userId, info);
                order.setPaymentMethod(paymentMethodRepo.save(method));
            } else {
                order.setPaymentMethod(null);
                order.setPaymentDetails(buildMaskedDetails(info));
            }
        }

        orderRepo.save(order);

        for (CartItem item : items) {
            Product product = item.getProduct();

            OrdersProduct line = new OrdersProduct();
            line.setOrder(order);
            line.setProduct(product);
            line.setQuantity(item.getQuantity());
            line.setUnitPrice(product.getUnitPrice());
            ordersProductRepo.save(line);

            int updated = productRepo.decreaseStockIfAvailable(product.getId(), item.getQuantity());
            if (updated == 0) {
                throw new IllegalArgumentException(
                        "Insufficient stock for: " + product.getProductName());
            }
        }

        cartItemRepo.deleteAllByCartId(cart.getId());

        return mapper.toResponse(order, ordersProductRepo.findAllByOrderId(order.getId()));
    }

    private void validatePaymentRequest(Long userId, OrderRequestDto req) {
        if (req.getPaymentMethodId() != null) return;

        PaymentInfoDto info = req.getPaymentInfo();
        if (info == null)
            throw new IllegalArgumentException(
                    "Provide either a saved paymentMethodId or paymentInfo");

        validatePaymentFormat(info);

        if (Boolean.TRUE.equals(info.getSaveMethod())) {
            List<PaymentMethod> existing = paymentMethodRepo.getPaymentMethodsByUserId(userId);
            String duplicateKey = switch (info.getType().toUpperCase()) {
                case CREDIT_CARD -> info.getCardNumber().substring(12);
                case PAYPAL -> info.getPaypalEmail().toLowerCase();
                default -> null;
            };
            if (duplicateKey != null) {
                boolean alreadyExists = existing.stream()
                        .filter(m -> m.getType().equalsIgnoreCase(info.getType()))
                        .anyMatch(m -> m.getDetails() != null
                                && m.getDetails().contains(duplicateKey));
                if (alreadyExists)
                    throw new AlreadyExistsException(
                            "A payment method with these details is already saved");
            }
        }
    }

    private PaymentMethod buildPaymentMethod(Long userId, PaymentInfoDto info) {
        PaymentMethod method = new PaymentMethod();
        method.setUser(findOrThrowUser(userId));
        method.setType(info.getType().toUpperCase());
        method.setDetails(buildMaskedDetails(info));
        return method;
    }

    private User findOrThrowUser(Long userId) {
        return userRepository.findById(userId).orElseThrow(() -> new NotFoundException("User not found"));
    }

    private void validatePaymentFormat(PaymentInfoDto info) {
        switch (info.getType().toUpperCase()) {
            case CREDIT_CARD -> {
                if (info.getCardNumber() == null || !info.getCardNumber().matches("\\d{16}"))
                    throw new IllegalArgumentException("Card number must be 16 digits");
                if (info.getExpiry() == null || !info.getExpiry().matches("(0[1-9]|1[0-2])/\\d{2}"))
                    throw new IllegalArgumentException("Expiry must be MM/YY");
                if (info.getCvv() == null || !info.getCvv().matches("\\d{3,4}"))
                    throw new IllegalArgumentException("CVV must be 3 or 4 digits");
                if (info.getCardholderName() == null || info.getCardholderName().isBlank())
                    throw new IllegalArgumentException("Cardholder name is required");
            }
            case PAYPAL -> {
                if (info.getPaypalEmail() == null || !info.getPaypalEmail().contains("@"))
                    throw new IllegalArgumentException("Valid PayPal email is required");
            }
            default -> throw new IllegalArgumentException(
                    "Unsupported payment type: " + info.getType());
        }
    }

    private String buildMaskedDetails(PaymentInfoDto info) {
        Map<String, String> details = switch (info.getType().toUpperCase()) {
            case CREDIT_CARD -> Map.of(
                    "last4", info.getCardNumber().substring(12),
                    "brand", "CARD",
                    "expiry", info.getExpiry(),
                    "cardholderName", info.getCardholderName()
            );
            case PAYPAL -> Map.of("email", info.getPaypalEmail());
            default -> Map.of();
        };
        try {
            return objectMapper.writeValueAsString(details);
        } catch (Exception ex) {
            throw new IllegalStateException("Could not serialize payment details");
        }
    }
}
