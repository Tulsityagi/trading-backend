package com.trading.backend.repository;

import com.trading.backend.entity.SellerListing;
import com.trading.backend.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface SellerListingRepository extends JpaRepository<SellerListing, Long> {
    List<SellerListing> findBySeller(User seller);
}
