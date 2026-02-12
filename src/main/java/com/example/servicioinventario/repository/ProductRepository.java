package com.example.servicioinventario.repository;

import com.example.servicioinventario.model.Product;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ProductRepository extends JpaRepository<Product, Long> {

    // Un repositorio JPA para la entidad Product, con métodos CRUD básicos

    // Buscar productos por nombre exacto
    List<Product> findByNombre(String nombre);

    // Buscar productos cuyo nombre contenga una cadena (case-insensitive)
    List<Product> findByNombreContainingIgnoreCase(String nombre);

    // Consultas de existencia por nombre
    boolean existsByNombre(String nombre);

    // Buscar productos con cantidad menor que un valor
    List<Product> findByCantidadLessThan(int cantidad);

    // Buscar productos por rango de precio
    List<Product> findByPrecioBetween(double min, double max);

}
