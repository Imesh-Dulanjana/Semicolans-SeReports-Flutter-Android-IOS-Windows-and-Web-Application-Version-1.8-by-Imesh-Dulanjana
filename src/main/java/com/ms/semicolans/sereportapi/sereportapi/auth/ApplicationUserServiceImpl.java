package com.ms.semicolans.sereportapi.sereportapi.service.impl;

import com.ms.semicolans.sereportapi.sereportapi.auth.ApplicationUser;
import com.ms.semicolans.sereportapi.sereportapi.entity.main.CompanyDetails;
import com.ms.semicolans.sereportapi.sereportapi.exception.PaymentRequiredException;
import com.ms.semicolans.sereportapi.sereportapi.repo.CompanyDetailsRepo;
import com.ms.semicolans.sereportapi.sereportapi.repo.UserAccountsRepo;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.util.HashSet;
import java.util.Optional;
import java.util.Set;

import static com.ms.semicolans.sereportapi.sereportapi.security.ApplicationUserRole.*;

@Slf4j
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

    public UserDetails loadUserByUsernameAndPinnumber(String username, String pinnumber)
            throws UsernameNotFoundException {
        log.info("=== LOGIN STEP 1: Validating username + password + pinnumber ===");
        log.debug("Username: {}, Pinnumber: {}", username, pinnumber);
        
        Optional<CompanyDetails> systemUser = companyDetailsRepo.findByUserNameAndPinnumber(username, pinnumber);
        if (systemUser.isPresent()) {
            log.info("✓ Step 1 PASSED: Credentials valid");
            return buildApplicationUserForSystemUser(systemUser.get());
        } else {
            log.warn("✗ Step 1 FAILED: Invalid credentials");
            throw new UsernameNotFoundException("Invalid Username, Password, or Pin Number.");
        }
    }

    public void validateSeReportsAccess(String username, String pinnumber)
            throws IllegalAccessException {
        log.info("=== LOGIN STEP 2: Validating SeReportsLogin access ===");
        log.debug("Username: {}, Pinnumber: {}", username, pinnumber);
        
        Optional<com.ms.semicolans.sereportapi.sereportapi.entity.main.UserAccounts> userAccount =
                userAccountsRepo.findByUserNameAndPinnumber(username, pinnumber);

        if (!userAccount.isPresent()) {
            log.warn("✗ Step 2 FAILED: User account not found");
            throw new IllegalAccessException("You do not have access for SeReports.");
        }

        com.ms.semicolans.sereportapi.sereportapi.entity.main.UserAccounts account = userAccount.get();
        String seReportsLogin = account.getSeReportsLogin();

        log.debug("SeReportsLogin value: '{}'", seReportsLogin);

        if (seReportsLogin == null || seReportsLogin.trim().isEmpty() || !seReportsLogin.trim().equals("1")) {
            log.warn("✗ Step 2 FAILED: No SeReportsLogin access. Value: '{}'", seReportsLogin);
            throw new IllegalAccessException("You do not have access for SeReports.");
        }
        
        log.info("✓ Step 2 PASSED: SeReportsLogin access granted");
    }

    public void validateSubscriptionExpiry(String pinnumber)
            throws PaymentRequiredException {
        log.info("=== LOGIN STEP 3: Validating subscription expiry ===");
        log.debug("Pinnumber: {}", pinnumber);
        
        Optional<CompanyDetails> companyDetails = companyDetailsRepo.findByPinnumber(pinnumber);

        if (!companyDetails.isPresent()) {
            log.warn("✗ Step 3 FAILED: Company details not found for pinnumber: {}", pinnumber);
            throw new PaymentRequiredException("Company details not found.");
        }

        CompanyDetails company = companyDetails.get();
        java.time.LocalDate expiryDate = company.getExpiryDate();
        
        log.debug("Expiry Date from DB: {}", expiryDate);
        log.debug("Today's Date: {}", LocalDate.now());

        if (expiryDate == null) {
            log.warn("✗ Step 3 FAILED: Expiry date is NULL");
            throw new PaymentRequiredException("Expiry date not configured.");
        }

        if (expiryDate.isBefore(LocalDate.now())) {
            log.warn("✗ Step 3 FAILED: Subscription EXPIRED. ExpiryDate: {}, Today: {}", expiryDate, LocalDate.now());
            throw new PaymentRequiredException("Your SeReports Subscription has expired.");
        }
        
        log.info("✓ Step 3 PASSED: Subscription is VALID. Expires on: {}", expiryDate);
    }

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
        return new ApplicationUser(
                systemUser.getPassword().trim(),
                systemUser.getUsername(),
                grantedAuthorities,
                true,
                true,
                true,
                isActive,
                systemUser.getCompanyId()
        );
    }
}