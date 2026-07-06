package org.pim.cc2526.petpal_api.models.repositories;

import org.pim.cc2526.petpal_api.models.entities.Wishlist;
import org.springframework.data.repository.CrudRepository;

import java.util.Optional;

public interface WishlistRepository extends CrudRepository<Wishlist, Long> {
    Optional<Wishlist> findByUserId(Long userId);
}