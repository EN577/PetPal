package org.pim.cc2526.petpal_api.services.user;

import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.exceptions.NotFoundException;
import org.pim.cc2526.petpal_api.models.dto.pet.PetRequestDto;
import org.pim.cc2526.petpal_api.models.dto.pet.PetResponseDto;
import org.pim.cc2526.petpal_api.models.entities.Breed;
import org.pim.cc2526.petpal_api.models.entities.Pet;
import org.pim.cc2526.petpal_api.models.entities.User;
import org.pim.cc2526.petpal_api.models.repositories.BreedRepository;
import org.pim.cc2526.petpal_api.models.repositories.PetRepository;
import org.pim.cc2526.petpal_api.models.repositories.UserRepository;
import org.pim.cc2526.petpal_api.utils.mappers.PetMapper;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class PetService {
    private final PetRepository petRepository;
    private final UserRepository userRepository;
    private final BreedRepository breedRepository;
    private final PetMapper petMapper;

    @Transactional
    public Slice<PetResponseDto> getMyPets(Long userId, Pageable pageable) {
        return petRepository.findAllByOwner_Id(userId, pageable)
                .map(petMapper::toDto);
    }

    @Transactional
    public PetResponseDto getPetById(Long petId, Long userId) {
        Pet pet = petRepository.findByIdAndOwner_Id(petId, userId)
                .orElseThrow(() -> new NotFoundException("Pet not found"));
        return petMapper.toDto(pet);
    }

    @Transactional
    public PetResponseDto createPet(PetRequestDto dto, Long userId) {
        User owner = userRepository.findById(userId)
                .orElseThrow(() -> new NotFoundException("User not found"));

        Breed breed = fetchBreedById(dto.getBreedId());

        Pet pet = Pet.builder()
                .owner(owner)
                .breed(breed)
                .name(dto.getName())
                .birthDate(dto.getDateOfBirth())
                .image(dto.getImage())
                .build();

        return petMapper.toDto(petRepository.save(pet));
    }

    @Transactional
    public PetResponseDto updatePet(Long petId, PetRequestDto dto, Long userId) {
        Pet pet = petRepository.findByIdAndOwner_Id(petId, userId)
                .orElseThrow(() -> new NotFoundException("Pet not found"));

        petMapper.updateEntityFromDto(dto, pet);
        pet.setBreed(fetchBreedById(dto.getBreedId()));

        return petMapper.toDto(petRepository.save(pet));
    }

    @Transactional
    public void deletePet(Long petId, Long userId) {
        if (!petRepository.existsByIdAndOwner_Id(petId, userId)) {
            throw new NotFoundException("Pet not found");
        }
        petRepository.deleteById(petId);
    }



    private Breed fetchBreedById(Long breedId) {
        return breedRepository.findById(breedId)
                .orElseThrow(() -> new NotFoundException("Breed not found with id: " + breedId));
    }
}
