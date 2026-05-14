package com.ms.semicolans.sereportapi.sereportapi.repo;

import com.ms.semicolans.sereportapi.sereportapi.entity.main.UserAccounts;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.Optional;

public interface UserAccountsRepo extends JpaRepository<UserAccounts, Long> {
    @Query(value = "SELECT * FROM tbl_UserAccounts WHERE UserName=?1", nativeQuery = true)
    Optional<UserAccounts> findByUserName(String userName);

    @Query(value = "SELECT * FROM tbl_UserAccounts WHERE UserName=?1 AND UserPinCode=?2", nativeQuery = true)
    Optional<UserAccounts> findByUserNameAndPinnumber(String userName, String pinnumber);
}
