package org.pim.cc2526.petpal_api.models.dto.petmarkt.payment_info;

import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class PaymentMethodResponseDto {
    Long id;
    String type;
    String details;
}
