package org.pim.cc2526.petpal_api.controllers.petmarkt;

import lombok.RequiredArgsConstructor;
import org.pim.cc2526.petpal_api.models.dto.petmarkt.payment_info.PaymentMethodResponseDto;
import org.pim.cc2526.petpal_api.security.CustomUserDetails;
import org.pim.cc2526.petpal_api.services.petmarkt.PaymentMethodsService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/payment-methods")
@RequiredArgsConstructor
public class PaymentMethodController {
    private final PaymentMethodsService paymentMethodsService;

    @GetMapping("/own")
    public ResponseEntity<List<PaymentMethodResponseDto>> getPaymentMethods(@AuthenticationPrincipal CustomUserDetails principal) {
        return ResponseEntity.ok(paymentMethodsService.getPaymentMethods(principal.getId()));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deletePaymentMethod(@PathVariable Long id, @AuthenticationPrincipal CustomUserDetails principal) {
        paymentMethodsService.deleteOnePaymentMethod(principal.getId(), id);
        return ResponseEntity.noContent().build();
    }

    @DeleteMapping("/own")
    public ResponseEntity<Void> deletePaymentMethods(@AuthenticationPrincipal CustomUserDetails principal) {
        paymentMethodsService.deletePaymentMethods(principal.getId());
        return ResponseEntity.noContent().build();
    }
}
