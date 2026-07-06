package org.pim.cc2526.petpal_api.utils.mappers;

import org.pim.cc2526.petpal_api.models.dto.petcare24.favorite_clinic.FavoriteClinicResponseDto;
import org.pim.cc2526.petpal_api.models.entities.FavoriteClinic;
import org.pim.cc2526.petpal_api.models.entities.VetClinic;
import org.springframework.stereotype.Component;

@Component
public class FavoriteClinicMapper {
    public FavoriteClinicResponseDto toResponse(FavoriteClinic f) {
        VetClinic c = f.getClinic();
        return FavoriteClinicResponseDto.builder()
                .id(f.getId())
                .clinicId(c != null ? c.getId() : null)
                .clinicName(c != null ? c.getClinicName() : null)
                .city(c != null ? c.getCity() : null)
                .build();
    }
}
