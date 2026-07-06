package org.pim.cc2526.petpal_api.utils.mappers;

import org.pim.cc2526.petpal_api.models.dto.petmarkt.review.ReviewResponseDto;
import org.pim.cc2526.petpal_api.models.entities.Review;
import org.pim.cc2526.petpal_api.models.entities.User;
import org.springframework.stereotype.Component;

@Component
public class ReviewMapper {

    public ReviewResponseDto toResponse(Review r) {
        User user = r.getUser();
        return ReviewResponseDto.builder()
                .id(r.getId())
                .reviewTitle(r.getReviewTitle())
                .reviewText(r.getReviewText())
                .rating(r.getRating())
                .createdAt(r.getCreatedAt())
                .userId(user     != null ? user.getId() : null)
                .userFullName(user != null
                        ? user.getFirstName() + " " + user.getLastName() : null)
                .build();
    }
}