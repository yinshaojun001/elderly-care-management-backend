package com.example.eldercare.security;

import com.example.eldercare.entity.Role;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;

import java.util.Collection;
import java.util.List;

public class AuthUser implements UserDetails {

	private final String userId;
	private final String email;
	private final String passwordHash;
	private final Role role;
	private final String status;

	public AuthUser(String userId, String email, String passwordHash, Role role, String status) {
		this.userId = userId;
		this.email = email;
		this.passwordHash = passwordHash;
		this.role = role;
		this.status = status;
	}

	public String getUserId() {
		return userId;
	}

	public Role getRole() {
		return role;
	}

	@Override
	public Collection<? extends GrantedAuthority> getAuthorities() {
		String authority = "ROLE_" + role.name().toUpperCase();
		return List.of(new SimpleGrantedAuthority(authority));
	}

	@Override
	public String getPassword() {
		return passwordHash;
	}

	@Override
	public String getUsername() {
		return email;
	}

	@Override
	public boolean isAccountNonExpired() {
		return true;
	}

	@Override
	public boolean isAccountNonLocked() {
		return true;
	}

	@Override
	public boolean isCredentialsNonExpired() {
		return true;
	}

	@Override
	public boolean isEnabled() {
		return "active".equalsIgnoreCase(status);
	}
}

