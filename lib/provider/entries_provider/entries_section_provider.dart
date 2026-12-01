import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../model_classes/Transport/transport.dart';
import '../../core/network/models/api_response.dart';
import '../../features/supplier/model/add_newsupplier.dart';
import '../../features/entries/models/entries_customer_model.dart';
import '../../features/entries/models/entries_supplier.dart';
import '../../features/staff/models/get_staff_entry.dart';
import '../../features/entries/services/entries_service.dart';

class EntriesProvider extends ChangeNotifier {
  final EntriesService _service;

  EntriesProvider(this._service);

  List<EntriesModel> _entries = [];

  List<EntriesCustomerModel> _customerEntries = [];

  List<Transport> _transport = [];

  List<GetStaffEntry> _staffEntries = [];

  ApiResponse? _creditDetails;

  bool _loading = false;

  String? _error;

  bool _disposed = false;

  List<EntriesModel> get entries => _entries;

  List<EntriesCustomerModel> get customerEntries => _customerEntries;

  List<Transport> get transportDetails => _transport;

  List<GetStaffEntry> get staffList => _staffEntries;

  ApiResponse? get creditDetails => _creditDetails;

  bool get isLoading => _loading;

  String? get error => _error;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  Future<void> fetchSuppliers({
    bool forceRefresh = false,
    bool showLoader = true,
  }) async {
    if (!forceRefresh && _entries.isNotEmpty) return;

    final result = await _service.fetchSuppliers(showLoader: showLoader);

    if (result.isSuccess && result.data != null) {
      _entries = result.data!;
      _error = null;
    } else {
      _error = result.errorMessage;
    }

    safeNotify();
  }

  Future<void> fetchCustomer({
    bool forceRefresh = false,
    bool showLoader = true,
  }) async {
    if (!forceRefresh && _customerEntries.isNotEmpty) return;

    final result = await _service.fetchCustomers(showLoader: showLoader);

    if (result.isSuccess && result.data != null) {
      _customerEntries = result.data!;
      _error = null;
    } else {
      _error = result.errorMessage;
    }

    safeNotify();
  }

  Future<void> fetchTransport() async {
    final result = await _service.fetchTransports();

    if (result.isSuccess && result.data != null) {
      _transport = result.data!;
      _error = null;
    } else {
      _error = result.errorMessage;
    }

    safeNotify();
  }

  Future<void> fetchStaff() async {
    final result = await _service.fetchStaff();

    if (result.isSuccess && result.data != null) {
      _staffEntries = result.data!;
      _error = null;
    } else {
      _error = result.errorMessage;
    }

    safeNotify();
  }

  Future<bool> addSupplier(Map<String, dynamic> body) async {
    _loading = true;
    _error = null;
    safeNotify();

    try {
      final result = await _service.addSupplier(body: body);

      if (result.isSuccess) {
        await fetchSuppliers();
        return true;
      }

      _error = result.errorMessage;
      return false;
    } finally {
      _loading = false;
      safeNotify();
    }
  }

  Future<AddNewSupplier?> addCreditEntry(Map<String, dynamic> body) async {
    _loading = true;
    _error = null;
    safeNotify();

    try {
      final result = await _service.addCreditEntry(body: body);

      if (result.isSuccess) {
        return result.data;
      }

      _error = result.errorMessage;
      return null;
    } finally {
      _loading = false;
      safeNotify();
    }
  }

  Future<bool> addRetailEntry(Map<String, dynamic> body) async {
    _loading = true;
    _error = null;
    safeNotify();

    try {
      final result = await _service.addRetailEntry(body: body);

      if (result.isSuccess) {
        return true;
      }

      _error = result.errorMessage;
      return false;
    } finally {
      _loading = false;
      safeNotify();
    }
  }

  void clear() {
    _error = null;
    safeNotify();
  }

  Future<bool> saveBill({
    required Map<String, dynamic> payload,
    required List<File> images,
  }) async {
    _loading = true;
    _error = null;
    safeNotify();

    try {
      final result = await _service.addBill(payload: payload, images: images);

      if (result.isSuccess) {
        return true;
      }

      _error = result.errorMessage;
      return false;
    } finally {
      _loading = false;
      safeNotify();
    }
  }

  Future<bool> updateBillEntry({
    required int id,
    required Map<String, dynamic> payload,
    required List<File> images,
  }) async {
    _loading = true;
    _error = null;
    safeNotify();

    try {
      debugPrint("========== UPDATE BILL ==========");
      debugPrint("Payload supplierId: ${payload["supplierId"]}");
      final result = await _service.updateBill(
        id: id,
        payload: payload,
        images: images,
      );

      if (result.isSuccess) {
        return true;
      }

      _error = result.errorMessage;
      return false;
    } finally {
      _loading = false;
      safeNotify();
    }
  }

  Future<bool> savePurchase({
    required Map<String, dynamic> payload,
    required List<List<PlatformFile>> uploadedFiles,
    required List<EntriesModel?> selectedSuppliers,
  }) async {
    _loading = true;
    _error = null;
    safeNotify();

    try {
      final result = await _service.addPurchase(
        payload: payload,
        uploadedFiles: uploadedFiles,
        selectedSuppliers: selectedSuppliers,
      );

      if (result.isSuccess) {
        return true;
      }

      _error = result.errorMessage;
      return false;
    } finally {
      _loading = false;
      safeNotify();
    }
  }

  Future<bool> getCreditDetailsById(int id) async {
    _loading = true;
    _error = null;
    safeNotify();

    try {
      final result = await _service.getCreditDetailsById(id);

      if (result.isSuccess && result.data != null) {
        _creditDetails = result.data;
        return true;
      }

      _error = result.errorMessage;
      return false;
    } finally {
      _loading = false;
      safeNotify();
    }
  }

  Future<AddNewSupplier?> updateCreditDetails({
    required Map<String, dynamic> body,
    required int id,
  }) async {
    _loading = true;
    _error = null;
    safeNotify();

    try {
      final result = await _service.updateCreditDetails(id: id, body: body);

      if (result.isSuccess) {
        return result.data;
      }

      _error = result.errorMessage;
      return null;
    } finally {
      _loading = false;
      safeNotify();
    }
  }

  Future<void> loadInitialData() async {
    _loading = true;
    _error = null;
    safeNotify();

    try {
      await Future.wait([
        fetchSuppliers(),
        fetchCustomer(),
        fetchTransport(),
        fetchStaff(),
      ]);
    } finally {
      _loading = false;
      safeNotify();
    }
  }
}
