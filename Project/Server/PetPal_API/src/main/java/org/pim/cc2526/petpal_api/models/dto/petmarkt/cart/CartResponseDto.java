package org.pim.cc2526.petpal_api.models.dto.petmarkt.cart;

import lombok.*;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.cart_item.CartItemResponseDto;

import java.math.BigDecimal;
import java.util.List;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class CartResponseDto {
    private Long cartId;
    private List<CartItemResponseDto> items;
    private BigDecimal total;
}