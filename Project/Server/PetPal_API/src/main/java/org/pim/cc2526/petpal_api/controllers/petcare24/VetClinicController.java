package org.pim.cc2526.petpal_api.controllers.petcare24;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.models.dto.petcare24.vet_clinic.VetClinicRequestDto;
import org.pim.cc2526.petpal_api.models.dto.petcare24.vet_clinic.VetClinicResponseDto;
import org.pim.cc2526.petpal_api.services.petcare24.VetClinicService;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/vet-clinics")
@RequiredArgsConstructor
public class VetClinicController {

    private final VetClinicService clinicService;

    //region USER ENDPOINTS

    @GetMapping
    public ResponseEntity<Slice<VetClinicResponseDto>> search(
            @RequestParam(required = false) String keyword,
            @PageableDefault(size = 20) Pageable pageable
    ) {
        return ResponseEntity.ok(clinicService.search(keyword, pageable));
    }

    @GetMapping("/{id}")
    public ResponseEntity<VetClinicResponseDto> getById(@PathVariable Long id) {
        return ResponseEntity.ok(clinicService.getById(id));
    }

    //endregion

    //region ADMIN ENDPOINTS

    @GetMapping("/admin")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<List<VetClinicResponseDto>> adminList() {
        return ResponseEntity.ok(clinicService.findAll());
    }

    @PostMapping
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<VetClinicResponseDto> create(
            @Valid @RequestBody VetClinicRequestDto req
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(clinicService.create(req));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<VetClinicResponseDto> update(
            @PathVariable Long id,
            @Valid @RequestBody VetClinicRequestDto req
    ) {
        return ResponseEntity.ok(clinicService.updateById(id, req));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        clinicService.deleteById(id);
        return ResponseEntity.noContent().build();
    }

    //endregion
}