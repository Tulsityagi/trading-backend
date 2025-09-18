package com.trading.backend.controller;

import com.trading.backend.entity.*;
import com.trading.backend.repository.*;
import com.trading.backend.dto.CreateProductRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/seller")
@CrossOrigin
public class SellerController {

    @Autowired
    private ProductRepository productRepo;

    @Autowired
    private SellerListingRepository listingRepo;

    @Autowired
    private UserRepository userRepo;

    // seller selects an approved product from admin catalog and creates own listing
    @PostMapping("/listing/{productId}")
    public ResponseEntity<?> createListing(@PathVariable Long productId, @RequestParam Double price) {
        var optP = productRepo.findById(productId);
        if (optP.isEmpty() || !optP.get().isApproved()) {
            return ResponseEntity.badRequest().body("Product not available or not approved");
        }
        String username = SecurityContextHolder.getContext().getAuthentication().getName();
        var seller = userRepo.findByUsername(username).orElseThrow();
        SellerListing listing = new SellerListing();
        listing.setProduct(optP.get());
        listing.setSeller(seller);
        listing.setPrice(price);
        listing.setActive(true);
        listingRepo.save(listing);
        return ResponseEntity.ok(listing);
    }

    // seller: view own listings
    @GetMapping("/listings")
    public ResponseEntity<?> myListings() {
        String username = SecurityContextHolder.getContext().getAuthentication().getName();
        var seller = userRepo.findByUsername(username).orElseThrow();
        List<SellerListing> list = listingRepo.findBySeller(seller);
        return ResponseEntity.ok(list);
    }

    // seller: deactivate listing
    @PutMapping("/listing/{id}/deactivate")
    public ResponseEntity<?> deactivate(@PathVariable Long id) {
        return listingRepo.findById(id).map(l -> {
            l.setActive(false);
            listingRepo.save(l);
            return ResponseEntity.ok(l);
        }).orElse(ResponseEntity.notFound().build());
    }
}
