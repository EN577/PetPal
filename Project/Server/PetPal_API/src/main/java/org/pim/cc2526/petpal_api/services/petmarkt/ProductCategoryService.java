package org.pim.cc2526.petpal_api.services.petmarkt;

import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.exceptions.NotFoundException;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.product_category.ProductCategoryResponseDto;
import org.pim.cc2526.petpal_api.models.entities.ProductCategory;
import org.pim.cc2526.petpal_api.models.repositories.ProductCategoryRepository;
import org.pim.cc2526.petpal_api.utils.mappers.ProductCategoryMapper;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class ProductCategoryService {
    private final ProductCategoryRepository categoryRepo;
    private final ProductCategoryMapper mapper;

    public Slice<ProductCategoryResponseDto> list(Pageable pageable) {
        return categoryRepo.findAllBy(pageable).map(mapper::toResponse);
    }

    public ProductCategoryResponseDto getById(Long id) {
        return mapper.toResponse(findOrThrow(id));
    }

    private ProductCategory findOrThrow(Long id) {
        return categoryRepo.findById(id)
                .orElseThrow(() -> new NotFoundException(
                        "Category not found: " + id));
    }
}
