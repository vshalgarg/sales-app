package com.code.monks.csm.dto.response;

import java.util.List;

public record CopyCustomerDetailsResponseDTO(
        List<CopyCustomerDTO> customers
) { }
