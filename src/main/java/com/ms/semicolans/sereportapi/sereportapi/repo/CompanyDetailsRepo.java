package com.ms.semicolans.sereportapi.sereportapi.repo;

import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import com.ms.semicolans.sereportapi.sereportapi.entity.main.CompanyDetails;

public interface CompanyDetailsRepo extends JpaRepository<CompanyDetails, String> {
    @Query(value = "SELECT * FROM tbl_CompanyDetails WHERE UserName=?1", nativeQuery = true)
    public Optional<CompanyDetails> findByUserName(String username);

    @Query(value = "SELECT * FROM tbl_CompanyDetails WHERE UserName=?1 AND pinnumber=?2", nativeQuery = true)
    public Optional<CompanyDetails> findByUserNameAndPinnumber(String username, String pinnumber);

    @Query(value = "SELECT * FROM tbl_CompanyDetails WHERE pinnumber=?1", nativeQuery = true)
    public Optional<CompanyDetails> findByPinnumber(String pinnumber);
}
