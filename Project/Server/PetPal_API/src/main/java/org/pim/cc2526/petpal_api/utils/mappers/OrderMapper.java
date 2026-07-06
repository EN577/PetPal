package org.pim.cc2526.petpal_api.utils.mappers;

import org.pim.cc2526.petpal_api.models.dto.petmarkt.order.OrderResponseDto;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.order_item.OrderItemResponseDto;
import org.pim.cc2526.petpal_api.models.entities.Delivery;
import org.pim.cc2526.petpal_api.models.entities.DeliveryStatus;
import org.pim.cc2526.petpal_api.models.entities.Order;
import org.pim.cc2526.petpal_api.models.entities.OrdersProduct;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.util.List;

@Component
public class OrderMapper {

    public OrderResponseDto toResponse(Order order, List<OrdersProduct> items) {
        Delivery delivery = order.getDelivery();
        DeliveryStatus status   = delivery != null ? delivery.getStatus() : null;

        List<OrderItemResponseDto> itemDtos = items.stream()
                .map(this::toItemResponse)
                .toList();

        return OrderResponseDto.builder()
                .id(order.getId())
                .createdAt(order.getCreatedAt())
                .totalPrice(order.getTotalPrice())
                .deliveryAddress(delivery  != null ? delivery.getAddress()    : null)
                .deliveryCountry(delivery  != null ? delivery.getCountry()    : null)
                .deliveryPostalCode(delivery != null ? delivery.getPostalCode() : null)
                .deliveryStatus(status     != null ? status.getStatus()       : null)
                .paymentType(order.getPaymentMethod() != null
                        ? order.getPaymentMethod().getType()
                        : extractTypeFromDetails(order.getPaymentDetails()))
                .items(itemDtos)
                .build();
    }

    public OrderItemResponseDto toItemResponse(OrdersProduct op) {
        return OrderItemResponseDto.builder()
                .productId(op.getProduct().getId())
                .productName(op.getProduct().getProductName())
                .quantity(op.getQuantity())
                .unitPrice(op.getUnitPrice())
                .subtotal(op.getUnitPrice().multiply(BigDecimal.valueOf(op.getQuantity())))
                .build();
    }

    private String extractTypeFromDetails(String details) {
        if (details == null) return null;
        return "ONE_TIME";
    }
}