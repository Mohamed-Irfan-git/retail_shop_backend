package com.example.retail_shop.models;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import org.hibernate.annotations.ColumnDefault;

import java.math.BigDecimal;
import java.time.LocalDate;

@Getter
@Setter
@Entity
@Table(name = "cashbook")
public class Cashbook {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "cashbook_id", nullable = false)
    private Integer id;

    @Column(name = "date", nullable = false)
    private LocalDate date;

    @ColumnDefault("0.0000")
    @Column(name = "opening_balance", precision = 18, scale = 4)
    private BigDecimal openingBalance;

    @ColumnDefault("0.0000")
    @Column(name = "total_in", precision = 18, scale = 4)
    private BigDecimal totalIn;

    @ColumnDefault("0.0000")
    @Column(name = "total_out", precision = 18, scale = 4)
    private BigDecimal totalOut;

    @ColumnDefault("0.0000")
    @Column(name = "closing_balance", precision = 18, scale = 4)
    private BigDecimal closingBalance;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id")
    private User user ;

}