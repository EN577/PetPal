package org.pim.cc2526.petpal_api.controllers.petmarkt;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.cart.CartResponseDto;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.cart_item.CartItemRequestDto;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.cart_item.CartItemUpdateDto;
import org.pim.cc2526.petpal_api.security.CustomUserDetails;
import org.pim.cc2526.petpal_api.services.petmarkt.CartService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/cart")
@RequiredArgsConstructor
public class CartController {

    private final CartService cartService;

    @GetMapping
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<CartResponseDto> getCart(
            @AuthenticationPrincipal CustomUserDetails principal
    ) {
        return ResponseEntity.ok(cartService.getCart(principal.getId()));
    }

    @PostMapping("/items")
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<CartResponseDto> addItem(
            @Valid @RequestBody CartItemRequestDto req,
            @AuthenticationPrincipal CustomUserDetails principal
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(cartService.addItem(principal.getId(), req));
    }

    @PutMapping("/items/{itemId}")
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<CartResponseDto> updateItem(
            @PathVariable Long itemId,
            @Valid @RequestBody CartItemUpdateDto req,
            @AuthenticationPrincipal CustomUserDetails principal
    ) {
        return ResponseEntity.ok(cartService.updateItem(principal.getId(), itemId, req));
    }

    @DeleteMapping("/items/{itemId}")
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<CartResponseDto> removeItem(
            @PathVariable Long itemId,
            @AuthenticationPrincipal CustomUserDetails principal
    ) {
        return ResponseEntity.ok(cartService.removeItem(principal.getId(), itemId));
    }

    @DeleteMapping
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<Void> clearCart(
            @AuthenticationPrincipal CustomUserDetails principal
    ) {
        cartService.clearCart(principal.getId());
        return ResponseEntity.noContent().build();
    }
}