package org.pim.cc2526.petpal_api.services.user;

import org.pim.cc2526.petpal_api.exceptions.AlreadyExistsException;
import org.pim.cc2526.petpal_api.exceptions.NotFoundException;
import org.pim.cc2526.petpal_api.models.dto.auth.AuthResponse;
import org.pim.cc2526.petpal_api.models.dto.auth.LoginRequest;
import org.pim.cc2526.petpal_api.models.dto.user.ChangePasswordRequest;
import org.pim.cc2526.petpal_api.models.dto.user.UpdateUserRequest;
import org.pim.cc2526.petpal_api.models.entities.User;
import org.pim.cc2526.petpal_api.models.repositories.RefreshTokenRepository;
import org.pim.cc2526.petpal_api.models.repositories.UserRepository;
import org.pim.cc2526.petpal_api.security.JwtUtil;
import org.pim.cc2526.petpal_api.services.auth.AuthService;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class UserService {
    public static final String USER_NOT_FOUND = "User not found";
    private final UserRepository userRepository;
    private final JwtUtil jwtUtil;
    private final PasswordEncoder passwordEncoder;
    private final AuthService authService;
    private final RefreshTokenRepository refreshTokenRepository;

    public UserService(UserRepository userDAO, JwtUtil jwtUtil, PasswordEncoder passwordEncoder, AuthService authService, RefreshTokenRepository refreshTokenRepository) {
        this.userRepository = userDAO;
        this.jwtUtil = jwtUtil;
        this.passwordEncoder = passwordEncoder;
        this.authService = authService;
        this.refreshTokenRepository = refreshTokenRepository;
    }

    public List<User> getAllUsers() {
        return (List<User>) userRepository.findAll();
    }

    public User getUserById(Long id) {
        if (id == null || id < 0) {
            throw new IllegalArgumentException("Invalid user id");
        }

        return userRepository.findById(id).orElseThrow(() -> new NotFoundException(USER_NOT_FOUND));
    }

    public User getUserByEmail(String email) {
        return userRepository.findByEmail(email).orElseThrow(() -> new NotFoundException(USER_NOT_FOUND));
    }

    @Transactional
    public AuthResponse updateUser(Long id, UpdateUserRequest request) {
        User user = getUserById(id);

        boolean emailChanged = false;

        if (request.firstName() != null) {
            user.setFirstName(request.firstName());
        }

        if (request.lastName() != null) {
            user.setLastName(request.lastName());
        }

        if (request.image() != null) {
            user.setImage(request.image());
        }

        if (request.email() != null && !request.email().equals(user.getEmail())) {
            if (userRepository.findByEmail(request.email()).isPresent()) {
                throw new AlreadyExistsException("Email already exists");
            }

            user.setEmail(request.email());
            emailChanged = true;
        }

        userRepository.save(user);

        if (emailChanged) {
            String newAccessToken = jwtUtil.generateToken(user.getEmail());
            return new AuthResponse(newAccessToken, null, true);
        }

        return new AuthResponse(null, null, false);
    }

    @Transactional
    public AuthResponse changePassword(Long id, ChangePasswordRequest request) {
        User user = getUserById(id);

        if (!passwordEncoder.matches(request.oldPassword(), user.getPasswordHash())) {
            throw new BadCredentialsException("Invalid old password");
        }

        user.setPasswordHash(passwordEncoder.encode(request.newPassword()));

        userRepository.save(user);

        refreshTokenRepository.deleteByUser(user);
        return authService.login(new LoginRequest(user.getEmail(), request.newPassword()));
    }
}
