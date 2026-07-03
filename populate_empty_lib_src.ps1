$root = 'e:\erp_food_app'

function ClassName([string]$fileName) {
    $base = [System.IO.Path]::GetFileNameWithoutExtension($fileName)
    $parts = $base -split '_'
    return ($parts | ForEach-Object { if ($_.Length -gt 0) { $_.Substring(0,1).ToUpper() + $_.Substring(1) } else { '' } }) -join ''
}

function WriteIfEmpty([string]$relativePath, [string]$content) {
    $path = Join-Path $root $relativePath
    if (Test-Path $path -PathType Leaf) {
        if ((Get-Item $path).Length -eq 0) {
            Set-Content -Path $path -Value $content -Encoding utf8
        }
    }
}

$appContent = @"
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config/routes.dart';
import 'config/theme.dart';
import 'core/storage/storage_service.dart';
import 'providers/auth/auth_provider.dart';
import 'providers/analytics/dashboard_provider.dart';
import 'providers/notifications/notification_provider.dart';
import 'providers/sales/order_provider.dart';
import 'providers/sales/customer_provider.dart';
import 'providers/sales/cart_provider.dart';
import 'providers/inventory/product_provider.dart';
import 'providers/inventory/supplier_provider.dart';
import 'providers/inventory/warehouse_provider.dart';
import 'providers/inventory/stock_provider.dart';
import 'providers/hrm/employee_provider.dart';
import 'providers/hrm/leave_provider.dart';
import 'providers/hrm/attendance_provider.dart';
import 'providers/hrm/payroll_provider.dart';
import 'providers/accounting/account_provider.dart';
import 'providers/accounting/expense_provider.dart';
import 'providers/accounting/invoice_provider.dart';
import 'providers/accounting/ledger_provider.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => CustomerProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => SupplierProvider()),
        ChangeNotifierProvider(create: (_) => WarehouseProvider()),
        ChangeNotifierProvider(create: (_) => StockProvider()),
        ChangeNotifierProvider(create: (_) => EmployeeProvider()),
        ChangeNotifierProvider(create: (_) => LeaveProvider()),
        ChangeNotifierProvider(create: (_) => AttendanceProvider()),
        ChangeNotifierProvider(create: (_) => PayrollProvider()),
        ChangeNotifierProvider(create: (_) => AccountProvider()),
        ChangeNotifierProvider(create: (_) => ExpenseProvider()),
        ChangeNotifierProvider(create: (_) => InvoiceProvider()),
        ChangeNotifierProvider(create: (_) => LedgerProvider()),
      ],
      child: MaterialApp(
        title: 'FoodERP',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        initialRoute: AppRoutes.login,
        routes: AppRoutes.routes,
      ),
    );
  }
}
"@

$appRoutesContent = @"
import 'package:flutter/material.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/profile/change_password_screen.dart';
import '../features/notifications/notification_screen.dart';
import '../features/analytics/analytics_screen.dart';
import '../features/analytics/powerbi_screen.dart';
import '../features/analytics/python_export_screen.dart';
import '../features/sales/cart/cart_screen.dart';
import '../features/sales/order/order_list_screen.dart';
import '../features/sales/order/order_form_screen.dart';
import '../features/sales/order/order_detail_screen.dart';
import '../features/sales/customer/customer_list_screen.dart';
import '../features/sales/customer/customer_form_screen.dart';
import '../features/sales/customer/customer_detail_screen.dart';
import '../features/inventory/product/product_list_screen.dart';
import '../features/inventory/product/product_form_screen.dart';
import '../features/inventory/product/product_detail_screen.dart';
import '../features/inventory/supplier/supplier_list_screen.dart';
import '../features/inventory/supplier/supplier_form_screen.dart';
import '../features/inventory/supplier/supplier_detail_screen.dart';
import '../features/inventory/stock/stock_list_screen.dart';
import '../features/inventory/stock/goods_receipt_screen.dart';
import '../features/inventory/stock/goods_issue_screen.dart';
import '../features/inventory/warehouse/warehouse_list_screen.dart';
import '../features/inventory/warehouse/warehouse_detail_screen.dart';
import '../features/hrm/employee/employee_list_screen.dart';
import '../features/hrm/employee/employee_form_screen.dart';
import '../features/hrm/employee/employee_detail_screen.dart';
import '../features/hrm/attendance/attendance_screen.dart';
import '../features/hrm/leave/leave_list_screen.dart';
import '../features/hrm/leave/leave_request_screen.dart';
import '../features/hrm/leave/leave_approve_screen.dart';
import '../features/hrm/payroll/payroll_list_screen.dart';
import '../features/accounting/account/account_list_screen.dart';
import '../features/accounting/expense/expense_list_screen.dart';
import '../features/accounting/expense/expense_approve_screen.dart';
import '../features/accounting/invoice/invoice_list_screen.dart';
import '../features/accounting/ledger/ledger_list_screen.dart';
import '../features/accounting/report/financial_report_screen.dart';

class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String dashboard = '/dashboard';
  static const String profile = '/profile';
  static const String changePassword = '/change-password';
  static const String notifications = '/notifications';
  static const String analytics = '/analytics';
  static const String powerbi = '/powerbi';
  static const String pythonExport = '/python-export';
  static const String cart = '/cart';
  static const String orderList = '/order-list';
  static const String orderForm = '/order-form';
  static const String orderDetail = '/order-detail';
  static const String customerList = '/customer-list';
  static const String customerForm = '/customer-form';
  static const String customerDetail = '/customer-detail';
  static const String productList = '/product-list';
  static const String productForm = '/product-form';
  static const String productDetail = '/product-detail';
  static const String supplierList = '/supplier-list';
  static const String supplierForm = '/supplier-form';
  static const String supplierDetail = '/supplier-detail';
  static const String stockList = '/stock-list';
  static const String goodsReceipt = '/goods-receipt';
  static const String goodsIssue = '/goods-issue';
  static const String warehouseList = '/warehouse-list';
  static const String warehouseDetail = '/warehouse-detail';
  static const String employeeList = '/employee-list';
  static const String employeeForm = '/employee-form';
  static const String employeeDetail = '/employee-detail';
  static const String attendance = '/attendance';
  static const String leaveList = '/leave-list';
  static const String leaveRequest = '/leave-request';
  static const String leaveApprove = '/leave-approve';
  static const String payrollList = '/payroll-list';
  static const String accountList = '/account-list';
  static const String expenseList = '/expense-list';
  static const String expenseApprove = '/expense-approve';
  static const String invoiceList = '/invoice-list';
  static const String ledgerList = '/ledger-list';
  static const String financialReport = '/financial-report';

  static Map<String, WidgetBuilder> get routes => {
        login: (_) => const LoginScreen(),
        register: (_) => const RegisterScreen(),
        dashboard: (_) => const DashboardScreen(),
        profile: (_) => const ProfileScreen(),
        changePassword: (_) => const ChangePasswordScreen(),
        notifications: (_) => const NotificationScreen(),
        analytics: (_) => const AnalyticsScreen(),
        powerbi: (_) => const PowerBiScreen(),
        pythonExport: (_) => const PythonExportScreen(),
        cart: (_) => const CartScreen(),
        orderList: (_) => const OrderListScreen(),
        orderForm: (_) => const OrderFormScreen(),
        orderDetail: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          final orderId = args?['orderId']?.toString() ?? '';
          return OrderDetailScreen(orderId: orderId);
        },
        customerList: (_) => const CustomerListScreen(),
        customerForm: (_) => const CustomerFormScreen(),
        customerDetail: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          final customerId = args?['customerId']?.toString() ?? '';
          return CustomerDetailScreen(customerId: customerId);
        },
        productList: (_) => const ProductListScreen(),
        productForm: (_) => const ProductFormScreen(),
        productDetail: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          final productId = args?['productId']?.toString() ?? '';
          return ProductDetailScreen(productId: productId);
        },
        supplierList: (_) => const SupplierListScreen(),
        supplierForm: (_) => const SupplierFormScreen(),
        supplierDetail: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          final supplierId = args?['supplierId']?.toString() ?? '';
          return SupplierDetailScreen(supplierId: supplierId);
        },
        stockList: (_) => const StockListScreen(),
        goodsReceipt: (_) => const GoodsReceiptScreen(),
        goodsIssue: (_) => const GoodsIssueScreen(),
        warehouseList: (_) => const WarehouseListScreen(),
        warehouseDetail: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          final warehouseId = args?['warehouseId']?.toString() ?? '';
          return WarehouseDetailScreen(warehouseId: warehouseId);
        },
        employeeList: (_) => const EmployeeListScreen(),
        employeeForm: (_) => const EmployeeFormScreen(),
        employeeDetail: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          final employeeId = args?['employeeId']?.toString() ?? '';
          return EmployeeDetailScreen(employeeId: employeeId);
        },
        attendance: (_) => const AttendanceScreen(),
        leaveList: (_) => const LeaveListScreen(),
        leaveRequest: (_) => const LeaveRequestScreen(),
        leaveApprove: (_) => const LeaveApproveScreen(),
        payrollList: (_) => const PayrollListScreen(),
        accountList: (_) => const AccountListScreen(),
        expenseList: (_) => const ExpenseListScreen(),
        expenseApprove: (_) => const ExpenseApproveScreen(),
        invoiceList: (_) => const InvoiceListScreen(),
        ledgerList: (_) => const LedgerListScreen(),
        financialReport: (_) => const FinancialReportScreen(),
      };
}
"@

$mainContent = @"
import 'package:flutter/material.dart';

import 'src/app.dart';
import 'src/core/storage/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();
  runApp(const App());
}
"@

Set-Content -Path "$root\lib\main.dart" -Value $mainContent -Encoding utf8
WriteIfEmpty 'lib/src/app.dart' $appContent
WriteIfEmpty 'lib/src/config/routes.dart' $appRoutesContent

$genericTemplates = @{
    'lib\src\core\constants\app_constants.dart' = @"
class AppConstants {
  static const String appName = 'FoodERP';
  static const String appDescription = 'Food ERP management app';
  static const String version = '1.0.0';
}
"@
    'lib\src\core\constants\role_constants.dart' = @"
class RoleConstants {
  static const String admin = 'admin';
  static const String manager = 'manager';
  static const String cashier = 'cashier';
  static const String staff = 'staff';
  static const String accountant = 'accountant';
}
"@
    'lib\src\core\constants\status_constants.dart' = @"
class StatusConstants {
  static const String active = 'active';
  static const String inactive = 'inactive';
  static const String pending = 'pending';
  static const String approved = 'approved';
  static const String rejected = 'rejected';
  static const String completed = 'completed';
  static const String canceled = 'canceled';
}
"@
    'lib\src\core\error\app_exception.dart' = @"
class AppException implements Exception {
  final String message;
  final dynamic details;

  AppException(this.message, [this.details]);

  @override
  String toString() => 'AppException: $message${details != null ? ' ($details)' : ''}';
}
"@
    'lib\src\core\error\error_handler.dart' = @"
import 'app_exception.dart';

class ErrorHandler {
  static String message(dynamic error) {
    if (error is AppException) return error.message;
    if (error is Exception) return error.toString();
    return 'An unexpected error occurred.';
  }
}
"@
    'lib\src\core\error\failure.dart' = @"
class Failure {
  final String message;
  final int? code;

  Failure(this.message, {this.code});

  @override
  String toString() => 'Failure(code: $code, message: $message)';
}
"@
    'lib\src\core\extensions\datetime_ext.dart' = @"
import 'package:intl/intl.dart';

extension DateTimeExtensions on DateTime {
  String toShortDateString() => DateFormat('dd/MM/yyyy').format(this);
  String toTimeString() => DateFormat('HH:mm').format(this);
  String toDateTimeString() => DateFormat('dd/MM/yyyy HH:mm').format(this);
}
"@
    'lib\src\core\extensions\num_ext.dart' = @"
import 'package:intl/intl.dart';

extension NumExtensions on num {
  String toCurrencyString({String locale = 'vi_VN', String symbol = '₫'}) {
    final formatter = NumberFormat.currency(locale: locale, symbol: symbol, decimalDigits: 0);
    return formatter.format(this);
  }

  String toPercentage({int fractionDigits = 0}) {
    return '${toStringAsFixed(fractionDigits)}%';
  }
}
"@
    'lib\src\core\extensions\string_ext.dart' = @"
extension StringExtensions on String? {
  bool get isNullOrEmpty => this == null || this!.trim().isEmpty;

  String capitalize() {
    if (this == null || this!.isEmpty) return '';
    return this![0].toUpperCase() + this!.substring(1);
  }
}
"@
    'lib\src\core\network\api_endpoints.dart' = @"
class ApiEndpoints {
  static const String authLogin = '/api/v1/auth/login';
  static const String authRegister = '/api/v1/auth/register';
  static const String authMe = '/api/v1/auth/me';
  static const String users = '/api/v1/users';
  static const String products = '/api/v1/products';
  static const String inventory = '/api/v1/inventory';
  static const String orders = '/api/v1/orders';
  static const String payments = '/api/v1/payments';
  static const String accounting = '/api/v1/accounting';
  static const String hrm = '/api/v1/hrm';
  static const String settings = '/api/v1/settings';
}
"@
    'lib\src\core\network\api_response.dart' = @"
class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? message;

  ApiResponse({required this.success, this.data, this.message});

  factory ApiResponse.fromJson(Map<String, dynamic> json, T Function(dynamic) parseData) {
    return ApiResponse(
      success: json['success'] == true,
      data: json['data'] != null ? parseData(json['data']) : null,
      message: json['message'] as String?,
    );
  }
}
"@
    'lib\src\core\network\dio_client.dart' = @"
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../config/app_config.dart';
import '../storage/storage_service.dart';

class DioClient {
  static final http.Client _client = http.Client();

  static Map<String, String> _getHeaders([Map<String, String>? customHeaders]) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final token = StorageService.getToken();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    if (customHeaders != null) {
      headers.addAll(customHeaders);
    }
    return headers;
  }

  static Future<dynamic> get(String path, {Map<String, String>? headers}) async {
    final url = Uri.parse('${AppConfig.apiGatewayUrl}$path');
    final response = await _client.get(url, headers: _getHeaders(headers)).timeout(AppConfig.timeoutDuration);
    return _processResponse(response);
  }

  static Future<dynamic> post(String path, {dynamic body, Map<String, String>? headers}) async {
    final url = Uri.parse('${AppConfig.apiGatewayUrl}$path');
    final response = await _client.post(url, headers: _getHeaders(headers), body: body != null ? jsonEncode(body) : null).timeout(AppConfig.timeoutDuration);
    return _processResponse(response);
  }

  static Future<dynamic> put(String path, {dynamic body, Map<String, String>? headers}) async {
    final url = Uri.parse('${AppConfig.apiGatewayUrl}$path');
    final response = await _client.put(url, headers: _getHeaders(headers), body: body != null ? jsonEncode(body) : null).timeout(AppConfig.timeoutDuration);
    return _processResponse(response);
  }

  static Future<dynamic> delete(String path, {Map<String, String>? headers}) async {
    final url = Uri.parse('${AppConfig.apiGatewayUrl}$path');
    final response = await _client.delete(url, headers: _getHeaders(headers)).timeout(AppConfig.timeoutDuration);
    return _processResponse(response);
  }

  static dynamic _processResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    }
    final body = response.body.isEmpty ? '{}' : response.body;
    final decoded = jsonDecode(body) as Map<String, dynamic>;
    final message = decoded['message'] ?? decoded['error'] ?? 'Request failed with status ${response.statusCode}';
    throw Exception(message);
  }
}
"@
    'lib\src\core\storage\local_storage.dart' = @"
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static Future<bool> setString(String key, String value) async {
    return await _prefs?.setString(key, value) ?? false;
  }

  static String? getString(String key) {
    return _prefs?.getString(key);
  }

  static Future<bool> setBool(String key, bool value) async {
    return await _prefs?.setBool(key, value) ?? false;
  }

  static bool? getBool(String key) {
    return _prefs?.getBool(key);
  }

  static Future<bool> remove(String key) async {
    return await _prefs?.remove(key) ?? false;
  }
}
"@
    'lib\src\core\storage\secure_storage.dart' = @"
import 'local_storage.dart';

class SecureStorage {
  static Future<void> init() async {
    await LocalStorage.init();
  }

  static Future<bool> write(String key, String value) async {
    return LocalStorage.setString(key, value);
  }

  static String? read(String key) {
    return LocalStorage.getString(key);
  }

  static Future<bool> delete(String key) async {
    return LocalStorage.remove(key);
  }
}
"@
    'lib\src\core\utils\currency_utils.dart' = @"
import 'package:intl/intl.dart';

class CurrencyUtils {
  static String format(double value, {String locale = 'vi_VN', String symbol = '₫'}) {
    final formatter = NumberFormat.currency(locale: locale, symbol: symbol, decimalDigits: 0);
    return formatter.format(value);
  }
}
"@
    'lib\src\core\utils\date_utils.dart' = @"
import 'package:intl/intl.dart';

class DateUtils {
  static String format(DateTime date, {String pattern = 'dd/MM/yyyy'}) {
    return DateFormat(pattern).format(date);
  }
}
"@
    'lib\src\core\utils\export_utils.dart' = @"
class ExportUtils {
  static String buildCsv(List<List<String>> rows) {
    return rows
        .map((row) => row.map((cell) => '"${cell.replace('"', '""')}"').join(','))
        .join('\n');
  }
}
"@
    'lib\src\core\utils\validator_utils.dart' = @"
class ValidatorUtils {
  static String? requiredField(String? value) {
    if (value == null || value.trim().isEmpty) return 'Trường này là bắt buộc';
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email không được để trống';
    final pattern = RegExp(r'^[^@\\s]+@[^@\\s]+\\.[^@\\s]+');
    if (!pattern.hasMatch(value)) return 'Email không hợp lệ';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.trim().length < 6) return 'Mật khẩu phải ít nhất 6 ký tự';
    return null;
  }
}
"@
    'lib\src\core\widgets\chart_card.dart' = @"
import 'package:flutter/material.dart';

class ChartCard extends StatelessWidget {
  final String title;
  final Widget child;

  const ChartCard({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}
"@
    'lib\src\core\widgets\confirm_dialog.dart' = @"
import 'package:flutter/material.dart';

Future<bool?> showConfirmDialog(BuildContext context, {
  required String title,
  required String content,
  String confirmText = 'Yes',
  String cancelText = 'No',
}) {
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(content),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(cancelText)),
        ElevatedButton(onPressed: () => Navigator.of(context).pop(true), child: Text(confirmText)),
      ],
    ),
  );
}
"@
    'lib\src\core\widgets\custom_button.dart' = @"
import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String title;
  final VoidCallback onPressed;
  final bool isLoading;

  const CustomButton({super.key, required this.title, required this.onPressed, this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
      child: isLoading ? const CircularProgressIndicator(color: Colors.white) : Text(title),
    );
  }
}
"@
    'lib\src\core\widgets\custom_textfield.dart' = @"
import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool obscureText;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    this.obscureText = false,
    this.validator,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      validator: validator,
      keyboardType: keyboardType,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
    );
  }
}
"@
    'lib\src\core\widgets\data_table_widget.dart' = @"
import 'package:flutter/material.dart';

class DataTableWidget extends StatelessWidget {
  final List<DataColumn> columns;
  final List<DataRow> rows;

  const DataTableWidget({super.key, required this.columns, required this.rows});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(scrollDirection: Axis.horizontal, child: DataTable(columns: columns, rows: rows));
  }
}
"@
    'lib\src\core\widgets\date_picker_field.dart' = @"
import 'package:flutter/material.dart';

class DatePickerField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final ValueChanged<DateTime> onDateSelected;

  const DatePickerField({super.key, required this.controller, required this.label, required this.onDateSelected});

  Future<void> _selectDate(BuildContext context) async {
    final selected = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2100));
    if (selected != null) {
      controller.text = selected.toIso8601String().split('T').first;
      onDateSelected(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      decoration: InputDecoration(labelText: label, suffixIcon: const Icon(Icons.calendar_today), border: const OutlineInputBorder()),
      onTap: () => _selectDate(context),
    );
  }
}
"@
    'lib\src\core\widgets\empty_state_widget.dart' = @"
import 'package:flutter/material.dart';

class EmptyStateWidget extends StatelessWidget {
  final String message;

  const EmptyStateWidget({super.key, this.message = 'Không có dữ liệu để hiển thị.'});

  @override
  Widget build(BuildContext context) {
    return Center(child: Text(message, style: Theme.of(context).textTheme.bodyMedium));
  }
}
"@
    'lib\src\core\widgets\error_widget.dart' = @"
import 'package:flutter/material.dart';

class ErrorWidget extends StatelessWidget {
  final String message;

  const ErrorWidget({super.key, this.message = 'Có lỗi xảy ra.'});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 56, color: Colors.red),
          const SizedBox(height: 12),
          Text(message, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
"@
    'lib\src\core\widgets\loading_widget.dart' = @"
import 'package:flutter/material.dart';

class LoadingWidget extends StatelessWidget {
  const LoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}
"@
}

foreach ($item in $genericTemplates.GetEnumerator()) {
    WriteIfEmpty $item.Key $item.Value
}

$emptyFiles = Get-ChildItem -Path "$root\lib\src" -Recurse -Filter *.dart | Where-Object {$_.Length -eq 0}
foreach ($file in $emptyFiles) {
    $rel = $file.FullName.Substring($root.Length + 1).TrimStart('\')
    if ($rel -eq 'lib\src\app.dart' -or $rel -eq 'lib\src\config\routes.dart') { continue }
    if ($rel -like 'lib\src\core\*') { continue }
    if ($rel -like 'lib\src\features\*') {
        $leaf = [System.IO.Path]::GetFileName($rel)
        $className = ClassName($leaf)
        $generic = @"
import 'package:flutter/material.dart';

class $className extends StatelessWidget {
  const $className({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('$className')),
      body: Center(child: Text('Screen: $className', style: const TextStyle(fontSize: 18))),
    );
  }
}
"@
        Set-Content -Path $file.FullName -Value $generic -Encoding utf8
    }
}
