package org.pim.cc2526.petpal_api.models.dto.petcare24.vet_clinic;

import lombok.*;

import java.math.BigDecimal;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class VetClinicResponseDto {
    Long id;
    String clinicName;
    String address;
    String city;
    String phoneNumber;
    String email;
    BigDecimal latitude;
    BigDecimal longitude;
    String coverImage;
}
