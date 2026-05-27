package com.example.eldercare.security;

import io.jsonwebtoken.Claims;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.http.HttpHeaders;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.List;

@Component
public class JwtAuthFilter extends OncePerRequestFilter {

	private final JwtService jwtService;

	public JwtAuthFilter(JwtService jwtService) {
		this.jwtService = jwtService;
	}

	@Override
	protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain)
			throws ServletException, IOException {
		String header = request.getHeader(HttpHeaders.AUTHORIZATION);
		if (header != null && header.startsWith("Bearer ")) {
			String token = header.substring("Bearer ".length());
			Claims claims = jwtService.parseClaims(token);
			if (claims != null) {
				String userId = claims.getSubject();
				Object roleObj = claims.get("role");
				String role = roleObj == null ? null : roleObj.toString();
				if (userId != null && role != null && SecurityContextHolder.getContext().getAuthentication() == null) {
					String authority = role.startsWith("ROLE_") ? role : "ROLE_" + role.toUpperCase();
					UsernamePasswordAuthenticationToken authentication = new UsernamePasswordAuthenticationToken(
							userId,
							null,
							List.of(new SimpleGrantedAuthority(authority))
					);
					SecurityContextHolder.getContext().setAuthentication(authentication);
				}
			}
		}
		filterChain.doFilter(request, response);
	}
}

