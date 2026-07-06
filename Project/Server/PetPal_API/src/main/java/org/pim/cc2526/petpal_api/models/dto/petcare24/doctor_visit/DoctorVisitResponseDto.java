package org.pim.cc2526.petpal_api.models.dto.petcare24.doctor_visit;

import lombok.*;

import java.time.Instant;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class DoctorVisitResponseDto {
    Long id;
    Long doctorId;
    String doctorFullName;
    Long clinicId;
    String clinicName;
    Long petId;
    String petName;
    Long userId;
    Instant visitDatetime;
    String status;
    String observation;
    String petCoverImage;
}
