package org.pim.cc2526.petpal_api.services.auth;

import org.junit.jupiter.api.Test;
import org.pim.cc2526.petpal_api.models.entities.RefreshToken;
import org.pim.cc2526.petpal_api.models.entities.User;
import org.pim.cc2526.petpal_api.models.repositories.RefreshTokenRepository;
import org.pim.cc2526.petpal_api.models.repositories.RoleRepository;
import org.pim.cc2526.petpal_api.models.repositories.UserRepository;
import org.pim.cc2526.petpal_api.security.JwtUtil;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.crypto.password.PasswordEncoder;

import java.time.Instant;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class AuthServiceTest {

    private final AuthenticationManager authenticationManager = mock(AuthenticationManager.class);
    private final JwtUtil jwtUtil = mock(JwtUtil.class);
    private final UserRepository userRepository = mock(UserRepository.class);
    private final RefreshTokenService refreshTokenService = mock(RefreshTokenService.class);
    private final RoleRepository roleRepository = mock(RoleRepository.class);
    private final PasswordEncoder passwordEncoder = mock(PasswordEncoder.class);
    private final RefreshTokenRepository refreshTokenRepository = mock(RefreshTokenRepository.class);
    private final AuthService service = new AuthService(
            authenticationManager,
            jwtUtil,
            userRepository,
            refreshTokenService,
            roleRepository,
            passwordEncoder,
            refreshTokenRepository
    );

    @Test
    void refreshTokenUsesTokenOwnerToIssueNewAccessToken() {
        User user = new User();
        user.setEmail("jane.doe@petpal.com");
        RefreshToken storedToken = RefreshToken.builder()
                .token("refresh-token")
                .expiryDate(Instant.now().plusSeconds(60))
                .user(user)
                .build();

        when(refreshTokenService.verifyRefreshToken("refresh-token")).thenReturn(storedToken);
        when(jwtUtil.generateToken("jane.doe@petpal.com")).thenReturn("access-token");

        var response = service.refreshToken("refresh-token");

        assertThat(response.token()).isEqualTo("access-token");
        assertThat(response.refreshToken()).isEqualTo("refresh-token");
        assertThat(response.tokenUpdated()).isTrue();
        verify(refreshTokenService).verifyRefreshToken("refresh-token");
    }
}
