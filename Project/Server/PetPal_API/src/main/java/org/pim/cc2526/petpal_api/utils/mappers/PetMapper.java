package org.pim.cc2526.petpal_api.utils.mappers;

import org.pim.cc2526.petpal_api.models.dto.pet.PetRequestDto;
import org.pim.cc2526.petpal_api.models.dto.pet.PetResponseDto;
import org.pim.cc2526.petpal_api.models.entities.Pet;
import org.springframework.stereotype.Component;

@Component
public class PetMapper {
    public PetResponseDto toDto(Pet pet) {
        return PetResponseDto.builder()
                .id(pet.getId())
                .name(pet.getName())
                .breedId(pet.getBreed().getId())
                .dateOfBirth(pet.getBirthDate())
                .ownerId(pet.getOwner().getId())
                .image(pet.getImage())
                .build();
    }

    public void updateEntityFromDto(PetRequestDto dto, Pet pet) {
        pet.setName(dto.getName());
        pet.setBirthDate(dto.getDateOfBirth());
        pet.setImage(dto.getImage());
    }
}
