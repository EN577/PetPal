package org.pim.cc2526.petpal_api.services.auth;

import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.exceptions.AlreadyExistsException;
import org.pim.cc2526.petpal_api.exceptions.NotFoundException;
import org.pim.cc2526.petpal_api.models.dto.auth.LoginRequest;
import org.pim.cc2526.petpal_api.models.dto.auth.AuthResponse;
import org.pim.cc2526.petpal_api.models.dto.auth.RegisterRequest;
import org.pim.cc2526.petpal_api.models.entities.RefreshToken;
import org.pim.cc2526.petpal_api.models.entities.Role;
import org.pim.cc2526.petpal_api.models.entities.User;
import org.pim.cc2526.petpal_api.models.repositories.RefreshTokenRepository;
import org.pim.cc2526.petpal_api.models.repositories.RoleRepository;
import org.pim.cc2526.petpal_api.models.repositories.UserRepository;
import org.pim.cc2526.petpal_api.security.JwtUtil;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Set;

@Service
@RequiredArgsConstructor
public class AuthService {

    private final AuthenticationManager authenticationManager;
    private final JwtUtil jwtUtil;
    private final UserRepository userRepository;
    private final RefreshTokenService refreshTokenService;
    private final RoleRepository roleRepository;
    private final PasswordEncoder passwordEncoder;
    private final RefreshTokenRepository refreshTokenRepository;

    @Transactional
    public AuthResponse login(LoginRequest loginRequest) {

        // Authenticate the user
        Authentication authentication = authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(
                        loginRequest.email(),
                        loginRequest.password()
                )
        );

        SecurityContextHolder.getContext().setAuthentication(authentication);

        User user = userRepository.findByEmail(loginRequest.email()).orElseThrow();

        // Generate JWT
        return new AuthResponse(
                jwtUtil.generateToken(authentication),
                refreshTokenService.createRefreshToken(user).getToken(),
                true
        );
    }

    @Transactional
    public AuthResponse register(RegisterRequest registerRequest) {
        if (userRepository.findByEmail(registerRequest.email()).isPresent()) {
            throw new AlreadyExistsException("Email already exists");
        }

        Role userRole = roleRepository.findByName("ROLE_USER")
                .orElseThrow();

        User user = new User();
        user.setEmail(registerRequest.email());
        user.setFirstName(registerRequest.firstName());
        user.setLastName(registerRequest.lastName());
        user.setPasswordHash(passwordEncoder.encode(registerRequest.password()));
        user.setRoles(Set.of(userRole));

        userRepository.save(user);

        // Authenticate the user
        Authentication authentication = authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(
                        registerRequest.email(),
                        registerRequest.password()
                )
        );

        SecurityContextHolder.getContext().setAuthentication(authentication);

        User dbUser = userRepository.findByEmail(registerRequest.email()).orElseThrow();

        String accessToken = jwtUtil.generateToken(authentication);
        String refreshToken = refreshTokenService.createRefreshToken(dbUser).getToken();

        return new AuthResponse(
                accessToken,
                refreshToken,
                true
        );
    }

    @Transactional
    public void logout(String refreshToken) {
        RefreshToken token = refreshTokenRepository.findByToken(refreshToken)
                .orElseThrow(() -> new NotFoundException("Refresh token not found"));

        refreshTokenRepository.delete(token);

        SecurityContextHolder.getContext().setAuthentication(null);
        SecurityContextHolder.clearContext();
    }

    @Transactional
    public AuthResponse refreshToken(String refreshToken) {
        RefreshToken token = refreshTokenService.verifyRefreshToken(refreshToken);

        User user = token.getUser();

        String accessToken = jwtUtil.generateToken(user.getEmail());

        return  new AuthResponse(
                accessToken,
                refreshToken,
                true
        );
    }

    @Transactional
    public void logoutAll(Authentication authentication) {
        refreshTokenRepository.deleteByUser(userRepository.findByEmail(authentication.getName())
                .orElseThrow(() -> new NotFoundException("User not found")));

        SecurityContextHolder.getContext().setAuthentication(null);
        SecurityContextHolder.clearContext();
    }
}