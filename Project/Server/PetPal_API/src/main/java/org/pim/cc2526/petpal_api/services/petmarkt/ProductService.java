package org.pim.cc2526.petpal_api.services.petmarkt;

import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.exceptions.NotFoundException;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.product.ProductRequestDto;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.product.ProductResponseDto;
import org.pim.cc2526.petpal_api.models.entities.Product;
import org.pim.cc2526.petpal_api.models.entities.ProductCategory;
import org.pim.cc2526.petpal_api.models.repositories.ProductCategoryRepository;
import org.pim.cc2526.petpal_api.models.repositories.ProductRepository;
import org.pim.cc2526.petpal_api.utils.mappers.ProductMapper;
import org.pim.cc2526.petpal_api.utils.projections.RatingStats;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class ProductService {

    private final ProductRepository productRepo;
    private final ProductCategoryRepository categoryRepo;
    private final ProductMapper mapper;

    //region USER

    public Slice<ProductResponseDto> search(String keyword, Long categoryId, Pageable pageable) {
        Slice<Object[]> results = productRepo.searchProducts(keyword, categoryId, pageable);
        return results.map(row -> {
            Product p = (Product) row[0];
            Double avgRating = ((Number) row[1]).doubleValue();
            Long reviewCount = ((Number) row[2]).longValue();
            return mapper.toResponse(p, avgRating, reviewCount);
        });
    }

    public ProductResponseDto getById(Long id) {
        Product product = findOrThrow(id);
        RatingStats stats = productRepo.getRatingStats(id);
        return mapper.toResponse(product, stats.getAvgRating(), stats.getReviewCount());
    }

    //endregion

    //region ADMIN

    public ProductResponseDto create(ProductRequestDto req) {
        ProductCategory category = categoryRepo.findById(req.getCategoryId())
                .orElseThrow(() -> new NotFoundException(
                        "Category not found: " + req.getCategoryId()));

        Product product = new Product();
        product.setProductName(req.getProductName());
        product.setDescription(req.getDescription());
        product.setUnitPrice(req.getUnitPrice());
        product.setStock(req.getStock());
        product.setCategory(category);
        product.setImage(req.getImage());

        return mapper.toResponse(productRepo.save(product), 0.0, 0L);
    }

    public ProductResponseDto update(Long id, ProductRequestDto req) {
        Product product = findOrThrow(id);

        ProductCategory category = categoryRepo.findById(req.getCategoryId())
                .orElseThrow(() -> new NotFoundException(
                        "Category not found: " + req.getCategoryId()));

        product.setProductName(req.getProductName());
        product.setDescription(req.getDescription());
        product.setUnitPrice(req.getUnitPrice());
        product.setStock(req.getStock());
        product.setCategory(category);
        product.setImage(req.getImage());

        RatingStats stats = productRepo.getRatingStats(id);
        return mapper.toResponse(productRepo.save(product),
                stats.getAvgRating(), stats.getReviewCount());
    }

    public void delete(Long id) {
        if (!productRepo.existsById(id))
            throw new NotFoundException("Product not found: " + id);
        productRepo.deleteById(id);
    }

    //endregion

    private Product findOrThrow(Long id) {
        return productRepo.findById(id)
                .orElseThrow(() -> new NotFoundException("Product not found: " + id));
    }
}