package org.pim.cc2526.petpal_api.models.dto.pettopia.caretaker_visit;

import lombok.*;

import java.time.LocalDate;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class CaretakerVisitResponseDto {
    private Long id;
    private Long caretakerId;
    private String caretakerFullName;
    private String caretakerTitle;
    private Long petId;
    private String petName;
    private Long userId;
    private LocalDate startDate;
    private LocalDate endDate;
    private String status;
}
