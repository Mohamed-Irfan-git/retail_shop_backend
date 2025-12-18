package com.example.retail_shop.models;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@Getter
@Setter
@Entity
@Table(name = "payment_method")
public class PaymentMethod {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "payment_id", nullable = false)
    private Integer id;

    @Column(name = "payment_name", nullable = false, length = 100)
    private String paymentName;

    @Column(name = "params")
    @JdbcTypeCode(SqlTypes.JSON)
    private Map<String, Object> params;

    @OneToMany(mappedBy = "paymentMethod")
    private List<BillPayment> billPayments = new ArrayList<>();

    @OneToMany(mappedBy = "paymentMethod")
    private List<Cheque> cheques = new ArrayList<>();

    @OneToMany(mappedBy = "paymentMethod")
    private List<CustomerPayment> customerPayments = new ArrayList<>();

    @OneToMany(mappedBy = "paymentMethod")
    private List<Expens> expenses;
}