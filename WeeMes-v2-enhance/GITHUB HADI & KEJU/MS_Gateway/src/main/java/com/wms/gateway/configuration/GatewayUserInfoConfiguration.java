package com.wms.gateway.configuration;

import com.wms.gateway.dto.entity.OauthDTO;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;

import java.util.Collection;
import java.util.stream.Collectors;

@RequiredArgsConstructor
public class GatewayUserInfoConfiguration implements UserDetails {

    private OauthDTO oauthDTO;
    public GatewayUserInfoConfiguration(OauthDTO oauthDTO) {
        this.oauthDTO = oauthDTO;
    }

    @Override
    public Collection<? extends GrantedAuthority> getAuthorities() {
        return oauthDTO
                .getUsersOauthRoles()
                .stream()
                .map(SimpleGrantedAuthority::new)
                .collect(Collectors.toList());
    }

    @Override
    public String getPassword() {
        return oauthDTO.getUsersOauthCredentials();
    }

    public String getUsername() {
        return oauthDTO.getUsersOauthIDF().toString();
    }

    public boolean isAccountNonExpired() {
        return true;
    }

    public boolean isAccountNonLocked() {
        return true;
    }

    public boolean isCredentialsNonExpired() {
        return true;
    }

    public boolean isEnabled() {
        return true;
    }
}

