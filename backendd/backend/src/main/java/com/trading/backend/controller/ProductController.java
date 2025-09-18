package com.trading.backend.controller;

import com.trading.backend.dto.CreateProductRequest;
import com.trading.backend.entity.Product;
import com.trading.backend.repository.ProductRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/admin")
@CrossOrigin
public class ProductController {

    @Autowired
    private ProductRepository productRepo;

    // Admin: add product (product initially unapproved)
    @PostMapping("/product")
    public ResponseEntity<?> addProduct(@RequestBody CreateProductRequest req) {
        Product p = new Product();
        p.setName(req.getName());
        p.setDescription(req.getDescription());
        p.setPrice(req.getPrice());
        p.setApproved(false);
        productRepo.save(p);
        return ResponseEntity.ok(p);
    }

    // Admin: approve product
    @PutMapping("/product/{id}/approve")
    public ResponseEntity<?> approve(@PathVariable Long id) {
        return productRepo.findById(id).map(p -> {
            p.setApproved(true);
            productRepo.save(p);
            return ResponseEntity.ok(p);
        }).orElse(ResponseEntity.notFound().build());
    }

    // Admin: delete product
    @DeleteMapping("/product/{id}")
    public ResponseEntity<?> deleteProduct(@PathVariable Long id) {
        if (!productRepo.existsById(id)) return ResponseEntity.notFound().build();
        productRepo.deleteById(id);
        return ResponseEntity.ok("Deleted");
    }

    // Public: browse approved products (used by buyers)
    @GetMapping("/browse")
    @RequestMapping(value = "/browse", method = RequestMethod.GET) // accessible to others via security config
    public List<Product> browseApproved() {
        return productRepo.findByApprovedTrue();
    }
}
