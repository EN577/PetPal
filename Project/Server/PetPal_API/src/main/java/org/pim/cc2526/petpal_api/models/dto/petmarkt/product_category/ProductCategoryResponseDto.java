package org.pim.cc2526.petpal_api.models.dto.petmarkt.product_category;

import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ProductCategoryResponseDto {
    private Long id;
    private String name;
}