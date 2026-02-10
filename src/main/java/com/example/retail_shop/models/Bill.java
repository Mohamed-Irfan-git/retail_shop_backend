package com.example.retail_shop.models;

import com.example.retail_shop.enums.BillStatus;
import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import org.hibernate.annotations.ColumnDefault;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;


@Getter
@Setter
@Entity
@Table(name = "bill")
public class Bill {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "bill_no", nullable = false)
    private Integer id;

    @Column(name = "total", precision = 18, scale = 4)
    private BigDecimal total;

    @ColumnDefault("0.0000")
    @Column(name = "discount", precision = 18, scale = 4)
    private BigDecimal discount;

    @ColumnDefault("0.0000")
    @Column(name = "tax_amount", precision = 18, scale = 4)
    private BigDecimal taxAmount;

    @Column(name = "net_total", precision = 18, scale = 4)
    private BigDecimal netTotal;

    @ColumnDefault("'PAID'")
    @Enumerated(EnumType.STRING)
    @Column(name = "status")
    private BillStatus status;

    @ColumnDefault("CURRENT_TIMESTAMP")
    @Column(name = "created_at")
    private Instant createdAt;


    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "customer_id")
    private Customer customer;

    @ManyToOne(fetch = FetchType.LAZY,optional = false)
    @JoinColumn(name = "user_id" ,nullable = false)
    private User user;

    @ManyToOne(fetch = FetchType.LAZY,optional = false)
    @JoinColumn(name = "bill_type_id")
    private BillType billType;

    @OneToMany(mappedBy = "bill")
    private List<BillItem> billItems = new ArrayList<>();

    @OneToMany(mappedBy = "bill")
    private List<BillPayment> billPayments = new ArrayList<>();

    @OneToMany(mappedBy = "bill")
    private List<CustomerPayment> customerPayments = new ArrayList<>();
}