package org.pim.cc2526.petpal_api.models.repositories;

import org.pim.cc2526.petpal_api.models.entities.WishlistItem;
import org.springframework.data.repository.CrudRepository;

import java.util.List;
import java.util.Optional;

public interface WishlistItemRepository extends CrudRepository<WishlistItem, Long> {
    List<WishlistItem> findAllByWishlistId(Long wishlistId);
    boolean existsByWishlistIdAndProductId(Long wishlistId, Long productId);
    Optional<WishlistItem> findByIdAndWishlistId(Long id, Long wishlistId);
}