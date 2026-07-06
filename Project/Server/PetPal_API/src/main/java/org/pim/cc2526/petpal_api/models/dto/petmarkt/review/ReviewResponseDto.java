package org.pim.cc2526.petpal_api.models.dto.petmarkt.review;

import lombok.*;

import java.time.Instant;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ReviewResponseDto {
    private Long id;
    private String reviewTitle;
    private String reviewText;
    private Integer rating;
    private Instant createdAt;
    private Long userId;
    private String userFullName;
}