package com.wms.gateway.service.interfacing;

import com.wms.gateway.dto.entity.OauthDTO;

import java.util.Optional;
import java.util.UUID;

public interface MUserLoginInterface {

    Optional<OauthDTO> findByUserID(UUID userEntityDTOId);
}

