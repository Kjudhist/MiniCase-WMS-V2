package com.wms.gateway.service.implementation;

import com.wms.gateway.dto.entity.OauthDTO;
import com.wms.gateway.model.repositories.MUserRepositories;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class MUserLoginImplementation {

    private final MUserRepositories mUserRepository;

    public Optional<OauthDTO> findByUserID(UUID userEntityDTOId) {

        return mUserRepository.findByUserEntityDTOId(userEntityDTOId)
                .map(userEntityDTO -> new OauthDTO(
                        userEntityDTO.getUserEntityDTOId(),
                        userEntityDTO.getUserEntityDTOPassword(),
                        List.of("ADMIN")
                ));
    }
}