package com.example.retail_shop.models;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import org.hibernate.annotations.ColumnDefault;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;

@Getter
@Setter
@Entity
@Table(name = "users")
public class User {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "user_id", nullable = false)
    private Integer id;

    @Column(name = "fname", length = 100)
    private String fname;

    @Column(name = "lname", length = 100)
    private String lname;

    @Column(name = "email")
    private String email;

    @Column(name = "password_hash")
    private String passwordHash;

    @ColumnDefault("1")
    @Column(name = "is_active")
    private Boolean isActive;

    @ColumnDefault("CURRENT_TIMESTAMP")
    @Column(name = "created_at")
    private Instant createdAt;

    @Column(name = "last_login")
    private Instant lastLogin;

    @OneToMany(mappedBy = "user")
    private List<Bill> bills = new ArrayList<>();

    @OneToMany(mappedBy = "user")
    private List<AuditLog> auditLogs = new ArrayList<>();

    @OneToMany(mappedBy = "user")
    private List<Cashbook> cashbooks = new ArrayList<>();

    @OneToMany(mappedBy = "user")
    private List<Cheque> cheques = new ArrayList<>();

    @OneToMany(mappedBy = "user")
    private List<CustomerPayment> customerPayments = new ArrayList<>();

    @OneToMany(mappedBy = "user")
    private List<Expens>  expenses;

    @OneToMany(mappedBy = "user")
    private List<Good> goods = new ArrayList<>();



}