package org.pim.cc2526.petpal_api.security;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.config.annotation.authentication.configuration.AuthenticationConfiguration;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.annotation.web.configurers.AbstractHttpConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.core.AuthenticationException;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;

@Configuration
@EnableWebSecurity
@EnableMethodSecurity
public class SecurityConfig {

    public static final String API_ARTICLES = "/api/articles/**";
    public static final String API_VET_CLINICS = "/api/vet-clinics/**";
    public static final String API_CARETAKERS = "/api/caretakers/**";
    public static final String API_DOCTORS = "/api/doctors/**";
    public static final String API_PRODUCTS = "/api/products/**";

    public static final String ADMIN = "ADMIN";
    public static final String USER = "USER";

    private final JwtAuthenticationFilter jwtAuthFilter;

    public SecurityConfig(JwtAuthenticationFilter jwtAuthFilter) {
        this.jwtAuthFilter = jwtAuthFilter;
    }

    @Bean
    public SecurityFilterChain securityFilterChain(
            HttpSecurity http,
            JwtAuthEntryPoint authEntryPoint,
            JwtAccessDeniedHandler accessDeniedHandler
    ) throws SecurityException {
        http
                .csrf(AbstractHttpConfigurer::disable) // Disable CSRF for stateless APIs
                .exceptionHandling(ex -> ex
                        .authenticationEntryPoint(authEntryPoint) // 401 Errors
                        .accessDeniedHandler(accessDeniedHandler) // 403 Errors
                )
                .authorizeHttpRequests(auth -> auth
                        .requestMatchers("/api/public/*").permitAll() // Public endpoints
                        .requestMatchers("/api/login").permitAll() // Login endpoint to get JWT
                        .requestMatchers("/api/register").permitAll() // Register endpoint
                        .requestMatchers("/api/refresh").permitAll() // Refresh token — must be public (called when JWT is expired)
                        .requestMatchers("/api/logout").permitAll() // Logout — called with possibly-expired JWT

                        .requestMatchers(HttpMethod.GET, API_ARTICLES).permitAll() // Allows access to public Article getters
                        .requestMatchers(HttpMethod.POST, API_ARTICLES).hasRole(ADMIN) // More protection for admin endpoints
                        .requestMatchers(HttpMethod.PUT, API_ARTICLES).hasRole(ADMIN)
                        .requestMatchers(HttpMethod.DELETE, API_ARTICLES).hasRole(ADMIN)

                        .requestMatchers(HttpMethod.GET, API_VET_CLINICS).permitAll() // Allows access to public Clinic getters
                        .requestMatchers(HttpMethod.POST, API_VET_CLINICS).hasRole(ADMIN) // More protection for admin endpoints
                        .requestMatchers(HttpMethod.PUT, API_VET_CLINICS).hasRole(ADMIN)
                        .requestMatchers(HttpMethod.DELETE, API_VET_CLINICS).hasRole(ADMIN)

                        .requestMatchers(HttpMethod.GET, API_CARETAKERS).permitAll() // Allows access to public Caretaker getters
                        .requestMatchers(HttpMethod.POST, API_CARETAKERS).hasRole(ADMIN) // More protection for admin endpoints
                        .requestMatchers(HttpMethod.PUT, API_CARETAKERS).hasRole(ADMIN)
                        .requestMatchers(HttpMethod.DELETE, API_CARETAKERS).hasRole(ADMIN)

                        .requestMatchers(HttpMethod.GET, API_DOCTORS).permitAll() // Allows access to public Doctor getters
                        .requestMatchers(HttpMethod.POST,   API_DOCTORS).hasRole(ADMIN) // More protection for admin endpoints
                        .requestMatchers(HttpMethod.PUT,    API_DOCTORS).hasRole(ADMIN)
                        .requestMatchers(HttpMethod.DELETE, API_DOCTORS).hasRole(ADMIN)

                        .requestMatchers(HttpMethod.GET, API_PRODUCTS).permitAll() // Allows access to public Product getters
                        .requestMatchers(HttpMethod.POST, "/api/products/reviews").hasRole(USER)
                        .requestMatchers(HttpMethod.POST,   API_PRODUCTS).hasRole(ADMIN) // More protection for admin endpoints
                        .requestMatchers(HttpMethod.PUT,    API_PRODUCTS).hasRole(ADMIN)
                        .requestMatchers(HttpMethod.DELETE, API_PRODUCTS).hasRole(ADMIN)
                        .requestMatchers(HttpMethod.GET,    "/api/product-categories/**").permitAll() // Allows access to public Product Category getters
                        .requestMatchers("/api/cart/**").hasRole(USER)
                        .requestMatchers("/api/wishlist/**").hasRole(USER)
                        .requestMatchers("/api/orders/**").hasRole(USER)

                        .anyRequest().authenticated() // All other endpoints require auth
                )
                .sessionManagement(session -> session
                        .sessionCreationPolicy(SessionCreationPolicy.STATELESS) // No sessions (stateless)
                )
                .addFilterBefore(jwtAuthFilter, UsernamePasswordAuthenticationFilter.class)
        ;

        return http.build();
    }

    @Bean
    public AuthenticationManager authenticationManager(AuthenticationConfiguration config) throws AuthenticationException {
        return config.getAuthenticationManager();
    }

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }
}