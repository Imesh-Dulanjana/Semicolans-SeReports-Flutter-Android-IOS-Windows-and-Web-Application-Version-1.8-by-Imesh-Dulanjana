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

/**
 * Custom authentication failure handler that returns proper HTTP status codes
 * based on the specific validation failure:
 *
 * 402: Subscription expired        (PaymentRequiredException cause)
 * 403: No SeReportsLogin access    (IllegalAccessException cause)
 * 401: Invalid credentials         (everything else)
 */
@Component
public class CustomAuthenticationFailureHandler implements AuthenticationFailureHandler {

    @Override
    public void onAuthenticationFailure(HttpServletRequest request,
                                        HttpServletResponse response,
                                        AuthenticationException exception) throws IOException, ServletException {

        response.setContentType(MediaType.APPLICATION_JSON_VALUE);

        String message = exception.getMessage();
        int statusCode = 401; // Default: invalid credentials

        // Inspect the wrapped cause to determine the correct HTTP status code
        Throwable cause = exception.getCause() != null ? exception.getCause() : exception;

        if (cause instanceof PaymentRequiredException) {
            statusCode = 402; // Subscription expired
        } else if (cause instanceof IllegalAccessException) {
            statusCode = 403; // No SeReportsLogin access
        }

        response.setStatus(statusCode);

        final Map<String, Object> body = new HashMap<>();
        body.put("status", statusCode);
        body.put("message", message != null ? message : "Authentication failed");

        final ObjectMapper mapper = new ObjectMapper();
        mapper.writeValue(response.getOutputStream(), body);
    }
}