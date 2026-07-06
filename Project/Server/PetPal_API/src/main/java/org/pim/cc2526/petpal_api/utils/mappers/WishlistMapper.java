package org.pim.cc2526.petpal_api.utils.mappers;

import org.pim.cc2526.petpal_api.models.dto.petmarkt.wishlist.WishlistResponseDto;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.wishlist_item.WishlistItemResponseDto;
import org.pim.cc2526.petpal_api.models.entities.Wishlist;
import org.pim.cc2526.petpal_api.models.entities.WishlistItem;
import org.springframework.stereotype.Component;

import java.util.List;

@Component
public class WishlistMapper {

    public WishlistResponseDto toResponse(Wishlist wishlist, List<WishlistItem> items) {
        return WishlistResponseDto.builder()
                .wishlistId(wishlist.getId())
                .items(items.stream().map(this::toItemResponse).toList())
                .build();
    }

    public WishlistItemResponseDto toItemResponse(WishlistItem item) {
        return WishlistItemResponseDto.builder()
                .itemId(item.getId())
                .productId(item.getProduct().getId())
                .productName(item.getProduct().getProductName())
                .unitPrice(item.getProduct().getUnitPrice())
                .build();
    }
}