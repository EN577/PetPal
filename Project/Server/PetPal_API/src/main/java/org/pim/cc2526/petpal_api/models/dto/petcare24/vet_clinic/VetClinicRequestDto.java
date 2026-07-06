package org.pim.cc2526.petpal_api.models.dto.petcare24.vet_clinic;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

@Getter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class VetClinicRequestDto {

    @NotBlank
    private String clinicName;

    @NotBlank
    private String address;

    @NotBlank
    private String city;

    @NotBlank
    private String phoneNumber;

    @Email
    @NotBlank
    private String email;

    @DecimalMin(value = "-90.0")
    @DecimalMax(value = "90.0")
    private BigDecimal latitude;

    @DecimalMin(value = "-180.0")
    @DecimalMax(value = "180.0")
    private BigDecimal longitude;

    private String coverImage;
}