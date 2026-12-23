import useResponsive from "@/hooks/useResponsive";
import PurchaseView from "./components/PurchaseView";
import {
  getPurchaseDetailsById,
  getSupplierDataByCustomer,
  getCustomerDataBySupplier,
} from "@/services/PurchaseService";
import { IconButton, Tooltip, CircularProgress } from "@mui/material";
import CopyAllIcon from '@mui/icons-material/CopyAll';
import ContentCopyIcon from "@mui/icons-material/ContentCopy";
import { getSuppliersFormattedText, getCustomersFormattedText,getAllSuppliersFormattedText} from "@/utils/copyFormatter";
import CopyDetailsModal from "@/components/CopyDetailsModal";
import DataTable from "@/components/DataTable";
import dayjs from "dayjs";
import { useState } from "react";
import { useSnackbar } from "@/contexts/SnackbarContext";
import NameWithTooltip from "@/components/NameWithTooltip";
import { useAuth } from "@/contexts/AuthContext";
const PurchaseHistory = ({
  data,
  loading,
  page,
  totalItems,
  filterObject,
  rowsPerPage,
  onPageChange,
  onEdit,
  onDelete,
  emptyMessage,
}) => {
  const { isMobile } = useResponsive();
  const { can } = useAuth();
  const canEditPurchase = can("PURCHASE_REPORT_UPDATE");
  const canDeletePurchase= can("PURCHASE_REPORT_DELETE");
  const tableHeaderRowSx = {
    backgroundColor: "#f3f0ff",
  };
  const tableHeaderCellSx = {
    color: "#203A8F",
    fontWeight: 600,
    backgroundColor: "inherit",
    whiteSpace: "nowrap",
  };
  const [viewData, setViewData] = useState(null);
  const [copyData, setCopyData] = useState(null);
  const [copyLoadingId, setCopyLoadingId] = useState(null);
  const { showSnackbar } = useSnackbar();
  const [copyTitle, setCopyTitle] = useState("");
  const handleCopyClick = async (row) => {
    try {
      setCopyLoadingId(row.id);

      const result = await getSupplierDataByCustomer({
        fromDate:row.date,
        toDate: row.date,
        customerId: row.customerId,
      });
     setCopyTitle("Supplier Details");
     setCopyData(getSuppliersFormattedText(result));
    } catch {
      showSnackbar("Failed to load copy data", "error");
    } finally {
      setCopyLoadingId(null);
    }
  };
 
  const handleSupplierCopyClick = async (row) => {
    try {
      setCopyLoadingId(row.id);
      const result = await getCustomerDataBySupplier({
      supplierId: row.supplierId,
      fromDate: filterObject?.fromDate,
      toDate: filterObject?.toDate,
    });
    const formattedText = getCustomersFormattedText(
      result,
      row.supplierName
    );
    if (!formattedText.text) {
      showSnackbar("No customer data found", "info");
      return;
    }
    setCopyTitle("Customer Details");
    setCopyData(formattedText);
    } catch (error) {
      showSnackbar(error.message || "Failed to load copy data", "error");
    } finally {
      setCopyLoadingId(null);
    }
  };

   const handleCustomerCopyClick = async (row) => {
    try {
      setCopyLoadingId(row.id);
      const result = await getSupplierDataByCustomer({
        fromDate:filterObject?.fromDate,
        toDate: filterObject?.toDate,
        customerId: row.customerId,
      });
      const formattedText = getAllSuppliersFormattedText(
        result,
        row.customerName
      )
      if (!formattedText.text) {
      showSnackbar("No Supplier data found", "info");
      return;
    }
     setCopyTitle("Supplier Details");
     setCopyData(formattedText);
    } catch {
      showSnackbar("Failed to load copy data", "error");
    } finally {
      setCopyLoadingId(null);
    }
  };
  const handleView = async (row) => {
    try {
      const detail = await getPurchaseDetailsById(row.id);

      setViewData(detail);
    } catch {
      showSnackbar("Failed to load purchase details", "error");
    }
  };

  const handleCloseView = () => {
    setViewData(null);
  };

  const columns = {
    desktop: [
      {
        key: "date",
        label: "Date",
        width: "10%",
        render: (r) => (r.date ? dayjs(r.date).format("DD-MM-YYYY") : "-"),
      },

      { key: "staffName", width: "20%", label: "Staff" },

      {
        key: "supplierName",
        label: "Supplier",
        width: "22%",
        render: (r) => {
        return (
        <div className="flex items-center gap-1 min-w-0">
          <NameWithTooltip name={r.supplierName} city={r.supplierCity}/>
          {/* <Tooltip title="Copy customer data">
          <CopyAllIcon
            size="small"
            onClick={(e) => {
              e.stopPropagation();
              handleSupplierCopyClick(r);
            }}
            sx={{padding:"4px" }}
          >
          <ContentCopyIcon sx={{ fontSize: 14 }} />
          </CopyAllIcon>
        </Tooltip> */}
        <Tooltip title="Copy customer data">
          <IconButton
            size="small"
            onClick={(e) => {
            e.stopPropagation();
            handleSupplierCopyClick(r);
            }}
            disabled={copyLoadingId === r.id}
          >
          {copyLoadingId === r.id ? (
            <CircularProgress size={14} />
           ) : (
            <CopyAllIcon sx={{ fontSize: 16 }} />
           )}
          </IconButton>
        </Tooltip>
        </div>
         );
         },
      },
      {
        key: "customerName",
        label: "Customer",
        width: "18%",
        render: (r) => (
          <div className="flex items-center gap-1 min-w-0">
            <NameWithTooltip name={r.customerName} city={r.customerCity} />

            {r.customerId && (
              <Tooltip title="Copy supplier data">
                <span>
                  <IconButton
                    size="small"
                    onClick={(e) => {
                      e.stopPropagation();
                      handleCopyClick(r);
                    }}
                    disabled={copyLoadingId === r.id}
                  >
                    {copyLoadingId === r.id ? (
                      <CircularProgress size={14} />
                    ) : (
                      <ContentCopyIcon sx={{ fontSize: 14 }} />
                    )}
                  </IconButton>
                  <IconButton
                    size="small"
                    onClick={(e) => {
                    e.stopPropagation();
                    handleCustomerCopyClick(r);
                    }}
                    disabled={copyLoadingId === r.id}
                  >
                  {copyLoadingId === r.id ? (
                  <CircularProgress size={14} />
                  ) : (
                  <CopyAllIcon sx={{ fontSize: 16 }} />
                  )}
                  </IconButton>
                </span>
              </Tooltip>
            )}
          </div>
        ),
      },

      {
        key: "remarks",
        label: "Remarks",
        width: "16%",
        render: (r) => (r.remarks != null ? r.remarks : "-"),
      },
    ],

    mobile: [
      {
        key: "date",
        label: "Date",
        render: (r) => (r.date ? dayjs(r.date).format("DD-MM-YYYY") : "-"),
      },
      {
        key: "supplierName",
        label: "Supplier",
        render: (r) => (
          <NameWithTooltip name={r.supplierName} city={r.supplierCity} />
        ),
      },
    ],
  };

  return (
    <>
      <DataTable
        columns={isMobile ? columns.mobile : columns.desktop}
        data={data}
        loading={loading}
        page={page}
        totalCount={totalItems}
        rowsPerPage={rowsPerPage}
        onPageChange={onPageChange}
        actions
        onEdit={canEditPurchase ? onEdit : undefined}
        onDelete={canDeletePurchase? onDelete: undefined}
        onView={handleView}
        emptyMessage={emptyMessage}
        headerRowSx={tableHeaderRowSx}
        headerCellSx={tableHeaderCellSx}
        actionsHeaderSx={tableHeaderCellSx}
      />

      {/* View Modal */}
      {viewData && (
        <PurchaseView
          open={!!viewData}
          data={viewData}
          onClose={handleCloseView}
        />
      )}
{copyData && (
  <CopyDetailsModal
    open={!!copyData}
    title={copyTitle}
    formattedText={copyData}
    showSelection={false}
    onClose={() => setCopyData(null)}
  />
)}
    </>
  );
};

export default PurchaseHistory;
