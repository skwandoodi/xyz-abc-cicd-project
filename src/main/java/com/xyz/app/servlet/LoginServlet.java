package com.xyz.app.servlet;

import com.xyz.app.model.User;
import com.xyz.app.service.UserService;
import java.io.IOException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/** XYZ Technologies: user login and admin login module. */
@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        User u = UserService.getInstance().login(req.getParameter("username"), req.getParameter("password"));
        if (u == null) {
            resp.setStatus(401);
            resp.setContentType("text/html;charset=UTF-8");
            resp.getWriter().write(Html.page("Login failed", "<p class='err'>Invalid username or password.</p><p><a href='login.html'>Try again</a></p>"));
            return;
        }
        req.getSession(true).setAttribute("user", u);
        if (u.isAdmin()) {
            resp.sendRedirect("admin/users");
        } else {
            resp.setContentType("text/html;charset=UTF-8");
            resp.getWriter().write(Html.page("Welcome, " + u.getUsername(),
                "<p class='ok'>You are logged in. Browse the course catalog below.</p>"
                + "<ul><li>DevOps Foundations</li><li>Java for Beginners</li><li>Cloud Computing with AWS</li></ul>"));
        }
    }
}
