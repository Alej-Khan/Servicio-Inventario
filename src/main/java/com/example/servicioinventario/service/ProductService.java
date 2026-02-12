package com.example.servicioinventario.service;

import com.example.servicioinventario.model.Product;
import com.example.servicioinventario.repository.ProductRepository;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;

@Service
public class ProductService {

    private final ProductRepository repository;

    public ProductService(ProductRepository repository) {
        this.repository = repository;
    }

    // Métodos CRUD básicos
    public List<Product> getAllProducts() {
        return repository.findAll();
    }

    public Optional<Product> getProductById(Long id) {
        return repository.findById(id);
    }

    public Product createProduct(Product product) {
        return repository.save(product);
    }

    public Optional<Product> updateProduct(Long id, Product productDetails) {
        return repository.findById(id).map(existing -> {
            existing.setNombre(productDetails.getNombre());
            existing.setCantidad(productDetails.getCantidad());
            existing.setPrecio(productDetails.getPrecio());
            return repository.save(existing);
        });
    }

    public boolean deleteProduct(Long id) {
        if (repository.existsById(id)) {
            repository.deleteById(id);
            return true;
        }
        return false;
    }

    // Métodos de búsqueda específicos
    public List<Product> searchByName(String nombre) {
        return repository.findByNombreContainingIgnoreCase(nombre);
    }

    public List<Product> findByExactName(String nombre) {
        return repository.findByNombre(nombre);
    }

    public boolean existsByName(String nombre) {
        return repository.existsByNombre(nombre);
    }

    public List<Product> findLowStockProducts(int minStock) {
        return repository.findByCantidadLessThan(minStock);
    }

    public List<Product> findProductsByPriceRange(double minPrice, double maxPrice) {
        return repository.findByPrecioBetween(minPrice, maxPrice);
    }

    // Métodos de lógica de negocio
    public double calculateTotalInventoryValue() {
        return repository.findAll().stream()
                .mapToDouble(p -> p.getCantidad() * p.getPrecio())
                .sum();
    }

    public int getTotalStockQuantity() {
        return repository.findAll().stream()
                .mapToInt(Product::getCantidad)
                .sum();
    }

    public Optional<Product> updateStock(Long id, int newQuantity) {
        return repository.findById(id).map(existing -> {
            existing.setCantidad(newQuantity);
            return repository.save(existing);
        });
    }

}
