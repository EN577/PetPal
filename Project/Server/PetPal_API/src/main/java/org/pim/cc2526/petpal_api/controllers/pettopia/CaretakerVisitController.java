package org.pim.cc2526.petpal_api.controllers.pettopia;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.models.dto.StatusChangeRequestDto;
import org.pim.cc2526.petpal_api.models.dto.petcare24.doctor_visit.DoctorVisitResponseDto;
import org.pim.cc2526.petpal_api.models.dto.pettopia.caretaker_visit.CaretakerVisitRequestDto;
import org.pim.cc2526.petpal_api.models.dto.pettopia.caretaker_visit.CaretakerVisitResponseDto;
import org.pim.cc2526.petpal_api.security.CustomUserDetails;
import org.pim.cc2526.petpal_api.services.pettopia.CaretakerVisitService;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/caretaker-visits")
@RequiredArgsConstructor
public class CaretakerVisitController {

    private final CaretakerVisitService visitService;

    private Long getUid(CustomUserDetails principal) {
        return principal.getId();
    }

    @PostMapping
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<CaretakerVisitResponseDto> book(
            @Valid @RequestBody CaretakerVisitRequestDto req,
            @AuthenticationPrincipal CustomUserDetails principal
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(visitService.book(getUid(principal), req));
    }

    @GetMapping
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<Slice<CaretakerVisitResponseDto>> listOwn(
            @AuthenticationPrincipal CustomUserDetails principal,
            @PageableDefault(size = 20) Pageable pageable
    ) {
        return ResponseEntity.ok(visitService.listOwn(getUid(principal), pageable));
    }

    @GetMapping("/history")
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<Slice<CaretakerVisitResponseDto>> history(
            @AuthenticationPrincipal CustomUserDetails principal,
            @PageableDefault(size = 20) Pageable pageable
    ) {
        return ResponseEntity.ok(visitService.history(getUid(principal), pageable));
    }

    @GetMapping("/{id}")
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<CaretakerVisitResponseDto> getOwn(
            @PathVariable Long id,
            @AuthenticationPrincipal CustomUserDetails principal
    ) {
        return ResponseEntity.ok(visitService.getOwn(getUid(principal), id));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<CaretakerVisitResponseDto> update(
            @PathVariable Long id,
            @Valid @RequestBody CaretakerVisitRequestDto req,
            @AuthenticationPrincipal CustomUserDetails principal
    ) {
        return ResponseEntity.ok(visitService.update(getUid(principal), id, req));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<Void> cancel(
            @PathVariable Long id,
            @AuthenticationPrincipal CustomUserDetails principal
    ) {
        visitService.cancel(getUid(principal), id);
        return ResponseEntity.noContent().build();
    }

    @PutMapping("/{id}/status")
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<CaretakerVisitResponseDto> updateStatus(
            @PathVariable Long id,
            @RequestBody @Valid StatusChangeRequestDto status,
            @AuthenticationPrincipal CustomUserDetails principal
    ) {
        return ResponseEntity.ok(visitService.updateStatus(id, status, principal.getId()));
    }

    @PutMapping("/{id}/status/admin")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<CaretakerVisitResponseDto> updateStatusAsAdmin(
            @PathVariable Long id,
            @RequestBody @Valid StatusChangeRequestDto status
    ) {
        return ResponseEntity.ok(visitService.updateStatusAsAdmin(id, status));
    }
}
