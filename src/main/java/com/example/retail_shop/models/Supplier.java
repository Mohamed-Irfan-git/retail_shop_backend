package com.example.retail_shop.models;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import org.hibernate.annotations.ColumnDefault;

import java.time.Instant;
import java.util.List;

@Getter
@Setter
@Entity
@Table(name = "supplier")
public class Supplier {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "supplier_id", nullable = false)
    private Integer id;

    @Column(name = "supplier_name", nullable = false)
    private String supplierName;

    @Column(name = "rep_name")
    private String repName;

    @ColumnDefault("0")
    @Column(name = "max_check_days")
    private Integer maxCheckDays;

    @Lob
    @Column(name = "address")
    private String address;

    @Column(name = "phone_number", length = 50)
    private String phoneNumber;

    @Column(name = "email")
    private String email;

    @Column(name = "created_at", updatable = false, insertable = false)
    private Instant createdAt;

    @OneToMany(mappedBy = "supplier", fetch = FetchType.LAZY)
    private List<Good> goods;

}