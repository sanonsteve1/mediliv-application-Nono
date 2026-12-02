package com.onea.abcash.security;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.lang.NonNull;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.web.authentication.WebAuthenticationDetailsSource;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;

@Component
public class JwtRequestFilter extends OncePerRequestFilter {

    private static final Logger log = LoggerFactory.getLogger(JwtRequestFilter.class);

    private final UserDetailsService userDetailsService;
    private final JwtTokenUtils jwtTokenUtils;

    public JwtRequestFilter(UserDetailsService userDetailsService, JwtTokenUtils jwtTokenUtils) {
        this.userDetailsService = userDetailsService;
        this.jwtTokenUtils = jwtTokenUtils;
    }

    @Override
    protected void doFilterInternal(@NonNull HttpServletRequest request,
                                    @NonNull HttpServletResponse response,
                                    @NonNull FilterChain filterChain) throws ServletException, IOException {

        String path = request.getServletPath();
        if (path.contains("/ws/securite/auth") || path.contains("/ws/securite/inscription")) {
            filterChain.doFilter(request, response);
            return;
        }

        final String authHeader = request.getHeader("Authorization");
        if (authHeader == null || !authHeader.startsWith("Bearer ")) {
            filterChain.doFilter(request, response);
            return;
        }

        if (SecurityContextHolder.getContext().getAuthentication() == null) {
            authentifier(authHeader.substring(7).trim(), request);
        }
        filterChain.doFilter(request, response);
    }

    /**
     * Un jeton invalide (signature, expiration, compte supprimé ou désactivé)
     * ne provoque pas d'erreur ici : la requête continue sans identité. Les
     * routes publiques restent accessibles et les routes protégées répondent
     * 401 via le point d'entrée de {@link SecurityConfig}.
     */
    private void authentifier(String jwt, HttpServletRequest request) {
        try {
            String telephone = jwtTokenUtils.getUsernameFromToken(jwt);
            if (telephone == null) {
                return;
            }
            UserDetails userDetails = userDetailsService.loadUserByUsername(telephone);
            if (!userDetails.isEnabled() || !jwtTokenUtils.isTokenValid(jwt, userDetails)) {
                return;
            }
            UsernamePasswordAuthenticationToken authToken =
                    new UsernamePasswordAuthenticationToken(userDetails, null, userDetails.getAuthorities());
            authToken.setDetails(new WebAuthenticationDetailsSource().buildDetails(request));
            SecurityContextHolder.getContext().setAuthentication(authToken);
        } catch (RuntimeException e) {
            SecurityContextHolder.clearContext();
            log.debug("Jeton refusé : {}", e.getClass().getSimpleName());
        }
    }
}
