package com.example.eldercare.security;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.JwtException;
import io.jsonwebtoken.security.Keys;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.Date;

@Service
public class JwtService {

	private final SecretKey key;
	private final String issuer;
	private final long expiresSeconds;

	public JwtService(
			@Value("${app.jwt.secret}") String secret,
			@Value("${app.jwt.issuer}") String issuer,
			@Value("${app.jwt.expires-seconds}") long expiresSeconds
	) {
		this.key = Keys.hmacShaKeyFor(secret.getBytes(StandardCharsets.UTF_8));
		this.issuer = issuer;
		this.expiresSeconds = expiresSeconds;
	}

	public String generateToken(String userId, String role) {
		Instant now = Instant.now();
		return Jwts.builder()
				.issuer(issuer)
				.subject(userId)
				.claim("role", role)
				.issuedAt(Date.from(now))
				.expiration(Date.from(now.plusSeconds(expiresSeconds)))
				.signWith(key)
				.compact();
	}

	public Claims parseClaims(String token) {
		try {
			return Jwts.parser()
					.verifyWith(key)
					.requireIssuer(issuer)
					.build()
					.parseSignedClaims(token)
					.getPayload();
		} catch (JwtException | IllegalArgumentException e) {
			return null;
		}
	}
}

