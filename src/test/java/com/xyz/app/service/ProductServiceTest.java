package com.xyz.app.service;

import static org.junit.Assert.assertEquals;
import com.xyz.app.model.Product;
import org.junit.Before;
import org.junit.Test;

public class ProductServiceTest {
    private ProductService service;

    @Before
    public void setUp() { service = new ProductService(); }

    @Test
    public void addProductAssignsIdsInOrder() {
        Product a = service.addProduct("Laptop", "Electronics", 799.99);
        Product b = service.addProduct("Shoes", "Fashion", 59.5);
        assertEquals(1, a.getId());
        assertEquals(2, b.getId());
        assertEquals(2, service.getAllProducts().size());
    }

    @Test
    public void addProductTrimsName() {
        assertEquals("Phone", service.addProduct("  Phone ", "Electronics", 10).getName());
    }

    @Test(expected = IllegalArgumentException.class)
    public void emptyNameIsRejected() { service.addProduct(" ", "x", 1); }

    @Test(expected = IllegalArgumentException.class)
    public void negativePriceIsRejected() { service.addProduct("Bad", "x", -1); }
}
