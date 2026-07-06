package org.pim.cc2526.petpal_api.models.dto.article;

import lombok.*;

import java.time.Instant;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ArticleSummaryResponseDto {
    private Long id;
    private String title;
    private String subtitle;
    private String coverImage;
    private Instant createdAt;
    private Long animalTypeId;
}
