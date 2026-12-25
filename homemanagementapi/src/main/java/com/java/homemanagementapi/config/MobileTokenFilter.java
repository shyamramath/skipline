package com.java.homemanagementapi.config;

import com.java.homemanagementapi.model.User;
import com.java.homemanagementapi.service.MobileAuthService;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.http.HttpHeaders;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.AuthorityUtils;
import org.springframework.security.core.context.SecurityContext;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.oauth2.client.authentication.OAuth2AuthenticationToken;
import org.springframework.security.oauth2.core.user.DefaultOAuth2User;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Signs in requests that carry the mobile app's token. The user looks the same as one from the
 * website's login, so controllers work for both. Created in SecurityConfig rather than as a
 * component, because Spring Boot would also run a component outside the security chain.
 */
public class MobileTokenFilter extends OncePerRequestFilter {

    private static final String PREFIX = "Bearer ";

    private final MobileAuthService mobileAuth;

    public MobileTokenFilter(MobileAuthService mobileAuth) {
        this.mobileAuth = mobileAuth;
    }

    /** The app's token, or null if the request has none. */
    public static String tokenFrom(String authorizationHeader) {
        return authorizationHeader != null && authorizationHeader.startsWith(PREFIX)
                ? authorizationHeader.substring(PREFIX.length()).trim()
                : null;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws ServletException, IOException {
        String token = tokenFrom(request.getHeader(HttpHeaders.AUTHORIZATION));
        if (token != null) {
            mobileAuth.findUser(token).ifPresent(MobileTokenFilter::authenticate);
        }
        chain.doFilter(request, response);
    }

    private static void authenticate(User user) {
        Map<String, Object> attributes = new HashMap<>();
        attributes.put("sub", user.getGoogleId());
        attributes.put("email", user.getEmail());
        attributes.put("name", user.getName());
        attributes.put("picture", user.getPicture());
        List<GrantedAuthority> roles =
                AuthorityUtils.createAuthorityList("ROLE_USER");

        SecurityContext context = SecurityContextHolder.createEmptyContext();
        context.setAuthentication(new OAuth2AuthenticationToken(
                new DefaultOAuth2User(roles, attributes, "sub"), roles, "google"));
        SecurityContextHolder.setContext(context);
    }
}
