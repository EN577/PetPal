package org.pim.cc2526.petpal_api.services.petmarkt;

import org.junit.jupiter.api.Test;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.review.ReviewRequestDto;
import org.pim.cc2526.petpal_api.models.entities.Review;
import org.pim.cc2526.petpal_api.models.repositories.OrderRepository;
import org.pim.cc2526.petpal_api.models.repositories.ProductRepository;
import org.pim.cc2526.petpal_api.models.repositories.ReviewRepository;
import org.pim.cc2526.petpal_api.models.repositories.UserRepository;
import org.pim.cc2526.petpal_api.utils.mappers.ReviewMapper;
import org.springframework.security.access.AccessDeniedException;

import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class ReviewServiceTest {

    private final ReviewRepository reviewRepository = mock(ReviewRepository.class);
    private final OrderRepository orderRepository = mock(OrderRepository.class);
    private final ProductRepository productRepository = mock(ProductRepository.class);
    private final UserRepository userRepository = mock(UserRepository.class);
    private final ReviewService service = new ReviewService(
            reviewRepository,
            orderRepository,
            productRepository,
            userRepository,
            mock(ReviewMapper.class)
    );

    @Test
    void shouldRejectReview_whenProductWasNotPurchasedInDeliveredOrder() {
        ReviewRequestDto request = ReviewRequestDto.builder()
                .productId(20L)
                .reviewTitle("Good product")
                .reviewText("Works well")
                .rating(5)
                .build();
        when(orderRepository.hasUserPurchasedProduct(1L, 20L)).thenReturn(false);

        assertThatThrownBy(() -> service.create(1L, request))
                .isInstanceOf(AccessDeniedException.class)
                .hasMessage("You can only review products from a completed order");

        verify(orderRepository).hasUserPurchasedProduct(1L, 20L);
        verify(reviewRepository, never()).hasUserReviewedProduct(1L, 20L);
        verify(productRepository, never()).findById(20L);
        verify(userRepository, never()).findById(1L);
        verify(reviewRepository, never()).save(any(Review.class));
    }
}
