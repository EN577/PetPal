package org.pim.cc2526.petpal_api.controllers.user;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.models.dto.pet.PetRequestDto;
import org.pim.cc2526.petpal_api.models.dto.pet.PetResponseDto;
import org.pim.cc2526.petpal_api.security.CustomUserDetails;
import org.pim.cc2526.petpal_api.services.user.PetService;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/pets")
@RequiredArgsConstructor
public class PetController {

    private final PetService petService;

    @GetMapping
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<Slice<PetResponseDto>> getMyPets(
            @AuthenticationPrincipal CustomUserDetails principal,
            @PageableDefault(size = 20) Pageable pageable) {

        return ResponseEntity.ok(petService.getMyPets(principal.getId(), pageable));
    }

    @GetMapping("/{id}")
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<PetResponseDto> getPetById(
            @PathVariable Long id,
            @AuthenticationPrincipal CustomUserDetails principal) {

        return ResponseEntity.ok(petService.getPetById(id, principal.getId()));
    }

    @PostMapping
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<PetResponseDto> createPet(
            @Valid @RequestBody PetRequestDto dto,
            @AuthenticationPrincipal CustomUserDetails principal) {

        return ResponseEntity.status(HttpStatus.CREATED)
                .body(petService.createPet(dto, principal.getId()));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<PetResponseDto> updatePet(
            @PathVariable Long id,
            @Valid @RequestBody PetRequestDto dto,
            @AuthenticationPrincipal CustomUserDetails principal) {

        return ResponseEntity.ok(petService.updatePet(id, dto, principal.getId()));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<Void> deletePet(
            @PathVariable Long id,
            @AuthenticationPrincipal CustomUserDetails principal) {

        petService.deletePet(id, principal.getId());
        return ResponseEntity.noContent().build();
    }
}
