package com.xyz.app.servlet;

final class Html {
    private Html() {}

    static String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }

    static String page(String title, String body) {
        return "<!DOCTYPE html><html><head><meta charset='utf-8'><title>" + esc(title) + "</title>"
             + "<link rel='stylesheet' href='style.css'></head><body><div class='wrap'>"
             + "<h1>" + esc(title) + "</h1>" + body
             + "<p class='nav'><a href='index.html'>Home</a></p></div></body></html>";
    }
}
