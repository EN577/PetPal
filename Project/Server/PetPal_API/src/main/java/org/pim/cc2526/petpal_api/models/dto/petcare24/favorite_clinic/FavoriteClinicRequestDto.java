package org.pim.cc2526.petpal_api.models.dto.petcare24.favorite_clinic;

import jakarta.validation.constraints.NotNull;
import lombok.Getter;

@Getter
public class FavoriteClinicRequestDto {
    @NotNull Long clinicId;
}
