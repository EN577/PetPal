package org.pim.cc2526.petpal_api.controllers.petmarkt;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.wishlist.WishlistResponseDto;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.wishlist_item.WishlistItemRequestDto;
import org.pim.cc2526.petpal_api.security.CustomUserDetails;
import org.pim.cc2526.petpal_api.services.petmarkt.WishlistService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/wishlist")
@RequiredArgsConstructor
public class WishlistController {

    private final WishlistService wishlistService;

    @GetMapping
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<WishlistResponseDto> getWishlist(
            @AuthenticationPrincipal CustomUserDetails principal
    ) {
        return ResponseEntity.ok(wishlistService.getWishlist(principal.getId()));
    }

    @PostMapping("/items")
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<WishlistResponseDto> addItem(
            @Valid @RequestBody WishlistItemRequestDto req,
            @AuthenticationPrincipal CustomUserDetails principal
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(wishlistService.addItem(principal.getId(), req));
    }

    @DeleteMapping("/items/{itemId}")
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<WishlistResponseDto> removeItem(
            @PathVariable Long itemId,
            @AuthenticationPrincipal CustomUserDetails principal
    ) {
        return ResponseEntity.ok(wishlistService.removeItem(principal.getId(), itemId));
    }
}