package com.trading.backend.controller;

import com.trading.backend.dto.*;
import com.trading.backend.entity.Role;
import com.trading.backend.entity.User;
import com.trading.backend.repository.UserRepository;
import com.trading.backend.security.JwtUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication;
import org.springframework.http.ResponseEntity;
import org.springframework.security.authentication.*;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

import java.util.*;

@RestController
@RequestMapping("/api/auth")
@CrossOrigin(origins = "*")
public class AuthController {

    @Autowired
    AuthenticationManager authenticationManager;

    @Autowired
    UserRepository userRepository;

    @Autowired
    PasswordEncoder passwordEncoder;

    @Autowired
    JwtUtils jwtUtils;

    @PostMapping("/signin")
    public ResponseEntity<?> authenticateUser(@RequestBody LoginRequest loginRequest) {
        Authentication authentication = authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(loginRequest.getUsername(), loginRequest.getPassword()));

        SecurityContextHolder.getContext().setAuthentication(authentication);
        String token = jwtUtils.generateJwtToken(authentication);

        org.springframework.security.core.userdetails.User ud
                = (org.springframework.security.core.userdetails.User) authentication.getPrincipal();

        List<String> roles = ud.getAuthorities().stream().map(a -> a.getAuthority()).toList();
        Optional<User> optUser = userRepository.findByUsername(ud.getUsername());

        return ResponseEntity.ok(new JwtResponse(token, "Bearer", optUser.map(User::getId).orElse(null),
                ud.getUsername(), optUser.map(User::getEmail).orElse(""), roles));
    }

    @PostMapping("/signup")
    public ResponseEntity<?> registerUser(@RequestBody SignupRequest req) {
        if (userRepository.existsByUsername(req.getUsername())) {
            return ResponseEntity.badRequest().body("Error: Username is already taken!");
        }
        if (userRepository.existsByEmail(req.getEmail())) {
            return ResponseEntity.badRequest().body("Error: Email is already in use!");
        }

        User user = new User();
        user.setUsername(req.getUsername());
        user.setEmail(req.getEmail());
        user.setPassword(passwordEncoder.encode(req.getPassword()));

        Set<String> strRoles = req.getRoles();
        Set<Role> roles = new HashSet<>();
        if (strRoles == null) {
            roles.add(Role.ROLE_BUYER);
        } else {
            for (String r : strRoles) {
                switch (r.toLowerCase()) {
                    case "seller": roles.add(Role.ROLE_SELLER); break;
                    case "admin":
                        // disallow public admin signup
                        return ResponseEntity.badRequest().body("Cannot assign ADMIN role via public signup");
                    default: roles.add(Role.ROLE_BUYER);
                }
            }
        }
        user.setRoles(roles);
        userRepository.save(user);
        return ResponseEntity.ok("User registered successfully!");
    }
}
