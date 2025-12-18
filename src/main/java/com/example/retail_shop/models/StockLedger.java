package com.example.retail_shop.models;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import org.hibernate.annotations.ColumnDefault;
import org.hibernate.annotations.OnDelete;
import org.hibernate.annotations.OnDeleteAction;

import java.math.BigDecimal;
import java.time.Instant;

@Getter
@Setter
@Entity
@Table(name = "stock_ledger")
public class StockLedger {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "ledger_id", nullable = false)
    private Integer id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "product_id", nullable = false)
    private Product product;

    @ManyToOne(fetch = FetchType.LAZY)
    @OnDelete(action = OnDeleteAction.SET_NULL)
    @JoinColumn(name = "batch_id")
    private ProductBatch batch;

    @Column(name = "warehouse_id")
    private Integer warehouseId;

    @Lob
    @Column(name = "reference_type", nullable = false)
    private String referenceType;

    @Column(name = "reference_id")
    private Integer referenceId;

    @Column(name = "qty_change", nullable = false, precision = 18, scale = 4)
    private BigDecimal qtyChange;

    @ColumnDefault("'pcs'")
    @Column(name = "unit", length = 20)
    private String unit;

    @ColumnDefault("CURRENT_TIMESTAMP")
    @Column(name = "created_at")
    private Instant createdAt;

}