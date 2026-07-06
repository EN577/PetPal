package org.pim.cc2526.petpal_api.utils.mappers;

import org.pim.cc2526.petpal_api.models.dto.petmarkt.cart.CartResponseDto;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.cart_item.CartItemResponseDto;
import org.pim.cc2526.petpal_api.models.entities.Cart;
import org.pim.cc2526.petpal_api.models.entities.CartItem;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.util.List;

@Component
public class CartMapper {

    public CartResponseDto toResponse(Cart cart, List<CartItem> items) {
        List<CartItemResponseDto> itemDtos = items.stream()
                .map(this::toItemResponse)
                .toList();

        BigDecimal total = itemDtos.stream()
                .map(CartItemResponseDto::getSubtotal)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        return CartResponseDto.builder()
                .cartId(cart.getId())
                .items(itemDtos)
                .total(total)
                .build();
    }

    public CartItemResponseDto toItemResponse(CartItem item) {
        BigDecimal subtotal = item.getProduct().getUnitPrice()
                .multiply(BigDecimal.valueOf(item.getQuantity()));
        return CartItemResponseDto.builder()
                .itemId(item.getId())
                .productId(item.getProduct().getId())
                .productName(item.getProduct().getProductName())
                .unitPrice(item.getProduct().getUnitPrice())
                .quantity(item.getQuantity())
                .subtotal(subtotal)
                .build();
    }
}