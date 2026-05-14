package com.ms.semicolans.sereportapi.sereportapi.exception;

import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

import org.springframework.http.MediaType;
import org.springframework.security.core.AuthenticationException;
import org.springframework.security.web.authentication.AuthenticationFailureHandler;
import org.springframework.stereotype.Component;

import com.fasterxml.jackson.databind.ObjectMapper;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.extern.slf4j.Slf4j;

@Slf4j
@Component
public class CustomAuthenticationFailureHandler implements AuthenticationFailureHandler {

    @Override
    public void onAuthenticationFailure(HttpServletRequest request,
                                        HttpServletResponse response,
                                        AuthenticationException exception) throws IOException, ServletException {

        log.error("========== AUTHENTICATION FAILED ==========");
        log.error("Exception Type: {}", exception.getClass().getName());
        log.error("Message: {}", exception.getMessage());

        response.setContentType(MediaType.APPLICATION_JSON_VALUE);

        String message = exception.getMessage();
        int statusCode = 401; // Default: invalid credentials

        // Inspect the wrapped cause
        Throwable cause = exception.getCause() != null ? exception.getCause() : exception;

        log.debug("Cause Type: {}", cause.getClass().getName());
        log.debug("Cause Message: {}", cause.getMessage());

        if (cause instanceof PaymentRequiredException) {
            statusCode = 402;
            log.error("✗ PAYMENT REQUIRED (402): Subscription expired");
        } else if (cause instanceof IllegalAccessException) {
            statusCode = 403;
            log.error("✗ FORBIDDEN (403): No SeReportsLogin access");
        } else {
            log.error("✗ UNAUTHORIZED (401): Invalid credentials or unknown error");
        }

        response.setStatus(statusCode);

        final Map<String, Object> body = new HashMap<>();
        body.put("code", statusCode);
        body.put("message", message != null ? message : "Authentication failed");

        log.error("Response Status: {}, Message: {}", statusCode, message);

        final ObjectMapper mapper = new ObjectMapper();
        mapper.writeValue(response.getOutputStream(), body);
    }
}