package com.wms.gateway.model.repositories;

import com.wms.gateway.dto.entity.UserEntityDTO;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;
import java.util.UUID;

public interface MUserRepositories extends JpaRepository<UserEntityDTO, UUID> {
    Optional<UserEntityDTO> findByUserEntityDTOId(UUID userId);
}
