package org.pim.cc2526.petpal_api.models.dto.petmarkt.order;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.payment_info.PaymentInfoDto;

@Getter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class OrderRequestDto {
    @NotBlank
    private String address;

    @NotBlank
    private String country;

    @NotBlank
    private String postalCode;

    private Long paymentMethodId;

    @Valid
    private PaymentInfoDto paymentInfo;
}