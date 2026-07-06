package org.pim.cc2526.petpal_api.models.dto.petmarkt.payment_info;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Getter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class PaymentInfoDto {
    @NotBlank
    private String type;

    private String cardholderName;

    @Pattern(regexp = "\\d{16}", message = "Card number must be 16 digits")
    private String cardNumber;

    @Pattern(regexp = "(0[1-9]|1[0-2])/\\d{2}", message = "Expiry must be MM/YY")
    private String expiry;

    @Pattern(regexp = "\\d{3,4}", message = "CVV must be 3 or 4 digits")
    private String cvv;

    @Email
    private String paypalEmail;

    private Boolean saveMethod;
}