package org.pim.cc2526.petpal_api.models.dto.petcare24.doctor_visit;

import jakarta.validation.constraints.NotNull;
import lombok.Getter;

import java.time.Instant;

@Getter
public class DoctorVisitRequestDto {
    @NotNull Long doctorId;
    @NotNull Long petId;
    @NotNull Instant visitDateTime;
    @NotNull String observation;
}
