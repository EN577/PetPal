package org.pim.cc2526.petpal_api.utils.mappers;

import org.pim.cc2526.petpal_api.models.dto.petmarkt.product_category.ProductCategoryResponseDto;
import org.pim.cc2526.petpal_api.models.entities.ProductCategory;
import org.springframework.stereotype.Component;

@Component
public class ProductCategoryMapper {

    public ProductCategoryResponseDto toResponse(ProductCategory c) {
        return ProductCategoryResponseDto.builder()
                .id(c.getId())
                .name(c.getName())
                .build();
    }
}