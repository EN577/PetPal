package org.pim.cc2526.petpal_api.models.dto.petmarkt.product;

import lombok.*;

import java.math.BigDecimal;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ProductResponseDto {
    private Long id;
    private String productName;
    private String description;
    private BigDecimal unitPrice;
    private Integer stock;
    private Long categoryId;
    private String categoryName;
    private Double averageRating;
    private Long reviewCount;
    private String image;
}