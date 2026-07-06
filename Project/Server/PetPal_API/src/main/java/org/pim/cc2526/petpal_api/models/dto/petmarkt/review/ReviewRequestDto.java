package org.pim.cc2526.petpal_api.models.dto.petmarkt.review;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Getter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ReviewRequestDto {
    @NotNull
    private Long productId;

    @NotBlank
    private String reviewTitle;

    @NotBlank
    private String reviewText;

    @NotNull
    @Min(1) @Max(5)
    private Integer rating;
}