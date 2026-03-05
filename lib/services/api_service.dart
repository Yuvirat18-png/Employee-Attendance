import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

/// API – employees use Supabase; other methods are stubs until implemented.
class ApiService {
  static const String _employeesTable = 'employees';

  // —— Employees (Supabase) ———
  static Future<Map<String, dynamic>?> getEmployeeByEmail(String? email) async {
    if (email == null || email.isEmpty) return null;
    final res = await Supabase.instance.client
        .from(_employeesTable)
        .select()
        .eq('email', email.trim().toLowerCase())
        .maybeSingle();
    return res != null ? Map<String, dynamic>.from(res as Map) : null;
  }

  static Future<List<Map<String, dynamic>>> getEmployees() async {
    final res = await Supabase.instance.client
        .from(_employeesTable)
        .select()
        .order('name');
    final list = res as List<dynamic>;
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  static Future<void> createEmployee({
    required String name,
    required String email,
    required double salaryPerDay,
  }) async {
    await Supabase.instance.client.from(_employeesTable).insert({
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'salary_per_day': salaryPerDay,
    });
  }

  static Future<void> updateEmployee(
    String id, {
    required String name,
    required String email,
    required double salaryPerDay,
  }) async {
    await Supabase.instance.client.from(_employeesTable).update({
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'salary_per_day': salaryPerDay,
    }).eq('id', id);
  }

  static Future<void> deleteEmployee(String id) async {
    await Supabase.instance.client.from(_employeesTable).delete().eq('id', id);
  }

  // —— Attendance ———
  static Future<List<Map<String, dynamic>>> getAttendanceForMonth(
    String employeeEmail,
    String startStr,
    String endStr,
  ) async {
    return [];
  }

  static Future<Map<String, dynamic>?> getExistingPunch(
    String employeeEmail,
    String punchDate,
    String punchType,
  ) async {
    return null;
  }

  static Future<void> insertAttendance(Map<String, dynamic> row) async {}

  // —— Storage (selfie) ———
  static Future<String?> uploadSelfieBytes(String fileName, Uint8List bytes) async {
    return null;
  }

  // —— Leave requests ———
  static Future<void> insertLeaveRequest({
    required String employeeEmail,
    required String leaveDate,
    String? reason,
    String status = 'pending',
  }) async {}

  static Future<List<Map<String, dynamic>>> getPendingLeaveRequests() async {
    return [];
  }

  static Future<void> updateLeaveRequestStatus(String id, String status) async {}

  static Future<List<Map<String, dynamic>>> getApprovedLeaveInRange(
    String employeeEmail,
    String startStr,
    String endStr,
  ) async {
    return [];
  }

  // —— Forgot punch requests ———
  static Future<void> insertForgotPunchRequest({
    required String employeeEmail,
    required String punchDate,
    required String punchType,
    String? reason,
    String status = 'pending',
  }) async {}

  static Future<List<Map<String, dynamic>>> getPendingForgotPunchRequests() async {
    return [];
  }

  static Future<void> updateForgotPunchRequestStatus(String id, String status) async {}

  static Future<List<Map<String, dynamic>>> getPendingForgotPunchInRange(
    String employeeEmail,
    String startStr,
    String endStr,
  ) async {
    return [];
  }

  // —— Salary ———
  static Future<Map<String, dynamic>?> getSalarySlip(
    String employeeEmail,
    int year,
    String monthStr,
  ) async {
    return null;
  }
}
