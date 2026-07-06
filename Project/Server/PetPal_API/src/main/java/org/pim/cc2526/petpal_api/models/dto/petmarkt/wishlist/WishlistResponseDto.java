package org.pim.cc2526.petpal_api.models.dto.petmarkt.wishlist;

import lombok.*;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.wishlist_item.WishlistItemResponseDto;

import java.util.List;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class WishlistResponseDto {
    private Long wishlistId;
    private List<WishlistItemResponseDto> items;
}