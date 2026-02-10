package com.example.retail_shop.models;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
@Entity
@Table(name = "expense_category")
public class ExpenseCategory {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "expense_cat_id", nullable = false)
    private Integer id;

    @Column(name = "name" , nullable = false)
    private String name;

    @OneToMany(mappedBy = "expenseCategory" , fetch = FetchType.LAZY)
    private List<Expens> expenses;


}