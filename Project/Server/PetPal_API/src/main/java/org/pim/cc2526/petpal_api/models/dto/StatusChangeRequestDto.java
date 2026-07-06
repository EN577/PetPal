package org.pim.cc2526.petpal_api.models.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Getter;

@Getter
public class StatusChangeRequestDto {
    @NotNull
    private String status;
}
