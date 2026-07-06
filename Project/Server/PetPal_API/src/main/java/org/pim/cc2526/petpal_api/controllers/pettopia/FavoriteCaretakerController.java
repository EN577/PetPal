package org.pim.cc2526.petpal_api.controllers.pettopia;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.models.dto.pettopia.favorite_caretaker.FavoriteCaretakerRequestDto;
import org.pim.cc2526.petpal_api.models.dto.pettopia.favorite_caretaker.FavoriteCaretakerResponseDto;
import org.pim.cc2526.petpal_api.security.CustomUserDetails;
import org.pim.cc2526.petpal_api.services.pettopia.FavoriteCaretakerService;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/favorites/caretakers")
@RequiredArgsConstructor
public class FavoriteCaretakerController {

    private final FavoriteCaretakerService favoriteCaretakerService;

    @GetMapping
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<Slice<FavoriteCaretakerResponseDto>> list(
            @AuthenticationPrincipal CustomUserDetails principal,
            @PageableDefault(size = 20) Pageable pageable
            ) {
        return ResponseEntity.ok(favoriteCaretakerService.listOwn(principal.getId(), pageable));
    }

    @PostMapping
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<FavoriteCaretakerResponseDto> add(
            @Valid @RequestBody FavoriteCaretakerRequestDto req,
            @AuthenticationPrincipal CustomUserDetails principal
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(favoriteCaretakerService.add(principal.getId(), req));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<Void> remove(
            @PathVariable Long id,
            @AuthenticationPrincipal CustomUserDetails principal
    ) {
        favoriteCaretakerService.remove(principal.getId(), id);
        return ResponseEntity.noContent().build();
    }
}
