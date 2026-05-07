package me.pirro.app.service;

import lombok.RequiredArgsConstructor;
import me.pirro.app.model.User;
import me.pirro.app.repository.UserRepository;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class UserService {

    private final UserRepository userRepository;

    @Cacheable("users")
    public List<User> findAll() {
        return userRepository.findAll();
    }

}
