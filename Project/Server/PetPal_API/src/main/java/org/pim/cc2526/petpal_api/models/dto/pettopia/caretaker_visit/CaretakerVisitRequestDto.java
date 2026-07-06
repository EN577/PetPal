package org.pim.cc2526.petpal_api.models.dto.pettopia.caretaker_visit;

import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.time.LocalDate;

@Getter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class CaretakerVisitRequestDto {
    @NotNull
    private Long caretakerId;
    @NotNull
    private Long petId;
    @NotNull
    private LocalDate startDate;
    @NotNull
    private LocalDate endDate;
}
