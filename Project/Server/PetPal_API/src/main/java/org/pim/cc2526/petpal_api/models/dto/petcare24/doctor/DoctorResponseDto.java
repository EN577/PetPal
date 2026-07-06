package org.pim.cc2526.petpal_api.models.dto.petcare24.doctor;

import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class DoctorResponseDto {
    Long id;
    String firstName;
    String lastName;
    Long clinicId;
}
