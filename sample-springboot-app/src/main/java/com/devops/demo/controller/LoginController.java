package com.devops.demo.controller;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;

@Controller
public class LoginController {

    private static final String STATIC_USERNAME = "admin";
    private static final String STATIC_PASSWORD = "password123";

    @GetMapping({"/", "/login"})
    public String loginPage() {
        return "login";
    }

    @PostMapping("/login")
    public String handleLogin(
            @RequestParam("username") String username,
            @RequestParam("password") String password,
            Model model) {
        if (STATIC_USERNAME.equals(username) && STATIC_PASSWORD.equals(password)) {
            model.addAttribute("username", username);
            return "success";
        }
        model.addAttribute("error", "Invalid username or password. Please try again.");
        return "login";
    }
}
