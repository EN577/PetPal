package org.pim.cc2526.petpal_api.controllers.petcare24;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.models.dto.petcare24.favorite_clinic.FavoriteClinicRequestDto;
import org.pim.cc2526.petpal_api.models.dto.petcare24.favorite_clinic.FavoriteClinicResponseDto;
import org.pim.cc2526.petpal_api.security.CustomUserDetails;
import org.pim.cc2526.petpal_api.services.petcare24.FavoriteClinicService;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/favorites/clinics")
@RequiredArgsConstructor
public class FavoriteClinicController {

    private final FavoriteClinicService favoriteClinicService;

    @GetMapping
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<Slice<FavoriteClinicResponseDto>> list(
            @AuthenticationPrincipal CustomUserDetails principal,
            @PageableDefault(size = 20) Pageable pageable
    ) {
        return ResponseEntity.ok(favoriteClinicService.listOwn(principal.getId(), pageable));
    }

    @PostMapping
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<FavoriteClinicResponseDto> add(
            @Valid @RequestBody FavoriteClinicRequestDto req,
            @AuthenticationPrincipal CustomUserDetails principal
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(favoriteClinicService.add(principal.getId(), req));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<Void> remove(
            @PathVariable Long id,
            @AuthenticationPrincipal CustomUserDetails principal
    ) {
        favoriteClinicService.remove(principal.getId(), id);
        return ResponseEntity.noContent().build();
    }
}