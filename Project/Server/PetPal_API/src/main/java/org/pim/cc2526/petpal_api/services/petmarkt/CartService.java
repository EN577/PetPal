package org.pim.cc2526.petpal_api.services.petmarkt;

import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.exceptions.NotFoundException;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.cart.CartResponseDto;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.cart_item.CartItemRequestDto;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.cart_item.CartItemUpdateDto;
import org.pim.cc2526.petpal_api.models.entities.Cart;
import org.pim.cc2526.petpal_api.models.entities.CartItem;
import org.pim.cc2526.petpal_api.models.entities.Product;
import org.pim.cc2526.petpal_api.models.repositories.CartItemRepository;
import org.pim.cc2526.petpal_api.models.repositories.CartRepository;
import org.pim.cc2526.petpal_api.models.repositories.ProductRepository;
import org.pim.cc2526.petpal_api.models.repositories.UserRepository;
import org.pim.cc2526.petpal_api.utils.mappers.CartMapper;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;

@Service
@RequiredArgsConstructor
@Transactional
public class CartService {

    private final CartRepository cartRepo;
    private final CartItemRepository cartItemRepo;
    private final ProductRepository productRepo;
    private final CartMapper mapper;
    private final UserRepository userRepository;

    public CartResponseDto getCart(Long userId) {
        Cart cart  = getOrCreateCart(userId);
        List<CartItem> items = cartItemRepo.findAllByCartId(cart.getId());
        return mapper.toResponse(cart, items);
    }

    public CartResponseDto addItem(Long userId, CartItemRequestDto req) {
        Cart    cart    = getOrCreateCart(userId);
        Product product = productRepo.findById(req.getProductId())
                .orElseThrow(() -> new NotFoundException(
                        "Product not found: " + req.getProductId()));

        if (product.getStock() < req.getQuantity())
            throw new IllegalArgumentException("Insufficient stock");

        Optional<CartItem> existing =
                cartItemRepo.findByCartIdAndProductId(cart.getId(), product.getId());

        if (existing.isPresent()) {
            CartItem item = existing.get();
            int newQuantity = item.getQuantity() + req.getQuantity();
            if (product.getStock() < newQuantity)
                throw new IllegalArgumentException("Insufficient stock");
            item.setQuantity(newQuantity);
            cartItemRepo.save(item);
        } else {
            CartItem item = new CartItem();
            item.setCart(cart);
            item.setProduct(product);
            item.setQuantity(req.getQuantity());
            cartItemRepo.save(item);
        }

        return mapper.toResponse(cart, cartItemRepo.findAllByCartId(cart.getId()));
    }

    public CartResponseDto updateItem(Long userId, Long itemId, CartItemUpdateDto req) {
        Cart     cart = getOrCreateCart(userId);
        CartItem item = cartItemRepo.findById(itemId)
                .orElseThrow(() -> new NotFoundException("Cart item not found: " + itemId));

        if (!item.getCart().getId().equals(cart.getId()))
            throw new AccessDeniedException("Item does not belong to your cart");

        if (item.getProduct().getStock() < req.getQuantity())
            throw new IllegalArgumentException("Insufficient stock");

        item.setQuantity(req.getQuantity());
        cartItemRepo.save(item);

        return mapper.toResponse(cart, cartItemRepo.findAllByCartId(cart.getId()));
    }

    public CartResponseDto removeItem(Long userId, Long itemId) {
        Cart     cart = getOrCreateCart(userId);
        CartItem item = cartItemRepo.findById(itemId)
                .orElseThrow(() -> new NotFoundException("Cart item not found: " + itemId));

        if (!item.getCart().getId().equals(cart.getId()))
            throw new AccessDeniedException("Item does not belong to your cart");

        cartItemRepo.delete(item);
        return mapper.toResponse(cart, cartItemRepo.findAllByCartId(cart.getId()));
    }

    public void clearCart(Long userId) {
        Cart cart = getOrCreateCart(userId);
        cartItemRepo.deleteAllByCartId(cart.getId());
    }

    private Cart getOrCreateCart(Long userId) {
        return cartRepo.findByUserId(userId).orElseGet(() -> {
            Cart cart = new Cart();
            cart.setUser(userRepository.findById(userId).orElseThrow(() -> new NotFoundException("User not found")));
            return cartRepo.save(cart);
        });
    }
}
