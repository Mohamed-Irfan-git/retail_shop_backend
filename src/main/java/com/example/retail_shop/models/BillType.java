package com.example.retail_shop.models;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

import java.util.ArrayList;
import java.util.List;

@Getter
@Setter
@Entity
@Table(name = "bill_type")
public class BillType {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "bill_type_id", nullable = false)
    private Integer id;

    @Column(name = "bill_type_name", nullable = false, length = 100, unique = true)
    private String billTypeName;


    @OneToMany(mappedBy = "billType")
    List <Bill> bills = new ArrayList<>();

}