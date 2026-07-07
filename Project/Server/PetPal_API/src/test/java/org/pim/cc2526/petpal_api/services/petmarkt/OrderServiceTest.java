package org.pim.cc2526.petpal_api.services.petmarkt;

import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.order.OrderRequestDto;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.order.OrderResponseDto;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.payment_info.PaymentInfoDto;
import org.pim.cc2526.petpal_api.models.entities.Cart;
import org.pim.cc2526.petpal_api.models.entities.CartItem;
import org.pim.cc2526.petpal_api.models.entities.Delivery;
import org.pim.cc2526.petpal_api.models.entities.DeliveryStatus;
import org.pim.cc2526.petpal_api.models.entities.Order;
import org.pim.cc2526.petpal_api.models.entities.Product;
import org.pim.cc2526.petpal_api.models.entities.User;
import org.pim.cc2526.petpal_api.models.repositories.CartItemRepository;
import org.pim.cc2526.petpal_api.models.repositories.CartRepository;
import org.pim.cc2526.petpal_api.models.repositories.DeliveryRepository;
import org.pim.cc2526.petpal_api.models.repositories.DeliveryStatusRepository;
import org.pim.cc2526.petpal_api.models.repositories.OrderRepository;
import org.pim.cc2526.petpal_api.models.repositories.OrdersProductRepository;
import org.pim.cc2526.petpal_api.models.repositories.PaymentMethodRepository;
import org.pim.cc2526.petpal_api.models.repositories.ProductRepository;
import org.pim.cc2526.petpal_api.models.repositories.UserRepository;
import org.pim.cc2526.petpal_api.utils.Consts;
import org.pim.cc2526.petpal_api.utils.mappers.OrderMapper;
import tools.jackson.databind.ObjectMapper;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyList;
import static org.mockito.ArgumentMatchers.nullable;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class OrderServiceTest {

    private final OrderRepository orderRepo = mock(OrderRepository.class);
    private final OrdersProductRepository ordersProductRepo = mock(OrdersProductRepository.class);
    private final CartRepository cartRepo = mock(CartRepository.class);
    private final CartItemRepository cartItemRepo = mock(CartItemRepository.class);
    private final ProductRepository productRepo = mock(ProductRepository.class);
    private final PaymentMethodRepository paymentMethodRepo = mock(PaymentMethodRepository.class);
    private final DeliveryStatusRepository deliveryStatusRepo = mock(DeliveryStatusRepository.class);
    private final DeliveryRepository deliveryRepo = mock(DeliveryRepository.class);
    private final OrderMapper mapper = mock(OrderMapper.class);
    private final UserRepository userRepository = mock(UserRepository.class);
    private final OrderService service = new OrderService(
            orderRepo,
            ordersProductRepo,
            cartRepo,
            cartItemRepo,
            productRepo,
            paymentMethodRepo,
            deliveryStatusRepo,
            deliveryRepo,
            mapper,
            userRepository,
            new ObjectMapper()
    );

    @Test
    void createOrderDecreasesStockAtomicallyAndStoresValidMaskedPaymentJson() throws Exception {
        Cart cart = new Cart();
        cart.setId(10L);
        Product product = new Product();
        product.setId(20L);
        product.setProductName("Dry food");
        product.setStock(4);
        product.setUnitPrice(new BigDecimal("12.50"));
        CartItem item = new CartItem();
        item.setProduct(product);
        item.setQuantity(2);
        User user = new User();
        user.setId(1L);
        DeliveryStatus pending = new DeliveryStatus();
        pending.setStatus(Consts.DELIVERY_STATUS_PENDING);

        when(cartRepo.findByUserId(1L)).thenReturn(Optional.of(cart));
        when(cartItemRepo.findAllByCartId(10L)).thenReturn(List.of(item));
        when(deliveryStatusRepo.findByStatus(Consts.DELIVERY_STATUS_PENDING)).thenReturn(Optional.of(pending));
        when(userRepository.findById(1L)).thenReturn(Optional.of(user));
        when(deliveryRepo.save(any(Delivery.class))).thenAnswer(invocation -> invocation.getArgument(0));
        when(orderRepo.save(any(Order.class))).thenAnswer(invocation -> {
            Order order = invocation.getArgument(0);
            order.setId(99L);
            return order;
        });
        when(productRepo.decreaseStockIfAvailable(20L, 2)).thenReturn(1);
        when(ordersProductRepo.findAllByOrderId(nullable(Long.class))).thenReturn(List.of());
        when(mapper.toResponse(any(Order.class), anyList())).thenReturn(OrderResponseDto.builder().id(99L).build());

        PaymentInfoDto payment = PaymentInfoDto.builder()
                .type(OrderService.CREDIT_CARD)
                .cardNumber("4111111111111234")
                .expiry("12/30")
                .cvv("987")
                .cardholderName("Ana \"Pet\"")
                .saveMethod(false)
                .build();
        OrderRequestDto request = OrderRequestDto.builder()
                .address("Calle 1")
                .country("Spain")
                .postalCode("08001")
                .paymentInfo(payment)
                .build();

        service.createOrder(1L, request);

        verify(productRepo).decreaseStockIfAvailable(20L, 2);
        verify(productRepo, never()).save(product);
        ArgumentCaptor<Order> orderCaptor = ArgumentCaptor.forClass(Order.class);
        verify(orderRepo).save(orderCaptor.capture());
        String details = orderCaptor.getValue().getPaymentDetails();
        var json = new ObjectMapper().readTree(details);
        assertThat(json.get("last4").asString()).isEqualTo("1234");
        assertThat(json.get("cardholderName").asString()).isEqualTo("Ana \"Pet\"");
        assertThat(details).doesNotContain("4111111111111234", "987");
    }
}
