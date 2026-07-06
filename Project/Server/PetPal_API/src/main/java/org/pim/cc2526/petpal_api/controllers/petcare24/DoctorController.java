package org.pim.cc2526.petpal_api.controllers.petcare24;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.models.dto.petcare24.doctor.DoctorRequestDto;
import org.pim.cc2526.petpal_api.models.dto.petcare24.doctor.DoctorResponseDto;
import org.pim.cc2526.petpal_api.services.petcare24.DoctorService;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/doctors")
@RequiredArgsConstructor
public class DoctorController {

    private final DoctorService doctorService;

    //region USER ENDPOINTS

    @GetMapping
    public ResponseEntity<Slice<DoctorResponseDto>> list(
            @RequestParam(required = false) Long clinicId,
            @PageableDefault(size = 20) Pageable pageable
    ) {
        return ResponseEntity.ok(doctorService.list(clinicId, pageable));
    }

    @GetMapping("/{id}")
    public ResponseEntity<DoctorResponseDto> getById(@PathVariable Long id) {
        return ResponseEntity.ok(doctorService.getById(id));
    }

    //endregion

    //region ADMIN ENDPOINTS

    @PostMapping
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<DoctorResponseDto> create(
            @Valid @RequestBody DoctorRequestDto req
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(doctorService.create(req));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<DoctorResponseDto> update(
            @PathVariable Long id,
            @Valid @RequestBody DoctorRequestDto req
    ) {
        return ResponseEntity.ok(doctorService.update(id, req));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        doctorService.delete(id);
        return ResponseEntity.noContent().build();
    }

    //endregion
}
