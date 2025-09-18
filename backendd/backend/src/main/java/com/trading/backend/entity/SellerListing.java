package com.trading.backend.entity;

import lombok.Data;
import lombok.NoArgsConstructor;

import javax.persistence.*;

@Entity
@Table(name="seller_listings")
@Data
@NoArgsConstructor
public class SellerListing {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne
    private User seller;

    @ManyToOne
    private Product product;

    private Double price;  // seller's price
    private boolean active = true;
}
