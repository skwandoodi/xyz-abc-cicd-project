package com.xyz.app.servlet;

import com.xyz.app.model.Product;
import com.xyz.app.service.ProductService;
import java.io.IOException;
import java.util.List;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/** ABC Technologies: display product details. */
@WebServlet("/displayProducts")
public class DisplayProductServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.setContentType("text/html;charset=UTF-8");
        List<Product> list = ProductService.getInstance().getAllProducts();
        StringBuilder sb = new StringBuilder();
        if (list.isEmpty()) {
            sb.append("<p>No products yet. <a href='addProduct.html'>Add one</a>.</p>");
        } else {
            sb.append("<table><tr><th>ID</th><th>Name</th><th>Category</th><th>Price</th></tr>");
            for (Product p : list) {
                sb.append("<tr><td>").append(p.getId()).append("</td><td>").append(Html.esc(p.getName()))
                  .append("</td><td>").append(Html.esc(p.getCategory())).append("</td><td>")
                  .append(String.format("%.2f", p.getPrice())).append("</td></tr>");
            }
            sb.append("</table>");
        }
        resp.getWriter().write(Html.page("Product Details", sb.toString()));
    }
}
