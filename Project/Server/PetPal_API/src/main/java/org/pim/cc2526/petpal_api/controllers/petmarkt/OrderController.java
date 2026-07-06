package org.pim.cc2526.petpal_api.controllers.petmarkt;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.order.OrderRequestDto;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.order.OrderResponseDto;
import org.pim.cc2526.petpal_api.security.CustomUserDetails;
import org.pim.cc2526.petpal_api.services.petmarkt.OrderService;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/orders")
@RequiredArgsConstructor
public class OrderController {

    private final OrderService orderService;

    @PostMapping
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<OrderResponseDto> createOrder(
            @Valid @RequestBody OrderRequestDto req,
            @AuthenticationPrincipal CustomUserDetails principal
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(orderService.createOrder(principal.getId(), req));
    }

    @GetMapping
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<Slice<OrderResponseDto>> listOwn(
            @PageableDefault(size = 20) Pageable pageable,
            @AuthenticationPrincipal CustomUserDetails principal
    ) {
        return ResponseEntity.ok(orderService.listOwn(principal.getId(), pageable));
    }

    @GetMapping("/{id}")
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<OrderResponseDto> getOwn(
            @PathVariable Long id,
            @AuthenticationPrincipal CustomUserDetails principal
    ) {
        return ResponseEntity.ok(orderService.getOwn(principal.getId(), id));
    }
}
