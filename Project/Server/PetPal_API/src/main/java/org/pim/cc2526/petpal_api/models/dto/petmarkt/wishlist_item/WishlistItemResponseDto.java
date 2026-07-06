package org.pim.cc2526.petpal_api.models.dto.petmarkt.wishlist_item;

import lombok.*;

import java.math.BigDecimal;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class WishlistItemResponseDto {
    private Long itemId;
    private Long productId;
    private String productName;
    private BigDecimal unitPrice;
}