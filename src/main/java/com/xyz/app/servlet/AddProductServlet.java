package com.xyz.app.servlet;

import com.xyz.app.model.Product;
import com.xyz.app.service.ProductService;
import java.io.IOException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/** ABC Technologies: add a product (form in addProduct.html). */
@WebServlet("/addProduct")
public class AddProductServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.setContentType("text/html;charset=UTF-8");
        String body;
        try {
            double price = Double.parseDouble(req.getParameter("price"));
            Product p = ProductService.getInstance().addProduct(req.getParameter("name"), req.getParameter("category"), price);
            body = "<p class='ok'>Product <b>" + Html.esc(p.getName()) + "</b> added with ID " + p.getId() + ".</p>"
                 + "<p><a href='addProduct.html'>Add another</a> | <a href='displayProducts'>View all products</a></p>";
        } catch (RuntimeException e) {
            resp.setStatus(400);
            body = "<p class='err'>Could not add product: " + Html.esc(e.getMessage()) + "</p><p><a href='addProduct.html'>Try again</a></p>";
        }
        resp.getWriter().write(Html.page("Add Product", body));
    }
}
