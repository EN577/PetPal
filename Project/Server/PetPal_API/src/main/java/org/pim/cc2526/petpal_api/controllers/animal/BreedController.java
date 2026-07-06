package org.pim.cc2526.petpal_api.controllers.animal;

import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.models.dto.animal.BreedResponseDto;
import org.pim.cc2526.petpal_api.models.entities.Breed;
import org.pim.cc2526.petpal_api.models.repositories.BreedRepository;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/public/breeds")
@RequiredArgsConstructor
public class BreedController {

    private final BreedRepository breedRepository;

    @GetMapping
    public ResponseEntity<List<BreedResponseDto>> getAll(
            @RequestParam(required = false) Long animalTypeId) {

        List<Breed> results = animalTypeId != null
                ? breedRepository.findAllByAnimalType_Id(animalTypeId)
                : breedRepository.findAll();

        return ResponseEntity.ok(
                results.stream()
                        .map(b -> new BreedResponseDto(
                                b.getId(),
                                b.getBreedName(),
                                b.getAnimalType().getId())
                        )
                        .toList()
        );
    }
}
