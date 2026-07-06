package org.pim.cc2526.petpal_api.models.dto.animal;

import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class BreedResponseDto {
    Long id;
    String breedName;
    Long animalTypeId;
}
