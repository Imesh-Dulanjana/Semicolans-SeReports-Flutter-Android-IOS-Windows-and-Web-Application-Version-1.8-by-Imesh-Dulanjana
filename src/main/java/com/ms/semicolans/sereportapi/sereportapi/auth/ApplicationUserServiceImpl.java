package com.ms.semicolans.sereportapi.sereportapi.service.impl;

import static com.ms.semicolans.sereportapi.sereportapi.security.ApplicationUserRole.*;

import java.time.LocalDate;
import java.util.HashSet;
import java.util.Optional;
import java.util.Set;

import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

import com.ms.semicolans.sereportapi.sereportapi.auth.ApplicationUser;
import com.ms.semicolans.sereportapi.sereportapi.entity.main.CompanyDetails;
import com.ms.semicolans.sereportapi.sereportapi.exception.PaymentRequiredException;
import com.ms.semicolans.sereportapi.sereportapi.repo.CompanyDetailsRepo;
import com.ms.semicolans.sereportapi.sereportapi.repo.UserAccountsRepo;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class ApplicationUserServiceImpl implements UserDetailsService {
    private final CompanyDetailsRepo companyDetailsRepo;
    private final UserAccountsRepo userAccountsRepo;

    @Override
    public UserDetails loadUserByUsername(String username)
            throws UsernameNotFoundException {
        Optional<CompanyDetails> systemUser = companyDetailsRepo.findByUserName(username);
        if (systemUser.isPresent()) {
            return buildApplicationUserForSystemUser(systemUser.get());
        } else {
            throw new UsernameNotFoundException(String.format("username %s not found", username));
        }
    }

    /**
     * STEP 1: Loads user by username AND validates the pinnumber.
     * Throws UsernameNotFoundException if no matching record is found.
     * This validates: username + password + pinnumber match in tbl_UserAccounts
     */
    public UserDetails loadUserByUsernameAndPinnumber(String username, String pinnumber)
            throws UsernameNotFoundException {
        Optional<CompanyDetails> systemUser = companyDetailsRepo.findByUserNameAndPinnumber(username, pinnumber);
        if (systemUser.isPresent()) {
            return buildApplicationUserForSystemUser(systemUser.get());
        } else {
            // HTTP 401: Invalid username, password or pin number
            throw new UsernameNotFoundException(
                    "Invalid Username, Password, or Pin Number.");
        }
    }

    /**
     * STEP 2: Validates that user has SeReportsLogin access in tbl_UserAccounts.
     * The column contains 1 if access granted, or empty/null if no access.
     * Throws IllegalAccessException if user doesn't have SeReportsLogin access.
     */
    public void validateSeReportsAccess(String username, String pinnumber)
            throws IllegalAccessException {
        Optional<com.ms.semicolans.sereportapi.sereportapi.entity.main.UserAccounts> userAccount =
                userAccountsRepo.findByUserNameAndPinnumber(username, pinnumber);

        if (!userAccount.isPresent()) {
            throw new IllegalAccessException("You do not have access for SeReports.");
        }

        com.ms.semicolans.sereportapi.sereportapi.entity.main.UserAccounts account = userAccount.get();
        String seReportsLogin = account.getSeReportsLogin();

        // Check if SeReportsLogin column is 1 (access granted)
        if (seReportsLogin == null || seReportsLogin.trim().isEmpty() || !seReportsLogin.trim().equals("1")) {
            // HTTP 403: Valid credentials but no SeReportsLogin access
            throw new IllegalAccessException("You do not have access for SeReports.");
        }
    }

    /**
     * STEP 3: Validates subscription expiry date from tbl_CompanyDetails.
     * Matched by pinnumber. If ExpiryDate < today, subscription is expired.
     * Throws PaymentRequiredException if subscription is expired.
     */
    public void validateSubscriptionExpiry(String pinnumber)
            throws PaymentRequiredException {
        Optional<CompanyDetails> companyDetails = companyDetailsRepo.findByPinnumber(pinnumber);

        if (!companyDetails.isPresent()) {
            throw new PaymentRequiredException("Company details not found.");
        }

        CompanyDetails company = companyDetails.get();
        java.time.LocalDate expiryDate = company.getExpiryDate();

        if (expiryDate == null) {
            throw new PaymentRequiredException("Expiry date not configured.");
        }

        // Compare ExpiryDate with today
        if (expiryDate.isBefore(LocalDate.now())) {
            // HTTP 402: Subscription expired
            throw new PaymentRequiredException("Your SeReports Subscription has expired.");
        }
    }

    /**
     * Retrieves the full user account including all permission columns for the authenticated user.
     * Called after successful login to populate the app's permission cache.
     */
    public com.ms.semicolans.sereportapi.sereportapi.entity.main.UserAccounts getUserAccountByUsername(String username) {
        Optional<com.ms.semicolans.sereportapi.sereportapi.entity.main.UserAccounts> userAccount =
                userAccountsRepo.findByUserName(username);

        if (!userAccount.isPresent()) {
            throw new UsernameNotFoundException("User not found: " + username);
        }

        return userAccount.get();
    }

    private ApplicationUser buildApplicationUserForSystemUser(CompanyDetails systemUser) {
        Set<SimpleGrantedAuthority> grantedAuthorities = new HashSet<>();

        if (systemUser.getUserType().trim().equals("Admin") || systemUser.getUserType().trim().equals("ADMIN")) {
            grantedAuthorities.addAll(ADMIN.getGrantedAuthorities());
        }
        boolean isActive;
        if (systemUser.getStatus().trim().equalsIgnoreCase("Active")) {
            isActive = true;
        } else {
            isActive = false;
        }
        ApplicationUser user = new ApplicationUser(
                systemUser.getPassword().trim(),
                systemUser.getUsername(),
                grantedAuthorities,
                true,
                true,
                true,
                isActive,
                systemUser.getCompanyId()
        );
        return user;
    }
}