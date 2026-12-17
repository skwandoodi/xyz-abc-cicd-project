package com.xyz.app.service;

import static org.junit.Assert.*;
import org.junit.Before;
import org.junit.Test;

public class UserServiceTest {
    private UserService service;

    @Before
    public void setUp() { service = new UserService(); }

    @Test
    public void adminCanLogin() {
        assertTrue(service.login("admin", "admin123").isAdmin());
    }

    @Test
    public void wrongPasswordFails() { assertNull(service.login("admin", "nope")); }

    @Test
    public void addAndDeleteUser() {
        assertTrue(service.addUser("alice", "pw", "USER"));
        assertFalse("duplicate username rejected", service.addUser("alice", "pw2", "USER"));
        assertNotNull(service.login("alice", "pw"));
        assertTrue(service.deleteUser("alice"));
        assertNull(service.login("alice", "pw"));
    }

    @Test
    public void builtInAdminCannotBeDeleted() { assertFalse(service.deleteUser("admin")); }
}
