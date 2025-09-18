package com.trading.backend.entity;

import lombok.Data;
import lombok.NoArgsConstructor;

import javax.persistence.*;
import java.time.Instant;

@Entity
@Table(name="orders")
@Data
@NoArgsConstructor
public class OrderEntity {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne
    private User buyer;

    @ManyToOne
    private SellerListing sellerListing;

    private Integer quantity;

    private String status = "PLACED";

    private Instant createdAt = Instant.now();
}
