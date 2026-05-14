package com.ms.semicolans.sereportapi.sereportapi.jwt;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.ms.semicolans.sereportapi.sereportapi.exception.CustomAuthenticationException;
import com.ms.semicolans.sereportapi.sereportapi.service.impl.ApplicationUserServiceImpl;
import io.jsonwebtoken.Jwts;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.AuthenticationException;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;

import javax.crypto.SecretKey;
import java.io.IOException;
import java.time.LocalDate;
import java.util.Date;

@Slf4j
public class JwtUsernameAndPasswordAuthenticationFilter extends UsernamePasswordAuthenticationFilter {

    private final AuthenticationManager authenticationManager;
    private final JwtConfig jwtConfig;
    private final SecretKey secretKey;
    private final ApplicationUserServiceImpl applicationUserService;

    public JwtUsernameAndPasswordAuthenticationFilter(AuthenticationManager authenticationManager, 
                                                      JwtConfig jwtConfig, 
                                                      SecretKey secretKey, 
                                                      ApplicationUserServiceImpl applicationUserService) {
        this.authenticationManager = authenticationManager;
        this.jwtConfig = jwtConfig;
        this.secretKey = secretKey;
        this.applicationUserService = applicationUserService;
    }

    @Override
    public Authentication attemptAuthentication(HttpServletRequest request,
                                                HttpServletResponse response) throws AuthenticationException {
        try {
            log.info("========== LOGIN ATTEMPT STARTED ==========");
            
            UsernameAndPasswordAuthenticationRequest authenticationRequest =
                    new ObjectMapper().readValue(request.getInputStream(),
                            UsernameAndPasswordAuthenticationRequest.class);

            log.info("Login request received for user: {}", authenticationRequest.getUsername());

            // STEP 1: Validate username + password + pinnumber
            applicationUserService.loadUserByUsernameAndPinnumber(
                    authenticationRequest.getUsername(),
                    authenticationRequest.getPinnumber()
            );

            // STEP 2: Validate SeReportsLogin access
            applicationUserService.validateSeReportsAccess(
                    authenticationRequest.getUsername(),
                    authenticationRequest.getPinnumber()
            );

            // STEP 3: Validate subscription expiry - THIS IS THE CRITICAL VALIDATION
            applicationUserService.validateSubscriptionExpiry(
                    authenticationRequest.getPinnumber()
            );

            log.info("========== ALL VALIDATIONS PASSED - AUTHENTICATING ==========");

            Authentication authentication = new UsernamePasswordAuthenticationToken(
                    authenticationRequest.getUsername(),
                    authenticationRequest.getPassword()
            );
            return authenticationManager.authenticate(authentication);

        } catch (AuthenticationException e) {
            log.error("AuthenticationException caught: {}", e.getMessage(), e);
            throw e;
        } catch (Exception e) {
            log.error("Exception caught in attemptAuthentication: {} | Message: {}", 
                    e.getClass().getName(), e.getMessage(), e);
            throw new CustomAuthenticationException(e.getMessage(), e);
        }
    }

    @Override
    protected void successfulAuthentication(HttpServletRequest request,
                                            HttpServletResponse response,
                                            FilterChain chain,
                                            Authentication authResult) throws IOException, ServletException {
        log.info("========== AUTHENTICATION SUCCESSFUL ==========");
        log.info("User: {} authenticated successfully", authResult.getName());
        
        String token = Jwts.builder()
                .setSubject(authResult.getName())
                .claim("authorities", authResult.getAuthorities())
                .setIssuedAt(new Date())
                .setExpiration(java.sql.Date.valueOf(LocalDate.now()
                        .plusDays(jwtConfig.getTokenExpirationAfterDays())))
                .signWith(secretKey)
                .compact();
        response.addHeader(jwtConfig.getAuthorizationHeader(),
                jwtConfig.getTokenPrefix() + token);
    }
}