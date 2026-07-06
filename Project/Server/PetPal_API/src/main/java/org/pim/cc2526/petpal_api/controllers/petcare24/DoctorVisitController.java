package org.pim.cc2526.petpal_api.controllers.petcare24;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.models.dto.StatusChangeRequestDto;
import org.pim.cc2526.petpal_api.models.dto.petcare24.doctor_visit.DoctorVisitRequestDto;
import org.pim.cc2526.petpal_api.models.dto.petcare24.doctor_visit.DoctorVisitResponseDto;
import org.pim.cc2526.petpal_api.security.CustomUserDetails;
import org.pim.cc2526.petpal_api.services.petcare24.DoctorVisitService;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/doctor-visits")
@RequiredArgsConstructor
public class DoctorVisitController {

    private final DoctorVisitService visitService;

    @PostMapping
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<DoctorVisitResponseDto> book(
            @Valid @RequestBody DoctorVisitRequestDto req,
            @AuthenticationPrincipal CustomUserDetails principal
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(visitService.book(principal.getId(), req));
    }

    @GetMapping
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<Slice<DoctorVisitResponseDto>> listOwn(
            @AuthenticationPrincipal CustomUserDetails principal,
            @PageableDefault(size = 20) Pageable pageable
    ) {
        return ResponseEntity.ok(visitService.listOwn(principal.getId(), pageable));
    }

    @GetMapping("/history")
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<Slice<DoctorVisitResponseDto>> history(
            @AuthenticationPrincipal CustomUserDetails principal,
            @PageableDefault(size = 20) Pageable pageable
    ) {
        return ResponseEntity.ok(visitService.history(principal.getId(), pageable));
    }

    @GetMapping("/{id}")
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<DoctorVisitResponseDto> getOwn(
            @PathVariable Long id,
            @AuthenticationPrincipal CustomUserDetails principal
    ) {
        return ResponseEntity.ok(visitService.getOwn(principal.getId(), id));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<DoctorVisitResponseDto> update(
            @PathVariable Long id,
            @Valid @RequestBody DoctorVisitRequestDto req,
            @AuthenticationPrincipal CustomUserDetails principal
    ) {
        return ResponseEntity.ok(visitService.update(principal.getId(), id, req));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<Void> cancel(
            @PathVariable Long id,
            @AuthenticationPrincipal CustomUserDetails principal
    ) {
        visitService.cancel(principal.getId(), id);
        return ResponseEntity.noContent().build();
    }

    @PutMapping("/{id}/status")
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<DoctorVisitResponseDto> updateStatus(
            @PathVariable Long id,
            @RequestBody @Valid StatusChangeRequestDto status,
            @AuthenticationPrincipal CustomUserDetails principal
    ) {
        return ResponseEntity.ok(visitService.updateStatus(id, status, principal.getId()));
    }

    @PutMapping("/{id}/status/admin")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<DoctorVisitResponseDto> updateStatusAsAdmin(
            @PathVariable Long id,
            @RequestBody @Valid StatusChangeRequestDto status
    ) {
        return ResponseEntity.ok(visitService.updateStatusAsAdmin(id, status));
    }
}
