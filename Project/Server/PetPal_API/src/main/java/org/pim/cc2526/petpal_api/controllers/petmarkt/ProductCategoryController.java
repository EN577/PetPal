package org.pim.cc2526.petpal_api.controllers.petmarkt;

import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.product_category.ProductCategoryResponseDto;
import org.pim.cc2526.petpal_api.services.petmarkt.ProductCategoryService;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/product-categories")
@RequiredArgsConstructor
public class ProductCategoryController {
    private final ProductCategoryService categoryService;

    @GetMapping
    public ResponseEntity<Slice<ProductCategoryResponseDto>> list(
            @PageableDefault(size = 50) Pageable pageable
    ) {
        return ResponseEntity.ok(categoryService.list(pageable));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ProductCategoryResponseDto> getById(@PathVariable Long id) {
        return ResponseEntity.ok(categoryService.getById(id));
    }
}
