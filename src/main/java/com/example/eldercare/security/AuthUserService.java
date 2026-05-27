package com.example.eldercare.security;

import com.example.eldercare.entity.User;
import com.example.eldercare.entity.UserProfile;
import com.example.eldercare.repository.UserProfileRepository;
import com.example.eldercare.repository.UserRepository;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

@Service
public class AuthUserService implements UserDetailsService {

	private final UserRepository userRepository;
	private final UserProfileRepository userProfileRepository;

	public AuthUserService(UserRepository userRepository, UserProfileRepository userProfileRepository) {
		this.userRepository = userRepository;
		this.userProfileRepository = userProfileRepository;
	}

	@Override
	public UserDetails loadUserByUsername(String email) throws UsernameNotFoundException {
		User user = userRepository.findByEmail(email)
				.orElseThrow(() -> new UsernameNotFoundException("user not found"));

		UserProfile profile = userProfileRepository.findById(user.getId())
				.orElseThrow(() -> new UsernameNotFoundException("user profile not found"));

		return new AuthUser(user.getId(), user.getEmail(), user.getPasswordHash(), profile.getRole(), user.getStatus());
	}
}

