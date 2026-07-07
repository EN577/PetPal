package org.pim.cc2526.petpal_api.controllers.user;

import jakarta.validation.Valid;
import org.pim.cc2526.petpal_api.models.dto.auth.AuthResponse;
import org.pim.cc2526.petpal_api.models.dto.user.ChangePasswordRequest;
import org.pim.cc2526.petpal_api.models.dto.user.UpdateUserRequest;
import org.pim.cc2526.petpal_api.models.dto.user.UserDTO;
import org.pim.cc2526.petpal_api.models.entities.User;
import org.pim.cc2526.petpal_api.security.CustomUserDetails;
import org.pim.cc2526.petpal_api.services.user.UserService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.ArrayList;
import java.util.List;

@RestController
@RequestMapping("/api/users")
public class UserController {

    private final UserService userService;

    public UserController(UserService userService) {
        this.userService = userService;
    }

    @PreAuthorize("hasRole('ADMIN')")
    @GetMapping
    public ResponseEntity<List<UserDTO>> getUsers() {
        List<UserDTO> userDTOList = new ArrayList<>();

        List<User> userList = userService.getAllUsers();

        userList.forEach(user -> userDTOList.add(new UserDTO(user)));

        return ResponseEntity.ok(userDTOList);
    }

    @PreAuthorize("hasRole('ADMIN') or #id == authentication.principal.id")
    @GetMapping("/{id}")
    public ResponseEntity<UserDTO> getUser(@PathVariable Long id) {
        return ResponseEntity.ok(new UserDTO(userService.getUserById(id)));
    }

    @GetMapping("/self")
    public ResponseEntity<UserDTO> getSelf(@AuthenticationPrincipal CustomUserDetails principal) {
        return ResponseEntity.ok(new UserDTO(userService.getUserById(principal.getId())));
    }

    @PutMapping("/self")
    public ResponseEntity<AuthResponse> updateSelf(@AuthenticationPrincipal CustomUserDetails principal, @Valid @RequestBody UpdateUserRequest updateUserRequest) {
        return ResponseEntity.ok(userService.updateUser(principal.getId(), updateUserRequest));
    }

    @PutMapping("/self/password")
    public ResponseEntity<AuthResponse> updateSelfPassword(@AuthenticationPrincipal CustomUserDetails principal, @Valid @RequestBody ChangePasswordRequest changePasswordRequest) {
        return ResponseEntity.ok(userService.changePassword(principal.getId(), changePasswordRequest));
    }

}
