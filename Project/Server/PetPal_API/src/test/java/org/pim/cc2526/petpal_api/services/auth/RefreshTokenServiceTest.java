package org.pim.cc2526.petpal_api.services.auth;

import org.junit.jupiter.api.Test;
import org.pim.cc2526.petpal_api.models.repositories.RefreshTokenRepository;
import org.springframework.security.authentication.BadCredentialsException;

import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

class RefreshTokenServiceTest {

    private final RefreshTokenRepository refreshTokenRepository = mock(RefreshTokenRepository.class);
    private final RefreshTokenService service = new RefreshTokenService(refreshTokenRepository);

    @Test
    void missingRefreshTokenIsAnAuthenticationFailure() {
        when(refreshTokenRepository.findByToken("missing-token")).thenReturn(Optional.empty());

        assertThatThrownBy(() -> service.verifyRefreshToken("missing-token"))
                .isInstanceOf(BadCredentialsException.class)
                .hasMessage("Invalid refresh token");
    }
}
