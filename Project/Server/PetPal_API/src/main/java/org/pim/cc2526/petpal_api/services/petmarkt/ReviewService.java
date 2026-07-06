package org.pim.cc2526.petpal_api.services.petmarkt;

import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.exceptions.AlreadyExistsException;
import org.pim.cc2526.petpal_api.exceptions.NotFoundException;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.review.ReviewRequestDto;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.review.ReviewResponseDto;
import org.pim.cc2526.petpal_api.models.entities.Product;
import org.pim.cc2526.petpal_api.models.entities.Review;
import org.pim.cc2526.petpal_api.models.entities.User;
import org.pim.cc2526.petpal_api.models.repositories.OrderRepository;
import org.pim.cc2526.petpal_api.models.repositories.ProductRepository;
import org.pim.cc2526.petpal_api.models.repositories.ReviewRepository;
import org.pim.cc2526.petpal_api.models.repositories.UserRepository;
import org.pim.cc2526.petpal_api.utils.mappers.ReviewMapper;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Slice;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;

import java.time.Instant;

@Service
@RequiredArgsConstructor
public class ReviewService {

    private final ReviewRepository reviewRepo;
    private final OrderRepository orderRepo;
    private final ProductRepository productRepo;
    private  final UserRepository userRepo;
    private final ReviewMapper mapper;

    //region USER

    public Slice<ReviewResponseDto> getForProduct(Long productId, Pageable pageable) {
        return reviewRepo.findAllByIdProductId(productId, pageable).map(mapper::toResponse);
    }

    public ReviewResponseDto create(Long userId, ReviewRequestDto req) {
        if (!orderRepo.hasUserPurchasedProduct(userId, req.getProductId()))
            throw new AccessDeniedException(
                    "You can only review products from a completed order");

        if (reviewRepo.hasUserReviewedProduct(userId, req.getProductId()))
            throw new AlreadyExistsException("You have already reviewed this product");

        Product product = productRepo.findById(req.getProductId())
                .orElseThrow(() -> new NotFoundException(
                        "Product not found: " + req.getProductId()));

        Review review = new Review();
        review.setReviewTitle(req.getReviewTitle());
        review.setReviewText(req.getReviewText());
        review.setRating(req.getRating());
        review.setCreatedAt(Instant.now());
        review.setUser(userRepo.findById(userId).orElseThrow(() -> new NotFoundException("User not found")));
        review.setIdProduct(product);

        return mapper.toResponse(reviewRepo.save(review));
    }

    //endregion

    //region ADMIN

    public void adminDelete(Long reviewId) {
        if (!reviewRepo.existsById(reviewId))
            throw new NotFoundException("Review not found: " + reviewId);
        reviewRepo.deleteById(reviewId);
    }

    //endregion
}
