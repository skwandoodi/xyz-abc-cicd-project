package com.xyz.app.service;

import com.xyz.app.model.User;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/** In-memory user store for the XYZ Technologies user and admin modules. */
public class UserService {
    private static final UserService INSTANCE = new UserService();
    private final Map<String, User> users = new ConcurrentHashMap<>();

    public UserService() { reset(); }

    public static UserService getInstance() { return INSTANCE; }

    public final void reset() {
        users.clear();
        users.put("admin", new User("admin", "admin123", "ADMIN"));
        users.put("student", new User("student", "student123", "USER"));
    }

    public User login(String username, String password) {
        if (username == null || password == null) return null;
        User u = users.get(username);
        return (u != null && u.getPassword().equals(password)) ? u : null;
    }

    public boolean addUser(String username, String password, String role) {
        if (username == null || username.trim().isEmpty() || password == null || password.isEmpty()) {
            throw new IllegalArgumentException("Username and password are required");
        }
        String r = "ADMIN".equalsIgnoreCase(role) ? "ADMIN" : "USER";
        return users.putIfAbsent(username.trim(), new User(username.trim(), password, r)) == null;
    }

    public boolean deleteUser(String username) {
        if ("admin".equals(username)) return false; // built-in admin cannot be removed
        return users.remove(username) != null;
    }

    public List<User> getAllUsers() { return new ArrayList<>(users.values()); }
}
