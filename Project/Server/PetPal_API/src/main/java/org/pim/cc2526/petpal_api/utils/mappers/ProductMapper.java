package org.pim.cc2526.petpal_api.utils.mappers;

import org.pim.cc2526.petpal_api.models.dto.petmarkt.product.ProductResponseDto;
import org.pim.cc2526.petpal_api.models.entities.Product;
import org.springframework.stereotype.Component;

@Component
public class ProductMapper {

    public ProductResponseDto toResponse(Product p, Double avgRating, Long reviewCount) {
        return ProductResponseDto.builder()
                .id(p.getId())
                .productName(p.getProductName())
                .description(p.getDescription())
                .unitPrice(p.getUnitPrice())
                .stock(p.getStock())
                .categoryId(p.getCategory() != null ? p.getCategory().getId() : null)
                .categoryName(p.getCategory() != null ? p.getCategory().getName() : null)
                .averageRating(avgRating)
                .reviewCount(reviewCount)
                .image(p.getImage())
                .build();
    }
}