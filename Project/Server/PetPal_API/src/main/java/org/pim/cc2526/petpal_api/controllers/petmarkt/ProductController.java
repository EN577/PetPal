package org.pim.cc2526.petpal_api.controllers.petmarkt;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.product.ProductRequestDto;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.product.ProductResponseDto;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.review.ReviewRequestDto;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.review.ReviewResponseDto;
import org.pim.cc2526.petpal_api.security.CustomUserDetails;
import org.pim.cc2526.petpal_api.services.petmarkt.ProductService;
import org.pim.cc2526.petpal_api.services.petmarkt.ReviewService;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/products")
@RequiredArgsConstructor
public class ProductController {

    private final ProductService productService;
    private final ReviewService reviewService;

    //region USER ENDPOINTS

    @GetMapping
    public ResponseEntity<Slice<ProductResponseDto>> search(
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) Long categoryId,
            @PageableDefault(size = 20) Pageable pageable
    ) {
        return ResponseEntity.ok(productService.search(keyword, categoryId, pageable));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ProductResponseDto> getById(@PathVariable Long id) {
        return ResponseEntity.ok(productService.getById(id));
    }

    @GetMapping("/{id}/reviews")
    public ResponseEntity<Slice<ReviewResponseDto>> getReviews(
            @PathVariable Long id,
            @PageableDefault(size = 20) Pageable pageable
    ) {
        return ResponseEntity.ok(reviewService.getForProduct(id, pageable));
    }

    @PostMapping("/reviews")
    @PreAuthorize("hasRole('USER')")
    public ResponseEntity<ReviewResponseDto> createReview(
            @Valid @RequestBody ReviewRequestDto req,
            @AuthenticationPrincipal CustomUserDetails principal
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(reviewService.create(principal.getId(), req));
    }

    //endregion

    //region ADMIN ENDPOINTS

    @PostMapping
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ProductResponseDto> create(
            @Valid @RequestBody ProductRequestDto req
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(productService.create(req));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ProductResponseDto> update(
            @PathVariable Long id,
            @Valid @RequestBody ProductRequestDto req
    ) {
        return ResponseEntity.ok(productService.update(id, req));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        productService.delete(id);
        return ResponseEntity.noContent().build();
    }

    @DeleteMapping("/reviews/{reviewId}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Void> deleteReview(@PathVariable Long reviewId) {
        reviewService.adminDelete(reviewId);
        return ResponseEntity.noContent().build();
    }

    //endregion
}