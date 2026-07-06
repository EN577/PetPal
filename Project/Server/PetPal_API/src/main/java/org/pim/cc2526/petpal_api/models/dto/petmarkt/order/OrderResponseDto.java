package org.pim.cc2526.petpal_api.models.dto.petmarkt.order;

import lombok.*;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.order_item.OrderItemResponseDto;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class OrderResponseDto {
    private Long id;
    private Instant createdAt;
    private BigDecimal totalPrice;
    private String deliveryAddress;
    private String deliveryCountry;
    private String deliveryPostalCode;
    private String deliveryStatus;
    private String paymentType;
    private List<OrderItemResponseDto> items;
}