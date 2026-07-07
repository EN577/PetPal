package org.pim.cc2526.petpal_api.services.petmarkt;

import org.junit.jupiter.api.Test;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.cart_item.CartItemRequestDto;
import org.pim.cc2526.petpal_api.models.entities.Cart;
import org.pim.cc2526.petpal_api.models.entities.CartItem;
import org.pim.cc2526.petpal_api.models.entities.Product;
import org.pim.cc2526.petpal_api.models.repositories.CartItemRepository;
import org.pim.cc2526.petpal_api.models.repositories.CartRepository;
import org.pim.cc2526.petpal_api.models.repositories.ProductRepository;
import org.pim.cc2526.petpal_api.models.repositories.UserRepository;
import org.pim.cc2526.petpal_api.utils.mappers.CartMapper;

import java.util.List;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.argThat;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class CartServiceTest {

    private final CartRepository cartRepo = mock(CartRepository.class);
    private final CartItemRepository cartItemRepo = mock(CartItemRepository.class);
    private final ProductRepository productRepo = mock(ProductRepository.class);
    private final CartService service = new CartService(
            cartRepo,
            cartItemRepo,
            productRepo,
            mock(CartMapper.class),
            mock(UserRepository.class)
    );

    @Test
    void addNewProductSucceeds_whenRequestedQuantityIsWithinStock() {
        Cart cart = cart();
        Product product = productWithStock(5);
        when(cartRepo.findByUserId(1L)).thenReturn(Optional.of(cart));
        when(productRepo.findById(20L)).thenReturn(Optional.of(product));
        when(cartItemRepo.findByCartIdAndProductId(10L, 20L)).thenReturn(Optional.empty());
        when(cartItemRepo.findAllByCartId(10L)).thenReturn(List.of());

        service.addItem(1L, requestQuantity(4));

        verify(cartItemRepo).save(argThat(item ->
                item.getCart() == cart
                        && item.getProduct() == product
                        && item.getQuantity() == 4));
    }

    @Test
    void addNewProductFails_whenRequestedQuantityExceedsStock() {
        Cart cart = cart();
        Product product = productWithStock(5);
        when(cartRepo.findByUserId(1L)).thenReturn(Optional.of(cart));
        when(productRepo.findById(20L)).thenReturn(Optional.of(product));

        assertThatThrownBy(() -> service.addItem(1L, requestQuantity(6)))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("Insufficient stock");

        verify(cartItemRepo, never()).save(any(CartItem.class));
    }

    @Test
    void addSameProductAgainSucceeds_whenTotalQuantityIsWithinStock() {
        Cart cart = cart();
        Product product = productWithStock(5);
        CartItem existing = new CartItem();
        existing.setQuantity(3);
        when(cartRepo.findByUserId(1L)).thenReturn(Optional.of(cart));
        when(productRepo.findById(20L)).thenReturn(Optional.of(product));
        when(cartItemRepo.findByCartIdAndProductId(10L, 20L)).thenReturn(Optional.of(existing));
        when(cartItemRepo.findAllByCartId(10L)).thenReturn(List.of(existing));

        service.addItem(1L, requestQuantity(2));

        assertThat(existing.getQuantity()).isEqualTo(5);
        verify(cartItemRepo).save(existing);
    }

    @Test
    void addSameProductAgainFails_whenTotalQuantityExceedsStock() {
        Cart cart = cart();
        Product product = productWithStock(5);
        CartItem existing = new CartItem();
        existing.setQuantity(3);
        when(cartRepo.findByUserId(1L)).thenReturn(Optional.of(cart));
        when(productRepo.findById(20L)).thenReturn(Optional.of(product));
        when(cartItemRepo.findByCartIdAndProductId(10L, 20L)).thenReturn(Optional.of(existing));

        assertThatThrownBy(() -> service.addItem(1L, requestQuantity(3)))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("Insufficient stock");

        assertThat(existing.getQuantity()).isEqualTo(3);
        verify(cartItemRepo, never()).save(existing);
    }

    private static Cart cart() {
        Cart cart = new Cart();
        cart.setId(10L);
        return cart;
    }

    private static Product productWithStock(int stock) {
        Product product = new Product();
        product.setId(20L);
        product.setStock(stock);
        return product;
    }

    private static CartItemRequestDto requestQuantity(int quantity) {
        return CartItemRequestDto.builder()
                .productId(20L)
                .quantity(quantity)
                .build();
    }
}
