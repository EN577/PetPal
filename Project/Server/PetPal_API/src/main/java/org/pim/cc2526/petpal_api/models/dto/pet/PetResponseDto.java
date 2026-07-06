package org.pim.cc2526.petpal_api.models.dto.pet;

import lombok.*;

import java.time.LocalDate;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class PetResponseDto {
    private Long id;
    private String name;
    private LocalDate dateOfBirth;
    private Long breedId;
    private Long ownerId;
    private String image;
}
