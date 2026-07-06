package org.pim.cc2526.petpal_api.controllers.auth;

import org.junit.jupiter.api.Test;
import org.pim.cc2526.petpal_api.models.dto.auth.AuthResponse;
import org.pim.cc2526.petpal_api.models.dto.auth.RefreshTokenRequest;
import org.pim.cc2526.petpal_api.services.auth.AuthService;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class AuthControllerTest {

    @Test
    void refreshUsesJsonBodyToken() {
        AuthService authService = mock(AuthService.class);
        AuthController controller = new AuthController(authService);
        AuthResponse expected = new AuthResponse("access-token", "refresh-token", true);
        when(authService.refreshToken("refresh-token")).thenReturn(expected);

        var response = controller.refresh(new RefreshTokenRequest("refresh-token"));

        assertThat(response.getBody()).isSameAs(expected);
        verify(authService).refreshToken("refresh-token");
    }
}
