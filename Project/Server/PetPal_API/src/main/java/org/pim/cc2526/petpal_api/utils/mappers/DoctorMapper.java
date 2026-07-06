package org.pim.cc2526.petpal_api.utils.mappers;

import org.pim.cc2526.petpal_api.models.dto.petcare24.doctor.DoctorResponseDto;
import org.pim.cc2526.petpal_api.models.entities.Doctor;
import org.pim.cc2526.petpal_api.models.entities.VetClinic;
import org.springframework.stereotype.Component;

@Component
public class DoctorMapper {
    public DoctorResponseDto toResponse(Doctor d) {
        VetClinic clinic = d.getClinic();
        return DoctorResponseDto.builder()
                .id(d.getId())
                .firstName(d.getFirstName())
                .lastName(d.getLastName())
                .clinicId(clinic != null ? clinic.getId() : null)
                .build();
    }
}
