import 'package:flutter/material.dart';
import '../../core/constants/app_spacing.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:hisabio/provider/master_provider/permission_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../shared/widgets/app_bars/app_bar.dart';
import '../../../../enums/customer_mode.dart';
import '../../shared/dialogs/general_closing_popup.dart';
import '../../shared/services/scaffold_snackbar.dart';
import '../../../../reporting_widgets/reporting_card.dart';
import '../../../../reporting_widgets/reporting_filter_section.dart';
import '../../features/credits/models/credit.dart';
import '../../pagination/pagination_widget.dart';
import '../../provider/reporting_provider/credit_provider.dart';
import '../../provider/entries_provider/entries_section_provider.dart';
import '../../shared/widgets/cards/card_entrance_animation.dart';
import '../entry_screen/credit_entry.dart';

class CreditScreen extends StatefulWidget {
  const CreditScreen({super.key});

  @override
  State<CreditScreen> createState() => _CreditScreenState();
}

class _CreditScreenState extends State<CreditScreen> {
  final ScrollController _scrollController = ScrollController();

  final TextEditingController fromDateController = TextEditingController();

  final TextEditingController toDateController = TextEditingController();

  List<String> supplierItems = [];
  List<String> customerItems = [];

  String? selectedSupplier;
  String? selectedCustomer;

  bool isFilterApplied = false;

  bool _showGoToTop = false;

  bool isOpening = false;

  String _toApiDate(String date) {
    if (date.isEmpty) return date;

    final parsed = DateFormat("dd-MM-yyyy").parse(date);
    return DateFormat("yyyy-MM-dd").format(parsed);
  }

  @override
  void initState() {
    super.initState();

    final permissionProvider = context.read<PermissionProvider>();
    if (!permissionProvider.hasPermission('CREDIT_REPORT_VIEW')) return;

    final now = DateTime.now();
    final oneMonthAgo = DateTime(now.year, now.month - 1, now.day);

    final formatter = DateFormat("dd-MM-yyyy");

    final defaultFromDate = formatter.format(oneMonthAgo);
    final defaultToDate = formatter.format(now);

    fromDateController.clear();
    toDateController.clear();

    _scrollController.addListener(_scrollListener);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      final entriesProvider = context.read<EntriesProvider>();

      final creditProvider = context.read<CreditProvider>();

      creditProvider.setFromDate(_toApiDate(defaultFromDate));
      creditProvider.setToDate(_toApiDate(defaultToDate));

      await Future.wait([
        entriesProvider.fetchSuppliers(),
        entriesProvider.fetchCustomer(),
        creditProvider.refreshCredits(),
      ]);

      supplierItems = entriesProvider.entries
          .map((e) => e.supplierName ?? "")
          .where((e) => e.isNotEmpty)
          .toSet()
          .toList();

      customerItems = entriesProvider.customerEntries
          .map((e) => e.customerName ?? "")
          .where((e) => e.isNotEmpty)
          .toSet()
          .toList();

      if (mounted) {
        setState(() {});
      }
    });
  }

  void _scrollListener() {
    if (!_scrollController.hasClients) {
      return;
    }

    if (_scrollController.offset > 200) {
      if (!_showGoToTop) {
        setState(() {
          _showGoToTop = true;
        });
      }
    } else {
      if (_showGoToTop) {
        setState(() {
          _showGoToTop = false;
        });
      }
    }

    final provider = context.read<CreditProvider>();

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      provider.fetchNextPage();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    fromDateController.dispose();
    toDateController.dispose();
    super.dispose();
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

  Future<void> _applyFilters() async {
    final entriesProvider = context.read<EntriesProvider>();

    final creditProvider = context.read<CreditProvider>();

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
      creditProvider.setFromDate(_toApiDate(fromDateController.text));
    }

    if (toDateController.text.isNotEmpty) {
      creditProvider.setToDate(_toApiDate(toDateController.text));
    }

    creditProvider.setSupplierId(supplierId);

    creditProvider.setCustomerId(customerId);

    setState(() {
      isFilterApplied = true;
    });

    await creditProvider.refreshCredits();
  }

  Future<void> _clearFilters() async {
    final now = DateTime.now();
    final oneMonthAgo = DateTime(now.year, now.month - 1, now.day);

    final apiFormat = DateFormat('yyyy-MM-dd');

    final provider = context.read<CreditProvider>();

    // Clear the visible date fields and dropdowns.
    setState(() {
      fromDateController.clear();
      toDateController.clear();

      selectedSupplier = null;
      selectedCustomer = null;

      isFilterApplied = false;
    });

    // Keep the default one-month date range for the API.
    provider.setFromDate(apiFormat.format(oneMonthAgo));
    provider.setToDate(apiFormat.format(now));

    provider.setSupplierId(null);
    provider.setCustomerId(null);

    // Clear old records and fetch the default one-month records.
    provider.clear();
    await provider.fetchInitial();

    // Ensure the date fields remain blank.
    if (mounted) {
      setState(() {
        fromDateController.clear();
        toDateController.clear();
      });
    }
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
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
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                ),
              ),
              child: ReportingFilterSection(
                fromDateController: fromDateController,
                toDateController: toDateController,

                dropdowns: [
                  FilterDropdown(
                    label: "Supplier",
                    value: selectedSupplier,
                    items: supplierItems,
                    onChanged: (value) {
                      setBottomState(() {
                        selectedSupplier = value;
                      });
                    },
                  ),

                  FilterDropdown(
                    label: "Customer",
                    value: selectedCustomer,
                    items: customerItems,
                    onChanged: (value) {
                      setBottomState(() {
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
                      isError: true,
                    );
                    return;
                  }

                  Navigator.pop(context);

                  await _applyFilters();
                },
                onClear: () async {
                  // Close the bottom sheet
                  Navigator.of(context).pop();

                  // Clear filters and refresh the list
                  await _clearFilters();
                },
              ),
            )));
          },
        );
      },
    );
  }

  Future<void> _resetCreditsBeforeExit() async {
    final provider = context.read<CreditProvider>();

    final now = DateTime.now();
    final tenDaysAgo = now.subtract(const Duration(days: 10));
    final formatter = DateFormat("dd-MM-yyyy");

    final fromDate = formatter.format(tenDaysAgo);
    final toDate = formatter.format(now);

    selectedSupplier = null;
    selectedCustomer = null;
    selectedSupplier = null;
    selectedCustomer = null;
    isFilterApplied = false;

    fromDateController.text = fromDate;
    toDateController.text = toDate;

    provider.setFromDate(_toApiDate(fromDate));
    provider.setToDate(_toApiDate(toDate));
    provider.setSupplierId(null);
    provider.setCustomerId(null);

    provider.clear();
  }

  @override
  Widget build(BuildContext context) {
    final permissionProvider = context.watch<PermissionProvider>();

    final canViewReports = permissionProvider.hasPermission(
      'CREDIT_REPORT_VIEW',
    );

    final canCreate = permissionProvider.canCreate('CREDIT');

    final canUpdate = permissionProvider.hasPermission('CREDIT_REPORT_UPDATE');

    final canDelete = permissionProvider.hasPermission('CREDIT_REPORT_DELETE');

    if (!canViewReports && !canCreate) {
      return const Scaffold(
        body: Center(
          child: Text('You do not have permission to access Credits.'),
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

            await _resetCreditsBeforeExit();

            if (!context.mounted) return;

            Navigator.pop(context);
          },
          child: Scaffold(
            backgroundColor: AppColors.bodyFillColor,

            appBar: CustomAppBar(
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
              title: "Credits",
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

            floatingActionButton: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (_showGoToTop)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: FloatingActionButton.small(
                      heroTag: "top",
                      backgroundColor: AppColors.primaryPurple,
                      onPressed: () {
                        _scrollController.animateTo(
                          0,
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeInOut,
                        );
                      },
                      child: const Icon(
                        Icons.keyboard_arrow_up,
                        color: Colors.white,
                      ),
                    ),
                  ),

                if (canCreate)
                  FloatingActionButton(
                    heroTag: "add",
                    backgroundColor: AppColors.primaryPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                    onPressed: () async {
                      if (isOpening) return;

                      setState(() {
                        isOpening = true;
                      });

                      try {
                        final refresh = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CreditEntry(),
                          ),
                        );

                        if (refresh == true && mounted && canViewReports) {
                          final creditProvider = context.read<CreditProvider>();

                          await creditProvider.refreshCredits();

                          if (!mounted) return;
                        }
                      } finally {
                        if (mounted) {
                          setState(() {
                            isOpening = false;
                          });
                        }
                      }
                    },
                    child: isOpening
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(
                            Iconsax.add,
                            color: Colors.white,
                            size: 40,
                          ),
                  ),
              ],
            ),

            body: canViewReports
                ? Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenPadding,
                      vertical: AppSpacing.sm,
                    ),
                    child: Consumer<CreditProvider>(
                      builder: (context, provider, child) {
                        return PaginationWidget<Credit>(
                          pagination: provider.pagination,

                          items: provider.data.items,

                          loading: provider.loading,

                          fetchPage: (page) async {
                            await provider.fetchPage(page);
                          },

                          refresh: () => provider.refreshCredits(showLoader: false),

                          itemBuilder: (context, credit) {
                            return CardEntranceAnimation(
                              key: ValueKey('credits-card-${credit.id}'),
                              delay: Duration(
                                milliseconds:
                                    (provider.data.items
                                        .indexOf(credit)
                                        .clamp(0, 5)) *
                                    65,
                              ),
                              child: Padding(
                                padding: EdgeInsets.zero,
                                child: ReportingCard(
                                  leadingIcon: Iconsax.card,

                                  title: "Invoice :",

                                  value: credit.billNumber ?? "  NA  ",

                                  chips: [
                                    ReportChip(
                                      icon: Iconsax.calendar,
                                      text: credit.date ?? "",
                                    ),
                                  ],

                                  fields: [
                                    ReportField(
                                      icon: Iconsax.shop,
                                      label: "Supplier",
                                      value: credit.supplierName ?? "",
                                    ),
                                    ReportField(
                                      icon: Iconsax.user,
                                      label: "Customer",
                                      value: credit.customerName ?? "",
                                    ),
                                  ],

                                  amount: credit.receivedAmount.toString(),

                                  deleteWithAmount: true,

                                  onTap: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => CreditEntry(
                                          mode: FormMode.view,
                                          credit: credit,
                                        ),
                                      ),
                                    );
                                  },

                                  onEdit: canUpdate
                                      ? () async {
                                          await Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => CreditEntry(
                                                mode: FormMode.edit,
                                                credit: credit,
                                              ),
                                            ),
                                          );
                                          if (context.mounted) {
                                            await context
                                                .read<CreditProvider>()
                                                .refreshCredits();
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
                                                if (credit.billNumber != null &&
                                                    credit.billNumber!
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
                                                              "Are you sure you want to delete Credit :  ",
                                                        ),
                                                        TextSpan(
                                                          text:
                                                              credit.billNumber,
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
                                                    "Are you sure you want to delete this credit?",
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
                                                  .deleteCredit(
                                                    credit.id!.toInt(),
                                                  );

                                              if (!context.mounted) return;

                                              ScaffoldSnackBar.show(
                                                context,
                                                success
                                                    ? "Credit deleted successfully"
                                                    : "Failed to delete credit",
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
                      'You can create Credits, but cannot view Credit records.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
          ),
        );
      },
    );
  }
}
