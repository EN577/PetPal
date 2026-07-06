package org.pim.cc2526.petpal_api.controllers.animal;

import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.models.dto.animal.AnimalTypeResponseDto;
import org.pim.cc2526.petpal_api.models.entities.AnimalType;
import org.pim.cc2526.petpal_api.models.repositories.AnimalTypeRepository;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/public/animal-types")
@RequiredArgsConstructor
public class AnimalTypeController {

    private final AnimalTypeRepository animalTypeRepository;

    @GetMapping
    public ResponseEntity<List<AnimalTypeResponseDto>> getAll(
            @RequestParam(required = false) Long kingdomId) {

        List<AnimalType> results = kingdomId != null
                ? animalTypeRepository.findAllByKingdom_Id(kingdomId)
                : animalTypeRepository.findAll();

        return ResponseEntity.ok(
                results.stream()
                        .map(t -> new AnimalTypeResponseDto(
                                t.getId(),
                                t.getTypeName(),
                                t.getKingdom().getId())
                        )
                        .toList()
        );
    }
}