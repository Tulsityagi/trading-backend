package com.trading.backend.dto;

import lombok.Data;

@Data
public class PlaceOrderRequest {
    private Long sellerListingId;
    private Integer quantity;
}
