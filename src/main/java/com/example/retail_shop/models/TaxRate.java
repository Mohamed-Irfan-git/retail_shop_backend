package com.example.retail_shop.models;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import org.hibernate.annotations.ColumnDefault;

import java.math.BigDecimal;

@Getter
@Setter
@Entity
@Table(name = "tax_rate")
public class TaxRate {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "tax_id", nullable = false)
    private Integer id;

    @Column(name = "tax_name")
    private String taxName;

    @Column(name = "rate_percent", precision = 10, scale = 4)
    private BigDecimal ratePercent;

    @ColumnDefault("0")
    @Column(name = "is_compound")
    private Boolean isCompound;

}