package org.pim.cc2526.petpal_api.models.dto.pet;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Past;
import jakarta.validation.constraints.Size;
import lombok.*;

import java.time.LocalDate;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class PetRequestDto {
    @NotBlank(message = "Pet name is required")
    @Size(max = 100, message = "Name must not exceed 100 characters")
    private String name;

    private Long breedId;

    @Past(message = "Date of birth must be in the past")
    private LocalDate dateOfBirth;

    private String image;
}
