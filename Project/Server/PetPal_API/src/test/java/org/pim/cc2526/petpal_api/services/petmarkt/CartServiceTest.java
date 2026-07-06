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

import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThatThrownBy;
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
    void addItemChecksExistingQuantityAgainstStock() {
        Cart cart = new Cart();
        cart.setId(10L);
        Product product = new Product();
        product.setId(20L);
        product.setStock(5);
        CartItem existing = new CartItem();
        existing.setQuantity(3);

        when(cartRepo.findByUserId(1L)).thenReturn(Optional.of(cart));
        when(productRepo.findById(20L)).thenReturn(Optional.of(product));
        when(cartItemRepo.findByCartIdAndProductId(10L, 20L)).thenReturn(Optional.of(existing));

        CartItemRequestDto request = CartItemRequestDto.builder()
                .productId(20L)
                .quantity(3)
                .build();

        assertThatThrownBy(() -> service.addItem(1L, request))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("Insufficient stock");
        verify(cartItemRepo, never()).save(existing);
    }
}
