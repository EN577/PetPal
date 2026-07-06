package org.pim.cc2526.petpal_api.controllers.animal;

import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.models.dto.animal.AnimalKingdomResponseDto;
import org.pim.cc2526.petpal_api.models.repositories.AnimalKingdomRepository;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/public/animal-kingdoms")
@RequiredArgsConstructor
public class AnimalKingdomController {

    private final AnimalKingdomRepository animalKingdomRepository;

    @GetMapping
    public ResponseEntity<List<AnimalKingdomResponseDto>> getAll() {
        return ResponseEntity.ok(
                animalKingdomRepository.findAll().stream()
                        .map(k -> new AnimalKingdomResponseDto(k.getId(), k.getKingdomName()))
                        .toList()
        );
    }
}