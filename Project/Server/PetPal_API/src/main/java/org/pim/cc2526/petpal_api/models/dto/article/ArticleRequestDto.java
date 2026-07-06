package org.pim.cc2526.petpal_api.models.dto.article;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Getter;

@Getter
public class ArticleRequestDto {
    @NotBlank(message = "Title is required")
    @Size(max = 255)
    private String title;

    @Size(max = 500)
    private String subtitle;

    @NotBlank(message = "Content is required")
    private String content;

    @Size(max = 1000)
    private String coverImage;

    private Long animalTypeId;
}
