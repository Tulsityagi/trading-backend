package com.trading.backend.repository;

import com.trading.backend.entity.OrderEntity;
import com.trading.backend.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface OrderRepository extends JpaRepository<OrderEntity, Long> {
    List<OrderEntity> findByBuyer(User buyer);
}
