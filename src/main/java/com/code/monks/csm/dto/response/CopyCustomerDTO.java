package com.code.monks.csm.dto.response;

import java.util.List;

public record CopyCustomerDTO(
        String supplierName,
        List<BankDetailResponseDto> bankDetails)
{ }
