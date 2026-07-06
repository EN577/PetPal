package org.pim.cc2526.petpal_api.utils.mappers;

import org.pim.cc2526.petpal_api.models.dto.article.ArticleRequestDto;
import org.pim.cc2526.petpal_api.models.dto.article.ArticleResponseDto;
import org.pim.cc2526.petpal_api.models.dto.article.ArticleSummaryResponseDto;
import org.pim.cc2526.petpal_api.models.dto.pet.PetRequestDto;
import org.pim.cc2526.petpal_api.models.dto.pet.PetResponseDto;
import org.pim.cc2526.petpal_api.models.entities.AnimalType;
import org.pim.cc2526.petpal_api.models.entities.Article;
import org.pim.cc2526.petpal_api.models.entities.Pet;
import org.springframework.stereotype.Component;

@Component
public class ArticleMapper {
    public ArticleSummaryResponseDto toSummaryDto(Article article) {
        Long animalTypeId;

        if (article.getAnimalType() != null) {
            animalTypeId = article.getAnimalType().getId();
        }
        else {
            animalTypeId = null;
        }

        return ArticleSummaryResponseDto.builder()
                .id(article.getId())
                .title(article.getTitle())
                .subtitle(article.getSubtitle())
                .coverImage(article.getCoverImage())
                .createdAt(article.getCreatedAt())
                .animalTypeId(animalTypeId)
                .build();
    }

    public ArticleResponseDto toDto(Article article) {
        Long animalTypeId;

        if (article.getAnimalType() != null) {
            animalTypeId = article.getAnimalType().getId();
        }
        else {
            animalTypeId = null;
        }

        return ArticleResponseDto.builder()
                .id(article.getId())
                .title(article.getTitle())
                .subtitle(article.getSubtitle())
                .content(article.getContent())
                .coverImage(article.getCoverImage())
                .createdAt(article.getCreatedAt())
                .animalTypeId(animalTypeId)
                .build();
    }
}
