package org.pim.cc2526.petpal_api.services.user;

import org.junit.jupiter.api.Test;
import org.pim.cc2526.petpal_api.exceptions.NotFoundException;
import org.pim.cc2526.petpal_api.models.repositories.BreedRepository;
import org.pim.cc2526.petpal_api.models.repositories.PetRepository;
import org.pim.cc2526.petpal_api.models.repositories.UserRepository;
import org.pim.cc2526.petpal_api.utils.mappers.PetMapper;

import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class PetServiceTest {

    private final PetRepository petRepository = mock(PetRepository.class);
    private final PetMapper petMapper = mock(PetMapper.class);
    private final PetService service = new PetService(
            petRepository,
            mock(UserRepository.class),
            mock(BreedRepository.class),
            petMapper
    );

    @Test
    void shouldRejectPetAccess_whenPetDoesNotBelongToUser() {
        when(petRepository.findByIdAndOwner_Id(99L, 1L)).thenReturn(Optional.empty());

        assertThatThrownBy(() -> service.getPetById(99L, 1L))
                .isInstanceOf(NotFoundException.class)
                .hasMessage("Pet not found");

        verify(petRepository).findByIdAndOwner_Id(99L, 1L);
        verify(petMapper, never()).toDto(org.mockito.ArgumentMatchers.any());
    }
}
