package org.pim.cc2526.petpal_api.controllers.pettopia;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.models.dto.pettopia.caretaker.CaretakerRequestDto;
import org.pim.cc2526.petpal_api.models.dto.pettopia.caretaker.CaretakerResponseDto;
import org.pim.cc2526.petpal_api.services.pettopia.CaretakerService;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/caretakers")
@RequiredArgsConstructor
public class CaretakerController {

    private final CaretakerService caretakerService;

    //region USER ENDPOINTS

    @GetMapping
    public ResponseEntity<Slice<CaretakerResponseDto>> search(
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) Long typeId,
            @PageableDefault(size = 20) Pageable pageable) {
        return ResponseEntity.ok(caretakerService.search(keyword, typeId, pageable));
    }

    @GetMapping("/{id}")
    public ResponseEntity<CaretakerResponseDto> getById(@PathVariable Long id) {
        return ResponseEntity.ok(caretakerService.getById(id));
    }

    //endregion

    //region ADMIN ENDPOINTS

    @PostMapping
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<CaretakerResponseDto> create(
            @Valid @RequestBody CaretakerRequestDto req
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(caretakerService.create(req));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<CaretakerResponseDto> update(
            @PathVariable Long id,
            @Valid @RequestBody CaretakerRequestDto req
    ) {
        return ResponseEntity.ok(caretakerService.update(id, req));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        caretakerService.delete(id);
        return ResponseEntity.noContent().build();
    }

    //endregion
}
