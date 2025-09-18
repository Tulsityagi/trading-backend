package com.trading.backend.controller;

import com.trading.backend.dto.PlaceOrderRequest;
import com.trading.backend.entity.*;
import com.trading.backend.repository.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api")
@CrossOrigin
public class OrderController {

    @Autowired
    private SellerListingRepository listingRepo;

    @Autowired
    private OrderRepository orderRepo;

    @Autowired
    private UserRepository userRepo;

    // BUYER: place order
    @PostMapping("/buyer/order")
    public ResponseEntity<?> placeOrder(@RequestBody PlaceOrderRequest req) {
        var listingOpt = listingRepo.findById(req.getSellerListingId());
        if (listingOpt.isEmpty() || !listingOpt.get().isActive()) return ResponseEntity.badRequest().body("Listing not available");
        String username = SecurityContextHolder.getContext().getAuthentication().getName();
        User buyer = userRepo.findByUsername(username).orElseThrow();

        OrderEntity order = new OrderEntity();
        order.setBuyer(buyer);
        order.setSellerListing(listingOpt.get());
        order.setQuantity(req.getQuantity());
        order.setStatus("PLACED");
        orderRepo.save(order);
        return ResponseEntity.ok(order);
    }

    // BUYER: view own orders
    @GetMapping("/buyer/orders")
    public ResponseEntity<?> myOrders() {
        String username = SecurityContextHolder.getContext().getAuthentication().getName();
        User buyer = userRepo.findByUsername(username).orElseThrow();
        List<OrderEntity> list = orderRepo.findByBuyer(buyer);
        return ResponseEntity.ok(list);
    }

    // ADMIN: view all orders
    @GetMapping("/admin/orders")
    public ResponseEntity<?> allOrders() {
        return ResponseEntity.ok(orderRepo.findAll());
    }
}
