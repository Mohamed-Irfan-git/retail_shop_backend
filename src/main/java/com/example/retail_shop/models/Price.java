package com.example.retail_shop.models;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import org.hibernate.annotations.ColumnDefault;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;

@Getter
@Setter
@Entity
@Table(name = "price")
public class Price {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "price_id", nullable = false)
    private Integer id;

    @Column(name = "retail_price", precision = 18, scale = 4)
    private BigDecimal retailPrice;

    @Column(name = "wholesale_price", precision = 18, scale = 4)
    private BigDecimal wholesalePrice;

    @Column(name = "credit_price", precision = 18, scale = 4)
    private BigDecimal creditPrice;

    @Column(name = "online_price", precision = 18, scale = 4)
    private BigDecimal onlinePrice;

    @Column(name = "effective_from")
    private LocalDate effectiveFrom;

    @Column(name = "effective_to")
    private LocalDate effectiveTo;

    @ColumnDefault("CURRENT_TIMESTAMP")
    @Column(name = "created_at")
    private Instant createdAt;

}