package com.xyz.app.servlet;

import com.xyz.app.model.User;
import com.xyz.app.service.UserService;
import java.io.IOException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/** XYZ Technologies phase 2: admin can view, add and delete users. */
@WebServlet("/admin/users")
public class AdminUserServlet extends HttpServlet {

    private boolean isAdmin(HttpServletRequest req) {
        Object u = req.getSession(false) == null ? null : req.getSession(false).getAttribute("user");
        return u instanceof User && ((User) u).isAdmin();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        if (!isAdmin(req)) { resp.sendRedirect("../login.html"); return; }
        resp.setContentType("text/html;charset=UTF-8");
        StringBuilder sb = new StringBuilder("<table><tr><th>Username</th><th>Role</th><th></th></tr>");
        for (User u : UserService.getInstance().getAllUsers()) {
            sb.append("<tr><td>").append(Html.esc(u.getUsername())).append("</td><td>").append(u.getRole())
              .append("</td><td><form method='post'><input type='hidden' name='action' value='delete'>")
              .append("<input type='hidden' name='username' value='").append(Html.esc(u.getUsername()))
              .append("'><button>Delete</button></form></td></tr>");
        }
        sb.append("</table><h2>Add user</h2><form method='post'><input type='hidden' name='action' value='add'>")
          .append("<input name='username' placeholder='Username' required> <input name='password' type='password' placeholder='Password' required> ")
          .append("<select name='role'><option>USER</option><option>ADMIN</option></select> <button>Add</button></form>");
        resp.getWriter().write(Html.page("Admin - Manage Users", sb.toString()).replace("href='style.css'", "href='../style.css'").replace("href='index.html'", "href='../index.html'"));
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        if (!isAdmin(req)) { resp.sendRedirect("../login.html"); return; }
        String action = req.getParameter("action");
        try {
            if ("add".equals(action)) {
                UserService.getInstance().addUser(req.getParameter("username"), req.getParameter("password"), req.getParameter("role"));
            } else if ("delete".equals(action)) {
                UserService.getInstance().deleteUser(req.getParameter("username"));
            }
        } catch (IllegalArgumentException ignored) {
            // invalid input: just show the list again
        }
        resp.sendRedirect("users");
    }
}
