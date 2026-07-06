package org.pim.cc2526.petpal_api.models.dto.petcare24.favorite_clinic;

import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class FavoriteClinicResponseDto {
    Long id;
    Long clinicId;
    String clinicName;
    String city;
    String coverImage;
}
