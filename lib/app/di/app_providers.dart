
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_provider.dart';
import '../../core/network/api_service.dart';

// Services
import '../../features/auth/login.dart';
import '../../features/bills/services/bill_service.dart';
import '../../features/config/configuration_services.dart';
import '../../features/credits/services/credit_services.dart';
import '../../features/customers/customer_services.dart';
import '../../features/entries/services/entries_service.dart';
import '../../features/ledger/ledger_service.dart';
import '../../features/purchases/purchase_service.dart';
import '../../features/retail/retail_service.dart';
import '../../features/roles/role_service.dart';
import '../../features/staff/services/staff_service.dart';
import '../../features/supplier/services/supplier_service.dart';
import '../../features/transport/transport_service.dart';
import '../../features/users/services/user_service.dart';

// Providers
import '../../provider/login_provider.dart';
import '../../provider/master_provider/config_provider.dart';
import '../../provider/master_provider/permission_provider.dart';
import '../../provider/master_provider/role_provider.dart';
import '../../provider/master_provider/customer_provider.dart';
import '../../provider/master_provider/staff_provider.dart';
import '../../provider/master_provider/supplier_provider.dart';
import '../../provider/master_provider/transport_provider.dart';
import '../../provider/master_provider/user_provider.dart';
import '../../provider/reporting_provider/bill_provider.dart';
import '../../provider/reporting_provider/credit_provider.dart';
import '../../provider/reporting_provider/ledger_provider.dart';
import '../../provider/reporting_provider/purchase_provider.dart';
import '../../provider/reporting_provider/retail_provider.dart';
import '../../provider/entries_provider/entries_section_provider.dart';
import '../../provider/entries_provider/add_bill_item_calculation.dart';

class AppProviders {
  AppProviders._();

  static Widget create({
    required Widget child,
    required ApiProvider apiProvider,
    required ApiService apiService,
    required List<dynamic> savedPermissions,
  }) {
    return MultiProvider(
      providers: [
        // Core API dependencies
        Provider<ApiProvider>.value(
          value: apiProvider,
        ),
        Provider<ApiService>.value(
          value: apiService,
        ),

        // Feature services
        Provider<LoginService>(
          create: (context) => LoginService(
            context.read<ApiService>(),
          ),
        ),
        Provider<TransportService>(
          create: (context) => TransportService(
            context.read<ApiService>(),
          ),
        ),
        Provider<SupplierService>(
          create: (context) => SupplierService(
            context.read<ApiService>(),
          ),
        ),
        Provider<CustomerService>(
          create: (context) => CustomerService(
            context.read<ApiService>(),
          ),
        ),
        Provider<StaffService>(
          create: (context) => StaffService(
            context.read<ApiService>(),
          ),
        ),
        Provider<UserService>(
          create: (context) => UserService(
            context.read<ApiService>(),
          ),
        ),
        Provider<EntriesService>(
          create: (context) => EntriesService(
            context.read<ApiService>(),
          ),
        ),
        Provider<BillService>(
          create: (context) => BillService(
            context.read<ApiService>(),
          ),
        ),
        Provider<CreditService>(
          create: (context) => CreditService(
            context.read<ApiService>(),
          ),
        ),
        Provider<PurchaseService>(
          create: (context) => PurchaseService(
            context.read<ApiService>(),
          ),
        ),
        Provider<RetailService>(
          create: (context) => RetailService(
            context.read<ApiService>(),
          ),
        ),
        Provider<LedgerService>(
          create: (context) => LedgerService(
            context.read<ApiService>(),
          ),
        ),
        Provider<RoleService>(
          create: (context) => RoleService(
            context.read<ApiService>(),
          ),
        ),
        Provider<ConfigurationService>(
          create: (context) => ConfigurationService(
            context.read<ApiService>(),
          ),
        ),

        // Feature state providers
        ChangeNotifierProvider<LoginProvider>(
          create: (context) => LoginProvider(
            context.read<LoginService>(),
          ),
        ),
        ChangeNotifierProvider<TransportProvider>(
          create: (context) => TransportProvider(
            context.read<TransportService>(),
          ),
        ),
        ChangeNotifierProvider<SupplierProvider>(
          create: (context) => SupplierProvider(
            context.read<SupplierService>(),
          ),
        ),
        ChangeNotifierProvider<CustomerProvider>(
          create: (context) => CustomerProvider(
            context.read<CustomerService>(),
          ),
        ),
        ChangeNotifierProvider<StaffProvider>(
          create: (context) => StaffProvider(
            context.read<StaffService>(),
          ),
        ),
        ChangeNotifierProvider<UserProvider>(
          create: (context) => UserProvider(
            context.read<UserService>(),
          ),
        ),
        ChangeNotifierProvider<EntriesProvider>(
          create: (context) => EntriesProvider(
            context.read<EntriesService>(),
          ),
        ),
        ChangeNotifierProvider<BillItemProvider>(
          create: (_) => BillItemProvider(),
        ),
        ChangeNotifierProvider<BillProvider>(
          create: (context) => BillProvider(
            context.read<BillService>(),
          ),
        ),
        ChangeNotifierProvider<CreditProvider>(
          create: (context) => CreditProvider(
            context.read<CreditService>(),
          ),
        ),
        ChangeNotifierProvider<PurchaseProvider>(
          create: (context) => PurchaseProvider(
            context.read<PurchaseService>(),
          ),
        ),
        ChangeNotifierProvider<RetailProvider>(
          create: (context) => RetailProvider(
            context.read<RetailService>(),
          ),
        ),
        ChangeNotifierProvider<LedgerProvider>(
          create: (context) => LedgerProvider(
            context.read<LedgerService>(),
          ),
        ),
        ChangeNotifierProvider<PermissionProvider>(
          create: (_) => PermissionProvider()
            ..setPermissions(savedPermissions),
        ),
        ChangeNotifierProvider<RoleProvider>(
          create: (context) => RoleProvider(
            context.read<RoleService>(),
          ),
        ),
        ChangeNotifierProvider<ConfigProvider>(
          create: (context) => ConfigProvider(
            context.read<ConfigurationService>(),
          ),
        ),
      ],
      child: child,
    );
  }
}
