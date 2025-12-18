package com.example.retail_shop.models;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import org.hibernate.annotations.ColumnDefault;
import org.hibernate.annotations.OnDelete;
import org.hibernate.annotations.OnDeleteAction;

import java.math.BigDecimal;
import java.time.LocalDate;

@Getter
@Setter
@Entity
@Table(name = "promotion")
public class Promotion {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "promotion_id", nullable = false)
    private Integer id;

    @Column(name = "promo_name")
    private String promoName;

    @ColumnDefault("'PERCENT'")
    @Lob
    @Column(name = "promo_type")
    private String promoType;

    @ManyToOne(fetch = FetchType.LAZY)
    @OnDelete(action = OnDeleteAction.SET_NULL)
    @JoinColumn(name = "product_id")
    private Product product;

    @ManyToOne(fetch = FetchType.LAZY)
    @OnDelete(action = OnDeleteAction.SET_NULL)
    @JoinColumn(name = "category_id")
    private Category category;

    @ColumnDefault("1.0000")
    @Column(name = "min_qty", precision = 18, scale = 4)
    private BigDecimal minQty;

    @ColumnDefault("0.0000")
    @Column(name = "discount_percent", precision = 10, scale = 4)
    private BigDecimal discountPercent;

    @ColumnDefault("0.0000")
    @Column(name = "discount_amount", precision = 18, scale = 4)
    private BigDecimal discountAmount;

    @ColumnDefault("0.0000")
    @Column(name = "free_qty", precision = 18, scale = 4)
    private BigDecimal freeQty;

    @Column(name = "start_date")
    private LocalDate startDate;

    @Column(name = "end_date")
    private LocalDate endDate;

    @ColumnDefault("1")
    @Column(name = "is_active")
    private Boolean isActive;

}