package org.pim.cc2526.petpal_api.utils.mappers;

import org.pim.cc2526.petpal_api.models.dto.petcare24.doctor_visit.DoctorVisitResponseDto;
import org.pim.cc2526.petpal_api.models.entities.*;
import org.springframework.stereotype.Component;

@Component
public class DoctorVisitMapper {
    public DoctorVisitResponseDto toResponse(DoctorVisit v) {
        Doctor doc = v.getDoctor();
        Pet pet = v.getPet();
        User user = v.getUser();
        VetClinic clinic = doc != null ? doc.getClinic() : null;

        return DoctorVisitResponseDto.builder()
                .id(v.getId())
                .doctorId(doc != null ? doc.getId() : null)
                .doctorFullName(doc != null ? doc.getFirstName() + " " + doc.getLastName() : null)
                .clinicId(clinic != null ? clinic.getId() : null)
                .clinicName(clinic != null ? clinic.getClinicName() : null)
                .petId(pet != null ? pet.getId() : null)
                .petName(pet != null ? pet.getName() : null)
                .userId(user != null ? user.getId() : null)
                .visitDatetime(v.getVisitDatetime())
                .status(v.getStatus())
                .observation(v.getObservation())
                .status(v.getStatus())
                .petCoverImage(pet != null ? pet.getImage() : "")
                .build();
    }
}
