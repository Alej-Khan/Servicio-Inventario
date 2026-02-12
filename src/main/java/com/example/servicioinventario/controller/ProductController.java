package com.example.servicioinventario.controller;

import com.example.servicioinventario.model.Product;
import com.example.servicioinventario.service.ProductService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import jakarta.validation.Valid;
import java.net.URI;
import java.util.List;

@RestController
@RequestMapping("/api/productos")
public class ProductController {

    private final ProductService service;

    public ProductController(ProductService service) {
        this.service = service;
    }

    // GET: Obtener todos los productos (200 OK)
    @GetMapping
    public List<Product> all() {
        return service.getAllProducts();
    }

    // GET: Obtener un producto por ID (200 OK o 404 Not Found)
    @GetMapping("/{id}")
    public ResponseEntity<Product> get(@PathVariable Long id) {
        return service.getProductById(id)
                .map(ResponseEntity::ok)
                .orElseGet(() -> ResponseEntity.notFound().build());
    }

    // POST: Crear un nuevo producto (201 Created)
    @PostMapping
    public ResponseEntity<Product> create(@Valid @RequestBody Product producto) {
        Product saved = service.createProduct(producto);
        return ResponseEntity.created(URI.create("/api/productos/" + saved.getId())).body(saved);
    }

    // PUT: Actualizar un producto completo (200 OK o 404 Not Found)
    @PutMapping("/{id}")
    public ResponseEntity<Product> update(@PathVariable Long id, @Valid @RequestBody Product producto) {
        return service.updateProduct(id, producto)
                .map(ResponseEntity::ok)
                .orElseGet(() -> ResponseEntity.notFound().build());
    }

    // PATCH: Actualizar solo la cantidad en stock (200 OK o 404 Not Found)
    @PatchMapping("/{id}/stock")
    public ResponseEntity<Product> updateStock(@PathVariable Long id, @RequestParam int cantidad) {
        return service.updateStock(id, cantidad)
                .map(ResponseEntity::ok)
                .orElseGet(() -> ResponseEntity.notFound().build());
    }

    // DELETE: Eliminar un producto (204 No Content o 404 Not Found)
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        if (service.deleteProduct(id)) {
            return ResponseEntity.noContent().build();
        }
        return ResponseEntity.notFound().build();
    }

    // GET: Buscar productos por nombre (búsqueda parcial, case-insensitive)
    @GetMapping("/buscar/nombre")
    public List<Product> searchByName(@RequestParam String nombre) {
        return service.searchByName(nombre);
    }

    // GET: Buscar productos con bajo inventario
    @GetMapping("/buscar/bajo-stock")
    public List<Product> findLowStockProducts(@RequestParam(defaultValue = "10") int minStock) {
        return service.findLowStockProducts(minStock);
    }

    // GET: Buscar productos por rango de precio
    @GetMapping("/buscar/precio")
    public List<Product> findByPriceRange(@RequestParam double minPrecio, @RequestParam double maxPrecio) {
        return service.findProductsByPriceRange(minPrecio, maxPrecio);
    }

    // GET: Obtener valor total del inventario
    @GetMapping("/estadisticas/valor-total")
    public ResponseEntity<Double> getTotalInventoryValue() {
        double total = service.calculateTotalInventoryValue();
        return ResponseEntity.ok(total);
    }

    // GET: Obtener cantidad total de productos en stock
    @GetMapping("/estadisticas/stock-total")
    public ResponseEntity<Integer> getTotalStock() {
        int total = service.getTotalStockQuantity();
        return ResponseEntity.ok(total);
    }
}
