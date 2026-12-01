import 'package:flutter/material.dart';
import '../../core/constants/app_spacing.dart';
import 'package:hisabio/core/constants/app_colors.dart';
import 'package:hisabio/shared/widgets/app_bars/app_bar.dart';
import 'package:hisabio/enums/customer_mode.dart';
import 'package:hisabio/shared/dialogs/general_closing_popup.dart';
import 'package:hisabio/shared/services/scaffold_snackbar.dart';
import 'package:hisabio/provider/reporting_provider/bill_provider.dart';
import 'package:hisabio/provider/master_provider/permission_provider.dart';
import 'package:hisabio/provider/entries_provider/entries_section_provider.dart';
import 'package:hisabio/reporting_widgets/reporting_card.dart';
import 'package:hisabio/reporting_widgets/reporting_filter_section.dart';
import 'package:hisabio/screens/entry_screen/entries_bill_entry.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../features/bills/models/bill.dart';
import '../../pagination/pagination_widget.dart';
import '../../shared/widgets/cards/card_entrance_animation.dart';

class Bills extends StatefulWidget {
  const Bills({super.key});

  @override
  State<Bills> createState() => _BillsState();
}

class _BillsState extends State<Bills> {
  final TextEditingController fromDateController = TextEditingController();

  final TextEditingController toDateController = TextEditingController();

  bool isFilterApplied = false;

  bool isOpening = false;

  String? selectedSupplier;

  String? selectedCustomer;

  int? selectedSupplierId;

  int? selectedCustomerId;

  List<String> supplierItems = [];

  List<String> customerItems = [];

  String _toApiDate(String date) {
    if (date.isEmpty) return date;

    final parsed = DateFormat("dd-MM-yyyy").parse(date);
    return DateFormat("yyyy-MM-dd").format(parsed);
  }

  void _showBottomSheetSnackBar(
      BuildContext context,
      String message, {
        bool isError = false,
      }) {
    final overlay = Overlay.of(context);

    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (context) => Positioned(
        left: 16,
        right: 16,
        bottom: 20,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            decoration: BoxDecoration(
              color: AppColors.containerFillColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.error_outline,
                  color: isError ? Colors.red : Colors.black,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    message,
                    style: TextStyle(
                      color: isError ? Colors.red : Colors.black,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    overlay.insert(entry);

    Future.delayed(const Duration(seconds: 3), () {
      entry.remove();
    });
  }

  @override
  void initState() {
    super.initState();

    final permissionProvider = context.read<PermissionProvider>();
    if (!permissionProvider.hasPermission('BILL_REPORT_VIEW')) return;

    final now = DateTime.now();
    final oneMonthAgo = DateTime(now.year, now.month - 1, now.day);

    final formatter = DateFormat("dd-MM-yyyy");

    final defaultFromDate = formatter.format(oneMonthAgo);
    final defaultToDate = formatter.format(now);

    fromDateController.clear();
    toDateController.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final billProvider = context.read<BillProvider>();

      billProvider.setFromDate(_toApiDate(defaultFromDate));
      billProvider.setToDate(_toApiDate(defaultToDate));

      billProvider.setSupplierId(null);
      billProvider.setCustomerId(null);
      final entriesProvider = context.read<EntriesProvider>();

      Future.wait([
        entriesProvider.fetchSuppliers(),
        entriesProvider.fetchCustomer(),
        billProvider.fetchInitialBills(),
      ]);
    });
  }

  @override
  void dispose() {
    fromDateController.dispose();
    toDateController.dispose();

    super.dispose();
  }

  Future<void> _showBillDetails(String billNumber) async {
    if (!mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EntriesBillEntry(mode: FormMode.view, id: billNumber),
      ),
    );
  }

  Future<void> _applyFilters() async {
    final entriesProvider = context.read<EntriesProvider>();

    final billProvider = context.read<BillProvider>();

    int? supplierId;
    int? customerId;

    if (selectedSupplier != null) {
      final supplier = entriesProvider.entries.firstWhere(
        (e) => e.supplierName == selectedSupplier,
      );

      supplierId = supplier.id?.toInt();
    }

    if (selectedCustomer != null) {
      final customer = entriesProvider.customerEntries.firstWhere(
        (e) => e.customerName == selectedCustomer,
      );

      customerId = customer.id?.toInt();
    }

    if (fromDateController.text.isNotEmpty) {
      billProvider.setFromDate(_toApiDate(fromDateController.text));
    }

    if (toDateController.text.isNotEmpty) {
      billProvider.setToDate(_toApiDate(toDateController.text));
    }

    billProvider.setSupplierId(supplierId);

    billProvider.setCustomerId(customerId);

    setState(() {
      isFilterApplied = true;
    });

    await billProvider.refresh();
  }

  Future<void> _clearFilters() async {
    final now = DateTime.now();
    final oneMonthAgo = DateTime(
      now.year,
      now.month - 1,
      now.day,
    );

    final formatter = DateFormat('dd-MM-yyyy');

    final defaultFromDate = formatter.format(oneMonthAgo);
    final defaultToDate = formatter.format(now);

    final billProvider = context.read<BillProvider>();

    setState(() {
      // Clear the visible date fields.
      fromDateController.clear();
      toDateController.clear();

      // Clear dropdown selections.
      selectedSupplier = null;
      selectedCustomer = null;
      selectedSupplierId = null;
      selectedCustomerId = null;

      isFilterApplied = false;
    });

    // Keep the default one-month range in the API filters.
    billProvider.setFromDate(_toApiDate(defaultFromDate));
    billProvider.setToDate(_toApiDate(defaultToDate));

    billProvider.setSupplierId(null);
    billProvider.setCustomerId(null);

    await billProvider.refresh();
  }

  void _showFilterBottomSheet() {
    final provider = context.read<EntriesProvider>();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setBottomState) {
            return SafeArea(
                top: false,
                child: FractionallySizedBox(
                    heightFactor: 0.65,
                    child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
              ),
              child: ReportingFilterSection(
                fromDateController: fromDateController,
                toDateController: toDateController,
                dropdowns: [
                  FilterDropdown(
                    label: "Supplier",
                    value: selectedSupplier,
                    items: provider.entries
                        .map((e) => e.supplierName ?? "")
                        .where((e) => e.isNotEmpty)
                        .toList(),
                    onChanged: (value) {
                      setBottomState(() {
                        selectedSupplier = value;
                      });

                      setState(() {
                        selectedSupplier = value;
                      });
                    },
                  ),
                  FilterDropdown(
                    label: "Customer",
                    value: selectedCustomer,
                    items: provider.customerEntries
                        .map((e) => e.customerName ?? "")
                        .where((e) => e.isNotEmpty)
                        .toList(),
                    onChanged: (value) {
                      setBottomState(() {
                        selectedCustomer = value;
                      });

                      setState(() {
                        selectedCustomer = value;
                      });
                    },
                  ),
                ],
                onApply: () async {
                  final hasFilter =
                      fromDateController.text.isNotEmpty ||
                      toDateController.text.isNotEmpty ||
                      selectedSupplier != null ||
                      selectedCustomer != null;

                  if (!hasFilter) {
                    _showBottomSheetSnackBar(
                      context,
                      "Please select at least one filter.",
                     isError:true,
                    );
                    return;
                  }

                  Navigator.pop(context);
                  await _applyFilters();
                },

                onClear: () async {
                  // Close the bottom sheet first
                  Navigator.pop(context);

                  // Clear selected filters and refresh the list
                  await _clearFilters();
                },
              ),
            )));
          },
        );
      },
    );
  }

  Future<void> _resetBillsBeforeExit() async {
    final provider = context.read<BillProvider>();

    final now = DateTime.now();
    final tenDaysAgo = now.subtract(const Duration(days: 10));
    final formatter = DateFormat("dd-MM-yyyy");

    final fromDate = formatter.format(tenDaysAgo);
    final toDate = formatter.format(now);

    selectedSupplier = null;
    selectedCustomer = null;
    selectedSupplierId = null;
    selectedCustomerId = null;
    isFilterApplied = false;

    fromDateController.clear();
    toDateController.clear();

    provider.setFromDate(_toApiDate(fromDate));
    provider.setToDate(_toApiDate(toDate));
    provider.setSupplierId(null);
    provider.setCustomerId(null);

    provider.clear();
  }

  @override
  Widget build(BuildContext context) {
    final permissionProvider = context.watch<PermissionProvider>();

    final canViewReports = permissionProvider.hasPermission('BILL_REPORT_VIEW');

    final canCreate = permissionProvider.canCreate('BILL');

    final canUpdate = permissionProvider.hasPermission('BILL_REPORT_UPDATE');

    final canDelete = permissionProvider.hasPermission('BILL_REPORT_DELETE');

    if (!canViewReports && !canCreate) {
      return const Scaffold(
        body: Center(
          child: Text('You do not have permission to access Bills.'),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) async {
            if (didPop) return;

            await _resetBillsBeforeExit();

            if (!context.mounted) return;

            Navigator.pop(context);
          },
          child: Scaffold(
            backgroundColor: AppColors.bodyFillColor,

            appBar: CustomAppBar(
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () async {
                  await _resetBillsBeforeExit();

                  if (!context.mounted) return;

                  Navigator.pop(context);
                },
              ),
              title: "Bills",
              textStyle: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 25,
              ),
              actions: [
                if (canViewReports)
                  IconButton(
                    icon: const Icon(
                      Icons.filter_alt_outlined,
                      color: Colors.white,
                    ),
                    onPressed: _showFilterBottomSheet,
                  ),
              ],
            ),

            floatingActionButton: canCreate
                ? FloatingActionButton(
                    backgroundColor: AppColors.primaryPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                    onPressed: isOpening
                        ? null
                        : () async {
                            final refresh = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const EntriesBillEntry(),
                              ),
                            );

                            if (!context.mounted) return;

                            if (refresh == true && canViewReports) {
                              final billProvider = context.read<BillProvider>();

                              await billProvider.refresh();

                              if (!context.mounted) return;

                              ScaffoldSnackBar.show(
                                context,
                                "Bill Saved Successfully",
                              );
                            }

                            setState(() {
                              isOpening = false;
                            });
                          },
                    child: isOpening
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(
                            Iconsax.add,
                            color: Colors.white,
                            size: 34,
                          ),
                  )
                : null,

            body: canViewReports
                ? Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenPadding,
                      vertical: AppSpacing.sm,
                    ),
                    child: Consumer<BillProvider>(
                      builder: (context, provider, child) {
                        return PaginationWidget<Bill>(
                          pagination: provider.pagination,

                          items: provider.data.items,

                          loading: provider.loading,

                          fetchPage: (page) async {
                            await provider.fetchPage(page);
                          },

                          refresh: () => provider.refreshBills(showLoader: false),

                          itemBuilder: (context, bill) {
                            return CardEntranceAnimation(
                              key: ValueKey('bills-card-${bill.id}'),
                              delay: Duration(
                                milliseconds:
                                    (provider.data.items
                                        .indexOf(bill)
                                        .clamp(0, 5)) *
                                    65,
                              ),
                              child: Padding(
                                padding: EdgeInsets.zero,
                                child: ReportingCard(
                                  leadingIcon: Iconsax.document,

                                  title: "Invoice :",

                                  value: bill.invoiceNo ?? "",

                                  chips: [
                                    ReportChip(
                                      icon: Iconsax.calendar,
                                      text: bill.date ?? "",
                                    ),
                                  ],

                                  fields: [
                                    ReportField(
                                      icon: Iconsax.shop,
                                      label: "Supplier",
                                      value: bill.supplierName ?? "",
                                    ),

                                    ReportField(
                                      icon: Iconsax.user,
                                      label: "Customer",
                                      value: bill.customerName ?? "",
                                    ),
                                  ],

                                  amount: bill.billAmount?.toString(),

                                  deleteWithAmount: true,

                                  onTap: () async {
                                    await _showBillDetails(
                                      bill.billNumber ?? "",
                                    );
                                  },

                                  onEdit: canUpdate
                                      ? () async {
                                          final refresh = await Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => EntriesBillEntry(
                                                mode: FormMode.edit,
                                                id: bill.billNumber,
                                              ),
                                            ),
                                          );

                                          if (!mounted) return;

                                          if (refresh == true) {
                                            await provider.refresh();
                                          }
                                        }
                                      : null,
                                  onDelete: canDelete
                                      ? () async {
                                          ExitConfirmationDialog.show(
                                            context,
                                            isDelete: true,
                                            body: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                if (bill.invoiceNo != null &&
                                                    bill.invoiceNo!
                                                        .trim()
                                                        .isNotEmpty)
                                                  RichText(
                                                    textAlign: TextAlign.center,
                                                    text: TextSpan(
                                                      style: const TextStyle(
                                                        fontSize: 16,
                                                        color: Colors.black,
                                                      ),
                                                      children: [
                                                        const TextSpan(
                                                          text:
                                                              "Are you sure you want to delete Bill :  ",
                                                        ),
                                                        TextSpan(
                                                          text: bill.invoiceNo,
                                                          style: const TextStyle(
                                                            color: AppColors
                                                                .orangeColor,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                        ),
                                                        const TextSpan(
                                                          text: "?",
                                                        ),
                                                      ],
                                                    ),
                                                  )
                                                else
                                                  const Text(
                                                    "Are you sure you want to delete this bill?",
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      color: Colors.black,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                            saveButtonText: "Delete",

                                            discardButtonText: "Cancel",

                                            onDiscard: () {
                                              Navigator.pop(context);
                                            },

                                            onSave: () async {
                                              Navigator.pop(context);
                                              final success = await provider
                                                  .deleteBill(
                                                    bill.billNumber ?? "",
                                                  );

                                              if (success) {
                                                await provider.refresh();
                                              }

                                              if (!context.mounted) return;

                                              ScaffoldSnackBar.show(
                                                context,
                                                success
                                                    ? "Bill deleted successfully"
                                                    : "Failed to delete bill",
                                              );
                                            },
                                          );
                                        }
                                      : null,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  )
                : const Center(
                    child: Text(
                      'You can create Bills, but cannot view Bill records.',
                      textAlign: TextAlign.center,
                    ),
                  ),
          ),
        );
      },
    );
  }
}
