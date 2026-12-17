package com.xyz.app.service;

import com.xyz.app.model.Product;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.concurrent.atomic.AtomicInteger;

/** In-memory product store used by the ABC Technologies servlets. */
public class ProductService {
    private static final ProductService INSTANCE = new ProductService();
    private final List<Product> products = Collections.synchronizedList(new ArrayList<>());
    private final AtomicInteger nextId = new AtomicInteger(1);

    public static ProductService getInstance() { return INSTANCE; }

    public Product addProduct(String name, String category, double price) {
        if (name == null || name.trim().isEmpty()) {
            throw new IllegalArgumentException("Product name is required");
        }
        if (price < 0) {
            throw new IllegalArgumentException("Price cannot be negative");
        }
        Product p = new Product(nextId.getAndIncrement(), name.trim(), category == null ? "" : category.trim(), price);
        products.add(p);
        return p;
    }

    public List<Product> getAllProducts() {
        synchronized (products) { return new ArrayList<>(products); }
    }

    public void clear() { products.clear(); nextId.set(1); }
}
