package com.trading.backend;

import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;

import com.trading.backend.entity.Role;
import com.trading.backend.entity.User;
import com.trading.backend.repository.UserRepository;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;

@SpringBootApplication
public class BackendApplication {
	public static void main(String[] args) {
		SpringApplication.run(BackendApplication.class, args);
	}

	@Bean
	public PasswordEncoder passwordEncoder() {
		return new BCryptPasswordEncoder();
	}

	// Create default admin if not exists
	@Bean
	CommandLineRunner init(UserRepository userRepo, PasswordEncoder encoder) {
		return args -> {
			if (!userRepo.existsByUsername("admin")) {
				User admin = new User();
				admin.setUsername("admin");
				admin.setEmail("admin@example.com");
				admin.setPassword(encoder.encode("admin123"));
				admin.getRoles().add(Role.ROLE_ADMIN);
				userRepo.save(admin);
				System.out.println("Created admin/admin123");
			}
		};
	}
}
