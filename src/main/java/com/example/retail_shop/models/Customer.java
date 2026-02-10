package com.example.retail_shop.models;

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
@Table(name = "customer")
public class Customer {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "customer_id", nullable = false)
    private Integer id;

    @Column(name = "customer_name", nullable = false)
    private String customerName;

    @Column(name = "nic", length = 50)
    private String nic;

    @Column(name = "gender", length = 10)
    private String gender;

    @Lob
    @Column(name = "address")
    private String address;

    @Column(name = "phone_number", length = 50)
    private String phoneNumber;

    @Column(name = "email")
    private String email;

    @ColumnDefault("0.0000")
    @Column(name = "credit_limit", precision = 18, scale = 4)
    private BigDecimal creditLimit;

    @ColumnDefault("CURRENT_TIMESTAMP")
    @Column(name = "created_at")
    private Instant createdAt;

    @OneToMany(mappedBy = "customer")
    private List<Bill> bills = new ArrayList<>();

    @OneToMany(mappedBy = "customer")
    private List<CustomerPayment> payments = new ArrayList<>();

    @OneToMany(mappedBy = "customer")
    private List<Loyalty> loyaltyList = new ArrayList<>();


}