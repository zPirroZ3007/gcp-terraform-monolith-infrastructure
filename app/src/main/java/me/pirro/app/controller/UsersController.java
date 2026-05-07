package me.pirro.app.controller;

import lombok.RequiredArgsConstructor;
import me.pirro.app.model.User;
import me.pirro.app.repository.UserRepository;
import me.pirro.app.service.UserService;
import org.springframework.cache.Cache;
import org.springframework.cache.CacheManager;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Collection;
import java.util.Collections;
import java.util.List;

@RestController
@RequestMapping("/users")
@RequiredArgsConstructor
public class UsersController {

    private final UserRepository userRepository;
    private final UserService userService;
    private final CacheManager cacheManager;

    @GetMapping("/all")
    public ResponseEntity<List<User>> all() {
        return ResponseEntity.ok(userService.findAll());
    }

    @CacheEvict(value = "users", allEntries = true)
    @GetMapping("/insert")
    public ResponseEntity<User> insert(String email, String username) {
        User user = new User(email, username);
        userRepository.save(user);
        return ResponseEntity.ok(user);
    }

    @GetMapping("/cache/keys")
    public ResponseEntity<Collection<String>> cacheKeys() {
        Cache cache = cacheManager.getCache("users");

        return ResponseEntity.ok(cacheManager.getCacheNames());
    }

}
