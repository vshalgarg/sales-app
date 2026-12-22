package com.code.monks.csm.mapper;

import com.code.monks.csm.dto.purchase.PurchaseDetailResponse;
import com.code.monks.csm.dto.purchase.PurchaseImageDto;
import com.code.monks.csm.dto.purchase.SupplierPurchaseDetailDto;
import com.code.monks.csm.dto.response.BankDetailResponseDto;
import com.code.monks.csm.dto.response.CopyCustomerDTO;
import com.code.monks.csm.dto.response.CopySupplierDTO;
import com.code.monks.csm.dto.response.PurchaseHistoryResponseDto;
import com.code.monks.csm.entity.CustomerEntity;
import com.code.monks.csm.entity.PurchaseEntity;
import com.code.monks.csm.entity.PurchaseImageEntity;
import com.code.monks.csm.entity.SupplierEntity;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.List;

@Component
public class PurchaseMapper {

    public PurchaseDetailResponse toDetail(PurchaseEntity entity, String staffName) {

        if (entity == null) {
            return null;
        }

        List<PurchaseImageDto> images = new ArrayList<>();

        if (entity.getImages() != null) {

            for (PurchaseImageEntity image : entity.getImages()) {

                images.add(
                        PurchaseImageDto.builder()
                                .key(image.getObjectKey())
                                .url(image.getPublicUrl())
                                .fileName(image.getOriginalFileName())
                                .build()
                );
            }
        }

        SupplierPurchaseDetailDto supplier = null;

        if (entity.getSupplier() != null) {

            supplier = SupplierPurchaseDetailDto.builder()
                    .supplierId(entity.getSupplier().getId())
                    .supplierName(entity.getSupplier().getSupplierName())
                    .images(images)
                    .build();
        }

        return PurchaseDetailResponse.builder()
                .id(entity.getId())
                .date(entity.getDate())

                .staffId(entity.getStaffId())
                .staffName(staffName)

                .customerId(
                        entity.getCustomer() != null
                                ? entity.getCustomer().getId()
                                : null
                )

                .customerName(
                        entity.getCustomer() != null
                                ? entity.getCustomer().getCustomerName()
                                : null
                )

                .remarks(entity.getRemarks())

                .supplier(supplier)

                .build();
    }

    public PurchaseHistoryResponseDto toSearch(PurchaseEntity entity, String staffName) {

        return PurchaseHistoryResponseDto.builder()
                .id(entity.getId())
                .date(entity.getDate())
                .staffName(staffName)
                .supplierName(
                        entity.getSupplier() != null
                                ? entity.getSupplier().getSupplierName()
                                : null
                )
                .customerName(
                        entity.getCustomer() != null
                                ? entity.getCustomer().getCustomerName()
                                : null
                )
                .customerCity(
                        entity.getCustomer() != null
                                ? entity.getCustomer().getCity()
                                : null
                )
                .supplierCity(
                        entity.getSupplier() != null
                                ? entity.getSupplier().getCity()
                                : null
                )
                .customerId(entity.getCustomer().getId())
                .supplierId(entity.getSupplier().getId())
                .remarks(entity.getRemarks())
                .build();
    }

    public CopySupplierDTO toSupplierCopyDto(
            SupplierEntity supplier
    ) {
        List<BankDetailResponseDto> bankDetails = supplier.getBankDetails() == null ? List.of() : supplier.getBankDetails() .stream() .map(bank -> new BankDetailResponseDto(
                bank.getId(),
                bank.getBankName(),
                bank.getIfscCode(),
                bank.getBranchName(),
                bank.getAccountName(),
                bank.getAccountNumber()
        )) .toList();
        return new CopySupplierDTO(
                supplier.getSupplierName(),
                bankDetails
        );
    }

    public CopyCustomerDTO toCustomerCopyDto(
            CustomerEntity customer
    ) {
        List<BankDetailResponseDto> bankDetails = customer.getBankDetails() == null ? List.of() : customer.getBankDetails() .stream() .map(bank -> new BankDetailResponseDto(
                bank.getId(),
                bank.getBankName(),
                bank.getIfscCode(),
                bank.getBranchName(),
                bank.getAccountName(),
                bank.getAccountNumber()
        )) .toList();
        return new CopyCustomerDTO(
                customer.getCustomerName(),
                bankDetails
        );
    }
}