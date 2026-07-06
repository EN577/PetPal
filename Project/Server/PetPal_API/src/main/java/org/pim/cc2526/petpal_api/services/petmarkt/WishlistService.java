package org.pim.cc2526.petpal_api.services.petmarkt;

import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.exceptions.AlreadyExistsException;
import org.pim.cc2526.petpal_api.exceptions.NotFoundException;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.wishlist.WishlistResponseDto;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.wishlist_item.WishlistItemRequestDto;
import org.pim.cc2526.petpal_api.models.entities.Product;
import org.pim.cc2526.petpal_api.models.entities.Wishlist;
import org.pim.cc2526.petpal_api.models.entities.WishlistItem;
import org.pim.cc2526.petpal_api.models.repositories.ProductRepository;
import org.pim.cc2526.petpal_api.models.repositories.UserRepository;
import org.pim.cc2526.petpal_api.models.repositories.WishlistItemRepository;
import org.pim.cc2526.petpal_api.models.repositories.WishlistRepository;
import org.pim.cc2526.petpal_api.utils.mappers.WishlistMapper;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional
public class WishlistService {

    private final WishlistRepository wishlistRepo;
    private final WishlistItemRepository wishlistItemRepo;
    private final ProductRepository productRepo;
    private final WishlistMapper mapper;
    private final UserRepository userRepository;

    public WishlistResponseDto getWishlist(Long userId) {
        Wishlist wishlist = getOrCreateWishlist(userId);
        List<WishlistItem> items    = wishlistItemRepo.findAllByWishlistId(wishlist.getId());
        return mapper.toResponse(wishlist, items);
    }

    public WishlistResponseDto addItem(Long userId, WishlistItemRequestDto req) {
        Wishlist wishlist = getOrCreateWishlist(userId);
        Product product  = productRepo.findById(req.getProductId())
                .orElseThrow(() -> new NotFoundException(
                        "Product not found: " + req.getProductId()));

        if (wishlistItemRepo.existsByWishlistIdAndProductId(wishlist.getId(), product.getId()))
            throw new AlreadyExistsException("Product already in wishlist");

        WishlistItem item = new WishlistItem();
        item.setWishlist(wishlist);
        item.setProduct(product);
        wishlistItemRepo.save(item);

        return mapper.toResponse(wishlist, wishlistItemRepo.findAllByWishlistId(wishlist.getId()));
    }

    public WishlistResponseDto removeItem(Long userId, Long itemId) {
        Wishlist     wishlist = getOrCreateWishlist(userId);
        WishlistItem item     = wishlistItemRepo.findByIdAndWishlistId(itemId, wishlist.getId())
                .orElseThrow(() -> new NotFoundException(
                        "Wishlist item not found or not yours"));

        wishlistItemRepo.delete(item);
        return mapper.toResponse(wishlist, wishlistItemRepo.findAllByWishlistId(wishlist.getId()));
    }

    private Wishlist getOrCreateWishlist(Long userId) {
        return wishlistRepo.findByUserId(userId).orElseGet(() -> {
            Wishlist wishlist = new Wishlist();
            wishlist.setUser(userRepository.findById(userId).orElseThrow(() -> new NotFoundException("User not found")));
            return wishlistRepo.save(wishlist);
        });
    }
}