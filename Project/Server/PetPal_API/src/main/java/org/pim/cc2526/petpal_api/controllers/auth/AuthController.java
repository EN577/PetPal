package org.pim.cc2526.petpal_api.controllers.auth;

import jakarta.validation.Valid;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.pim.cc2526.petpal_api.models.dto.auth.LoginRequest;
import org.pim.cc2526.petpal_api.models.dto.auth.AuthResponse;
import org.pim.cc2526.petpal_api.models.dto.auth.LogoutRequest;
import org.pim.cc2526.petpal_api.models.dto.auth.RefreshTokenRequest;
import org.pim.cc2526.petpal_api.models.dto.auth.RegisterRequest;
import org.pim.cc2526.petpal_api.services.auth.AuthService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api")
public class AuthController {

    private final AuthService authService;

    public AuthController(AuthService authService) {
        this.authService = authService;
    }

    @PostMapping("/login")
    public ResponseEntity<AuthResponse> authenticateUser(@Valid @RequestBody LoginRequest loginRequest) {
        return ResponseEntity.ok(authService.login(loginRequest));
    }

    @PostMapping("/register")
    public ResponseEntity<AuthResponse> registerUser(@Valid @RequestBody RegisterRequest registerRequest) {
        return ResponseEntity.ok(authService.register(registerRequest));
    }

    @PostMapping("/refresh")
    public ResponseEntity<AuthResponse> refresh(
            @Valid @RequestBody(required = false) RefreshTokenRequest request,
            @RequestParam(required = false) String refreshToken
    ) {
        String effectiveToken = request != null ? request.refreshToken() : refreshToken;
        if (!StringUtils.hasText(effectiveToken)) {
            throw new IllegalArgumentException("Refresh token is required");
        }
        return ResponseEntity.ok(authService.refreshToken(effectiveToken));
    }

    @PostMapping("/logout")
    public ResponseEntity<String> logout(
            @Valid @RequestBody LogoutRequest request,
            HttpServletRequest httpRequest,
            HttpServletResponse httpResponse
    ) {

        authService.logout(request.refreshToken());

        HttpSession session = httpRequest.getSession(false);
        if (session != null) {
            session.invalidate();
        }

        SecurityContextHolder.clearContext();

        return ResponseEntity.ok("Logged out successfully");
    }

    @PostMapping("/logout-all")
    public ResponseEntity<String> logoutAll(Authentication authentication) {
        authService.logoutAll(authentication);

        return ResponseEntity.ok("Logged out from all devices");
    }
}
