import 'package:flutter/material.dart';
import 'package:hisabio/model_classes/retailers/retail_details.dart';
import 'package:hisabio/shared/services/scaffold_snackbar.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../shared/widgets/app_bars/app_bar.dart';
import '../shared/widgets/dropdowns/custom_dropdown.dart';
import '../model_classes/retailers/add_deposit_model.dart';
import '../model_classes/retailers/retail_deposit_history_model.dart';
import '../shared/dialogs/general_closing_popup.dart';
import '../provider/entries_provider/entries_section_provider.dart';
import '../provider/master_provider/permission_provider.dart';
import '../provider/reporting_provider/retail_provider.dart';
import '../provider/master_provider/staff_provider.dart';

class EditRetailScreen extends StatefulWidget {
  final int retailId;

  const EditRetailScreen({super.key, required this.retailId});

  @override
  State<EditRetailScreen> createState() => _EditRetailScreenState();
}

class _EditRetailScreenState extends State<EditRetailScreen> {
  final retailerController = TextEditingController();
  final commissionController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final dateController = TextEditingController();

  final List<TextEditingController> depositAmountControllers = [];

  final List<TextEditingController> depositDateControllers = [];

  int? selectedCustomerId;
  int? selectedStaffId;

  bool showRetailInfo = true;

  bool showDeposits = false;

  bool showHistory = false;

  int? expandedSupplierIndex;

  bool initialized = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!context.mounted ||
          !context.read<PermissionProvider>().hasPermission(
            'RETAIL_REPORT_UPDATE',
          )) {
        if (mounted) setState(() => initialized = true);
        return;
      }
      final retailProvider = context.read<RetailProvider>();

      final entriesProvider = context.read<EntriesProvider>();

      final staffProvider = context.read<StaffProvider>();

      await Future.wait([
        retailProvider.fetchRetailDetails(widget.retailId, showLoader: false),
        retailProvider.fetchDepositHistory(widget.retailId, showLoader: false),
      ]);

      if (entriesProvider.customerEntries.isEmpty) {
        await entriesProvider.fetchCustomer();
      }

      if (staffProvider.data.items.isEmpty) {
        await staffProvider.refreshStaffs();
      }

      final retail = retailProvider.retailDetails;

      depositAmountControllers.clear();
      depositDateControllers.clear();

      if (retail != null) {
        retailerController.text = retail.name;

        dateController.text = DateFormat("dd-MM-yyyy").format(retail.date);

        selectedCustomerId = retail.referredByCustomerId;

        selectedStaffId = retail.staffId;
        commissionController.text = retail.commission ?? "";
        for (int i = 0; i < retail.suppliers.length; i++) {
          depositAmountControllers.add(TextEditingController());

          depositDateControllers.add(TextEditingController());
        }
      }

      if (mounted) {
        setState(() {
          initialized = true;
        });
      }
    });
  }

  @override
  void dispose() {
    retailerController.dispose();
    _scrollController.dispose();
    dateController.dispose();
    commissionController.dispose();
    for (final c in depositAmountControllers) {
      c.dispose();
    }

    for (final c in depositDateControllers) {
      c.dispose();
    }

    super.dispose();
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      dateController.text = DateFormat("dd-MM-yyyy").format(picked);
    }
  }

  Widget sectionHeader({
    required String title,
    required bool expanded,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.primaryPurple,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),
            Icon(
              expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }

  Widget buildField({
    required String label,
    required Widget child,
    bool addPadding = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 18),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(5),
            ),
            child: child,
          ),
        ],
      ),
    );
  }

  Widget buildRetailInformation(
    RetailDetails retail,
    RetailProvider retailProvider,
    EntriesProvider entriesProvider,
    StaffProvider staffProvider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        sectionHeader(
          title: "Retail Information",
          expanded: showRetailInfo,
          onTap: () {
            setState(() {
              showRetailInfo = !showRetailInfo;

              if (showRetailInfo) {}
            });
          },
        ),

        if (showRetailInfo) ...[
          const SizedBox(height: 10),
          buildField(
            label: "Retailer ",
            child: TextFormField(
              controller: retailerController,
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 16,
                ),
              ),
            ),
          ),

          buildField(
            label: "Date",
            child: TextFormField(
              controller: dateController,
              readOnly: true,
              onTap: pickDate,
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 16,
                ),
                suffixIcon: Icon(Iconsax.calendar),
              ),
            ),
          ),

          buildField(
            label: "Referred By",
            child: CustomDropdown(
              hintText: "Referred By",
              items: entriesProvider.customerEntries
                  .map(
                    (e) => (e.customerName ?? '')
                        .replaceAll('\n', '')
                        .replaceAll('\r', '')
                        .trim(),
                  )
                  .toList(),

              initialValue:
                  entriesProvider.customerEntries
                      .where((e) => e.id == selectedCustomerId)
                      .isNotEmpty
                  ? entriesProvider.customerEntries
                        .firstWhere((e) => e.id == selectedCustomerId)
                        .customerName
                  : null,

              onChanged: (value) {
                if (value == null || value.isEmpty) {
                  setState(() {
                    selectedCustomerId = null;
                  });
                  return;
                }

                final customer = entriesProvider.customerEntries.firstWhere(
                  (e) => e.customerName == value,
                );

                setState(() {
                  selectedCustomerId = customer.id?.toInt();
                });
              },
            ),
          ),

          buildField(
            label: "Staff",

            child: CustomDropdown(
              hintText: "Staff",
              items: staffProvider.data.items
                  .map((e) => e.staffName ?? "")
                  .toList(),
              initialValue:
                  staffProvider.data.items
                      .where((e) => e.id == selectedStaffId)
                      .isNotEmpty
                  ? staffProvider.data.items
                        .firstWhere((e) => e.id == selectedStaffId)
                        .staffName
                  : null,
              onChanged: (value) {
                final staff = staffProvider.data.items.firstWhere(
                  (e) => e.staffName == value,
                );

                setState(() {
                  selectedStaffId = staff.id;
                });
              },
            ),
          ),
          buildField(
            label: "Commission",
            child: TextFormField(
              controller: commissionController,
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: "Enter commission",
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 16,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryPurple,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            onPressed: () async {
              if (!context.read<PermissionProvider>().hasPermission(
                'RETAIL_REPORT_UPDATE',
              )) {
                return;
              }
              final displayDate = dateController.text.trim();

              final parsedDate = DateFormat('dd-MM-yyyy').parse(displayDate);

              final apiDate = DateFormat('yyyy-MM-dd').format(parsedDate);
              final success = await retailProvider.updateRetail(
                retailId: retail.id,
                body: {
                  "name": retailerController.text,
                  "date": apiDate,
                  "referredByCustomerId": selectedCustomerId,
                  "staffId": selectedStaffId,
                  "commission": commissionController.text.trim().isEmpty
                      ? null
                      : commissionController.text.trim(),
                },
              );

              if (success && mounted) {
                await retailProvider.fetchRetailDetails(widget.retailId);

                ScaffoldSnackBar.show(context, "Retail Saved Successfully");
              }
            },
            child: const Text(
              "SAVE INFORMATION",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
        SizedBox(height: 10),
      ],
    );
  }

  Widget buildDepositSection(RetailDetails retail) {
    while (depositAmountControllers.length < retail.suppliers.length) {
      depositAmountControllers.add(TextEditingController());
      depositDateControllers.add(TextEditingController());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        sectionHeader(
          title: "Add Deposits",
          expanded: showDeposits,
          onTap: () {
            setState(() {
              showDeposits = !showDeposits;
            });
          },
        ),

        if (showDeposits) ...[
          ...List.generate(retail.suppliers.length, (index) {
            final supplier = retail.suppliers[index];

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                Text(
                  "Supplier${index + 1}",
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                TextFormField(
                  initialValue: supplier.supplierName,
                  enabled: false,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: "Supplier",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 5),
                Text(
                  "Balance",
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                TextFormField(
                  initialValue: supplier.balanceAmount.toString(),
                  enabled: false,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: "Balance",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 5),
                Text(
                  "Date",
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                TextFormField(
                  controller: depositDateControllers[index],
                  readOnly: true,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: "Date",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: BorderSide.none,
                    ),
                    suffixIcon: Icon(Iconsax.calendar),
                  ),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2024),
                      lastDate: DateTime.now(),
                    );

                    if (picked != null) {
                      depositDateControllers[index].text = DateFormat(
                        "dd-MM-yyyy",
                      ).format(picked);
                    }
                  },
                ),

                const SizedBox(height: 5),
                Text(
                  "Amount",
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                TextFormField(
                  controller: depositAmountControllers[index],
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: "Amount",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                if (index != retail.suppliers.length - 1) ...[
                  const Divider(color: Colors.white54, thickness: 1),
                  const SizedBox(height: 20),
                ],
              ],
            );
          }),
          SizedBox(height: 0),
          Consumer<RetailProvider>(
            builder: (context, provider, child) {
              return ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryPurple,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                onPressed: provider.depositLoading
                    ? null
                    : () async {
                        if (!context.read<PermissionProvider>().hasPermission(
                          'RETAIL_REPORT_UPDATE',
                        )) {
                          return;
                        }
                        final latestRetail = provider.retailDetails;

                        if (latestRetail == null) {
                          ScaffoldSnackBar.show(
                            context,
                            "Retail details not available",
                          );
                          return;
                        }

                        final List<DepositItem> items = [];

                        for (
                          int i = 0;
                          i < latestRetail.suppliers.length;
                          i++
                        ) {
                          final amount = depositAmountControllers[i].text
                              .trim();
                          final displayDate = depositDateControllers[i].text
                              .trim();

                          if (amount.isEmpty || displayDate.isEmpty) {
                            continue;
                          }

                          final parsedDate = DateFormat(
                            'dd-MM-yyyy',
                          ).parse(displayDate);

                          final apiDate = DateFormat(
                            'yyyy-MM-dd',
                          ).format(parsedDate);

                          debugPrint(
                            "SUPPLIER ${i + 1}: "
                            "retailSupplierId=${latestRetail.suppliers[i].retailSupplierId}, "
                            "displayDate=$displayDate, "
                            "apiDate=$apiDate, "
                            "amount=$amount",
                          );

                          items.add(
                            DepositItem(
                              retailSupplierId:
                                  latestRetail.suppliers[i].retailSupplierId,
                              depositDate: apiDate,
                              amount: int.parse(amount),
                            ),
                          );
                        }

                        if (items.isEmpty) {
                          ScaffoldSnackBar.show(
                            context,
                            "Please enter at least one deposit and select date",
                          );
                          return;
                        }

                        final result = await provider.addDeposit(
                          AddDepositModel(deposits: items),
                        );

                        if (result["success"]) {
                          if (!mounted) return;

                          for (final controller in depositAmountControllers) {
                            controller.clear();
                          }

                          for (final controller in depositDateControllers) {
                            controller.clear();
                          }

                          setState(() {});

                          ScaffoldSnackBar.show(context, result["message"]);
                        }
                      },
                child: provider.depositLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "SAVE DEPOSITS",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              );
            },
          ),
        ],
        SizedBox(height: 10),
      ],
    );
  }

  Widget buildHistorySection(RetailProvider provider, RetailDetails retail) {
    return Column(
      children: [
        sectionHeader(
          title: "History",
          expanded: showHistory,
          onTap: () async {
            setState(() {
              showHistory = !showHistory;
            });

            if (showHistory) {
              await provider.fetchDepositHistory(widget.retailId);

              if (!mounted) return;

              setState(() {});

              await Future.delayed(const Duration(milliseconds: 100));

              if (_scrollController.hasClients) {
                _scrollController.animateTo(
                  _scrollController.position.maxScrollExtent,
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeInOut,
                );
              }
            }
          },
        ),

        if (showHistory) ...[
          const SizedBox(height: 15),

          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: retail.suppliers.length,
            itemBuilder: (context, index) {
              final supplier = retail.suppliers[index];

              RetailDepositHistoryModel? history;

              for (final item in provider.depositHistory) {
                if (item.retailSupplierId == supplier.retailSupplierId) {
                  history = item;
                  break;
                }
              }

              return buildHistoryCard(
                supplier: supplier,
                history: history,
                retailDate: retail.date,
                staffName: retail.staffName,
                customerName: retail.customerName ?? "-",
                index: index,
              );
            },
          ),
        ],
      ],
    );
  }

  Widget buildHistoryCard({
    required RetailSupplier supplier,
    required dynamic history,
    required DateTime retailDate,
    required String? staffName,
    required String customerName,
    required int index,
  }) {
    final bool expanded = expandedSupplierIndex == index;
    final num depositedAmount = supplier.depositAmount ?? 0;

    final num remainingAmount = supplier.balanceAmount ?? 0;
    return Card(
      color: Colors.white,
      elevation: 2,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xffF2EDFF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.storefront_outlined,
                    color: AppColors.primaryPurple,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        supplier.supplierName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          height: 2,
                        ),
                      ),
                    ],
                  ),
                ),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xffFFF2E8),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        DateFormat("dd-MM-yyyy").format(retailDate),
                        style: const TextStyle(
                          color: Colors.deepOrange,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 10),
            Divider(color: Colors.grey.shade300, thickness: 1, height: 2),
            const SizedBox(height: 10),

            Padding(
              padding: const EdgeInsets.only(bottom: 1),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _summaryCard(
                      icon: Icons.account_balance_wallet_outlined,
                      title: "Total",
                      value: "₹${supplier.totalAmount}",
                      color: Color(0xff3B5BDB),
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 30,
                    color: const Color(0xffE5E7EB),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: _summaryCard(
                      icon: Icons.arrow_downward,
                      title: "Deposited",
                      value: "₹$depositedAmount",
                      color: const Color(0xff3B5BDB),
                    ),
                  ),

                  Container(
                    width: 1,
                    height: 30,
                    color: const Color(0xffE5E7EB),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: _summaryCard(
                      icon: Icons.arrow_upward,
                      title: "Remaining",
                      value: "₹$remainingAmount",
                      color: const Color(0xff2E9E57),
                    ),
                  ),

                  InkWell(
                    onTap: () async {
                      setState(() {
                        expandedSupplierIndex = expanded ? null : index;
                      });
                      if (!expanded) {
                        await Future.delayed(const Duration(milliseconds: 100));

                        if (!_scrollController.hasClients) return;

                        _scrollController.animateTo(
                          (_scrollController.offset + 120).clamp(
                            0.0,
                            _scrollController.position.maxScrollExtent,
                          ),
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Icon(
                        expanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: AppColors.primaryPurple,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            AnimatedCrossFade(
              duration: const Duration(milliseconds: 300),
              crossFadeState: expanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              firstChild: const SizedBox.shrink(),
              secondChild: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Text(
                    "Deposits (${history?.deposits.length ?? 0})",
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  if (history == null || history.deposits.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Center(
                        child: Text(
                          "No Deposit History",
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ),
                    ),
                  if (history != null && history.deposits.isNotEmpty)
                    ...List.generate(history.deposits.length, (i) {
                      final deposit = history.deposits[i];
                      return Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_month_outlined,
                                  size: 16,
                                  color: AppColors.primaryPurple,
                                ),

                                const SizedBox(width: 8),

                                SizedBox(
                                  width: 130,
                                  child: Text(
                                    deposit.date.isEmpty
                                        ? "-"
                                        : DateFormat("dd-MM-yyyy").format(
                                            DateTime.parse(deposit.date),
                                          ),
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),

                                Text(
                                  "₹${deposit.amount}",
                                  style: const TextStyle(
                                    color: Colors.indigo,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(width: 25),
                              ],
                            ),
                          ),
                          SizedBox(height: 3),
                          if (i < history.deposits.length - 1)
                            const DashedDivider(),
                          SizedBox(height: 2),
                        ],
                      );
                    }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 25,
          height: 25,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 0.8),
          ),
          child: Icon(icon, color: color, size: 16),
        ),

        const SizedBox(width: 8),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: Color(0xff6B7280),
                  height: 1,
                ),
              ),
              const SizedBox(height: 3),

              Text(
                value,
                maxLines: 1,
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final canUpdate = context.watch<PermissionProvider>().hasPermission(
      'RETAIL_REPORT_UPDATE',
    );
    if (!canUpdate) {
      return const Scaffold(
        body: Center(
          child: Text('You do not have permission to edit Retail records.'),
        ),
      );
    }

    final retailProvider = context.watch<RetailProvider>();
    final entriesProvider = context.read<EntriesProvider>();
    final staffProvider = context.read<StaffProvider>();

    if (retailProvider.detailsLoading || !initialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final retail = retailProvider.retailDetails;

    // Retail details failed to load / retailer does not exist.
    if (retail == null) {
      return Scaffold(
        backgroundColor: AppColors.bodyFillColor,
        appBar: CustomAppBar(
          title: "Edit Retail",
          textStyle: const TextStyle(
            color: Colors.white,
            fontSize: 25,
            fontWeight: FontWeight.w600,
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                ExitConfirmationDialog.show(
                  context,
                  saveButtonText: "Stay",
                  discardButtonText: "Leave",
                  onSave: () async {
                    Navigator.pop(context);
                  },
                  onDiscard: () {
                    Navigator.pop(context);
                    Navigator.pop(context, false);
                  },
                );
              },
            ),
          ],
        ),
        body: const SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                "Retailer not found",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
          ),
        ),
      );
    }

    // Retail details successfully loaded.
    return Scaffold(
      backgroundColor: AppColors.bodyFillColor,
      appBar: CustomAppBar(
        title: "Edit Retail",
        textStyle: const TextStyle(
          color: Colors.white,
          fontSize: 25,
          fontWeight: FontWeight.w600,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              ExitConfirmationDialog.show(
                context,
                saveButtonText: "Stay",
                discardButtonText: "Leave",
                onSave: () async {
                  Navigator.pop(context);
                },
                onDiscard: () {
                  Navigator.pop(context);
                  Navigator.pop(context, false);
                },
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              buildRetailInformation(
                retail,
                retailProvider,
                entriesProvider,
                staffProvider,
              ),

              const SizedBox(height: 5),

              buildDepositSection(retail),

              const SizedBox(height: 5),

              buildHistorySection(retailProvider, retail),
            ],
          ),
        ),
      ),
    );
  }
}

class DashedDivider extends StatelessWidget {
  final double height; // Thickness of the line
  final double dashWidth; // Length of each individual dash
  final double dashGap; // Empty space between dashes
  final Color color; // Color of the line

  const DashedDivider({
    super.key,
    this.height = 1.5,
    this.dashWidth = 8.0, // Longer width creates the dash effect
    this.dashGap = 4.0,
    this.color = Colors.grey,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final boxWidth = constraints.constrainWidth();
        final dashCount = (boxWidth / (dashWidth + dashGap)).floor();
        return Flex(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          direction: Axis.horizontal,
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: height,
              child: DecoratedBox(decoration: BoxDecoration(color: color)),
            );
          }),
        );
      },
    );
  }
}
