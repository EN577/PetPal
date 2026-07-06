package org.pim.cc2526.petpal_api.services.petpalpedia;

import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.exceptions.NotFoundException;
import org.pim.cc2526.petpal_api.models.dto.article.ArticleRequestDto;
import org.pim.cc2526.petpal_api.models.dto.article.ArticleResponseDto;
import org.pim.cc2526.petpal_api.models.dto.article.ArticleSummaryResponseDto;
import org.pim.cc2526.petpal_api.models.entities.AnimalType;
import org.pim.cc2526.petpal_api.models.entities.Article;
import org.pim.cc2526.petpal_api.models.repositories.AnimalTypeRepository;
import org.pim.cc2526.petpal_api.models.repositories.ArticleRepository;
import org.pim.cc2526.petpal_api.utils.mappers.ArticleMapper;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.stereotype.Service;

import java.time.Instant;

@Service
@RequiredArgsConstructor
public class ArticleService {

    private final ArticleRepository articleRepository;
    private final AnimalTypeRepository animalTypeRepository;
    private final ArticleMapper articleMapper;

    public Slice<ArticleSummaryResponseDto> getArticles(Long animalTypeId, String keyword, Pageable pageable) {
        return articleRepository.findAllWithFilters(animalTypeId, keyword, pageable).map(articleMapper::toSummaryDto);
    }

    public ArticleResponseDto getArticleById(Long id) {
        return articleMapper.toDto(findOrThrow(id));
    }

    public ArticleResponseDto createArticle(ArticleRequestDto dto) {
        Article article = new Article();
        updateEntityFromDto(dto, article);

        return articleMapper.toDto(articleRepository.save(article));
    }

    public ArticleResponseDto updateArticle(Long id, ArticleRequestDto dto) {
        Article article = findOrThrow(id);
        updateEntityFromDto(dto, article);

        return articleMapper.toDto(articleRepository.save(article));
    }

    public void deleteArticle(Long id) {
        articleRepository.delete(findOrThrow(id));
    }






    private Article findOrThrow(Long id) {
        return articleRepository.findById(id).orElseThrow(() -> new NotFoundException("Article not found"));
    }

    public void updateEntityFromDto(ArticleRequestDto dto, Article article) {
        article.setTitle(dto.getTitle());
        article.setSubtitle(dto.getSubtitle());
        article.setContent(dto.getContent());
        article.setCoverImage(dto.getCoverImage());

        Long animalTypeId = dto.getAnimalTypeId();

        if (animalTypeId != null) {
            AnimalType animalType = animalTypeRepository.findById(animalTypeId)
                    .orElseThrow(() -> new NotFoundException("Animal type not found"));
            article.setAnimalType(animalType);
        } else  {
            article.setAnimalType(null);
        }

        article.setCreatedAt(Instant.now());
    }
}
