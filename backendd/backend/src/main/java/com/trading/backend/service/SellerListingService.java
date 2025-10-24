package com.trading.backend.service;

import com.trading.backend.entity.SellerListing;
import com.trading.backend.entity.User;
import com.trading.backend.entity.Product;
import com.trading.backend.repository.SellerListingRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.util.List;
import java.util.Optional;

@Service
public class SellerListingService {

    @Autowired
    private SellerListingRepository sellerListingRepository;

    // ✅ Create a new seller listing
    public SellerListing createListing(SellerListing listing) {
        return sellerListingRepository.save(listing);
    }

    // ✅ Update existing listing
    public SellerListing updateListing(SellerListing listing) {
        return sellerListingRepository.save(listing);
    }

    // ✅ Delete listing
    public void deleteListing(Long id) {
        sellerListingRepository.deleteById(id);
    }

    // ✅ Get listings by seller
    public List<SellerListing> getListingsBySeller(User seller) {
        return sellerListingRepository.findBySeller(seller);
    }

    // ✅ Get listings for a specific product
    public List<SellerListing> getListingsByProduct(Product product) {
        return sellerListingRepository.findByProduct(product);
    }

    // ✅ Get listing by ID
    public Optional<SellerListing> getListingById(Long id) {
        return sellerListingRepository.findById(id);
    }
}
