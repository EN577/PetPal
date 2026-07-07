package org.pim.cc2526.petpal_api.controllers.auth;

import org.junit.jupiter.api.Test;
import org.pim.cc2526.petpal_api.models.dto.auth.AuthResponse;
import org.pim.cc2526.petpal_api.models.dto.auth.RefreshTokenRequest;
import org.pim.cc2526.petpal_api.services.auth.AuthService;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.never;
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

        var response = controller.refresh(new RefreshTokenRequest("refresh-token"), null);

        assertThat(response.getBody()).isSameAs(expected);
        verify(authService).refreshToken("refresh-token");
    }

    @Test
    void refreshKeepsLegacyQueryParameterSupport() {
        AuthService authService = mock(AuthService.class);
        AuthController controller = new AuthController(authService);
        AuthResponse expected = new AuthResponse("access-token", "legacy-refresh-token", true);
        when(authService.refreshToken("legacy-refresh-token")).thenReturn(expected);

        var response = controller.refresh(null, "legacy-refresh-token");

        assertThat(response.getBody()).isSameAs(expected);
        verify(authService).refreshToken("legacy-refresh-token");
    }

    @Test
    void refreshPrefersJsonBodyOverQueryParameter() {
        AuthService authService = mock(AuthService.class);
        AuthController controller = new AuthController(authService);
        AuthResponse expected = new AuthResponse("access-token", "body-token", true);
        when(authService.refreshToken("body-token")).thenReturn(expected);

        var response = controller.refresh(new RefreshTokenRequest("body-token"), "query-token");

        assertThat(response.getBody()).isSameAs(expected);
        verify(authService).refreshToken("body-token");
        verify(authService, never()).refreshToken("query-token");
    }

    @Test
    void refreshRejectsMissingToken() {
        AuthService authService = mock(AuthService.class);
        AuthController controller = new AuthController(authService);

        assertThatThrownBy(() -> controller.refresh(null, null))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessage("Refresh token is required");

        verify(authService, never()).refreshToken(null);
    }
}
