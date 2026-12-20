import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../blocs/attendance/attendance_bloc.dart';
import '../blocs/member/member_bloc.dart';
import '../l10n/l10n_extension.dart';
import '../models/attendance.dart';
import '../models/member.dart';
import '../services/export_service.dart';
import '../utils/meeting_date_utils.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    _initializeDefaultDateRange();
  }

  void _initializeDefaultDateRange() {
    final latestFriday = MeetingDateUtils.getFridayForDate();
    final firstOfMonth = DateTime(latestFriday.year, latestFriday.month, 1);
    final monthFridays =
        MeetingDateUtils.getFridaysInRange(firstOfMonth, latestFriday);
    setState(() {
      _startDate = monthFridays.isNotEmpty ? monthFridays.first : latestFriday;
      _endDate = latestFriday;
    });
  }

  Future<void> _selectDateRange() async {
    final latestFriday = MeetingDateUtils.getFridayForDate();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: latestFriday.add(const Duration(days: 6)),
      initialDateRange: DateTimeRange(
        start: _startDate ?? latestFriday,
        end: _endDate ?? latestFriday,
      ),
      locale: Localizations.localeOf(context),
    );

    if (picked != null) {
      setState(() {
        _startDate = MeetingDateUtils.getFridayForDate(picked.start);
        _endDate = MeetingDateUtils.getFridayForDate(picked.end);
        if (_startDate!.isAfter(_endDate!)) {
          _startDate = _endDate;
        }
      });
    }
  }

  Future<void> _exportToExcel(
    List<Member> members,
    List<Attendance> attendanceList,
  ) async {
    if (_isExporting) return;
    if (members.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.noMembers)),
      );
      return;
    }

    setState(() => _isExporting = true);
    final l10n = context.l10n;
    try {
      final latestFriday = MeetingDateUtils.getFridayForDate();
      await ExportService.exportAbsenceExcel(
        members: members,
        attendanceList: attendanceList,
        startDate: _startDate ?? latestFriday,
        endDate: _endDate ?? latestFriday,
        l10n: l10n,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.exportError(e.toString()))),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _exportToPDF(
    List<Member> members,
    List<Attendance> attendanceList,
    _ReportStatistics stats,
  ) async {
    if (_isExporting) return;
    if (members.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.noMembers)),
      );
      return;
    }

    setState(() => _isExporting = true);
    final l10n = context.l10n;
    try {
      final latestFriday = MeetingDateUtils.getFridayForDate();
      await ExportService.exportFullReportPdf(
        members: members,
        attendanceList: attendanceList,
        startDate: _startDate ?? latestFriday,
        endDate: _endDate ?? latestFriday,
        totalAttendance: stats.totalAttendance,
        attendancePercentage: stats.attendancePercentage,
        universityCount: stats.universityCount,
        graduateCount: stats.graduateCount,
        l10n: l10n,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.exportError(e.toString()))),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.reportsTitle),
      ),
      body: BlocBuilder<MemberBloc, MemberState>(
        builder: (context, memberState) {
          return BlocBuilder<AttendanceBloc, AttendanceState>(
            builder: (context, attendanceState) {
              List<Member> members = [];
              List<Attendance> attendanceList = [];

              if (memberState is MemberLoaded) {
                members = memberState.members;
              }
              if (attendanceState is AttendanceLoaded) {
                attendanceList = attendanceState.attendanceList;
              }

              final filteredAttendance =
                  _filterAttendanceByDateRange(attendanceList);
              final stats = _calculateStatistics(members, filteredAttendance);

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Date Range Selector
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.selectPeriodOrMeeting,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            InkWell(
                              onTap: _selectDateRange,
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey[300]!),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.calendar_today),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        _startDate != null && _endDate != null
                                            ? '${DateFormat('yyyy-MM-dd').format(_startDate!)} - ${DateFormat('yyyy-MM-dd').format(_endDate!)}'
                                            : l10n.selectDateRangeHint,
                                        style: TextStyle(
                                          color: _startDate != null
                                              ? Colors.black
                                              : Colors.grey[600],
                                        ),
                                      ),
                                    ),
                                    const Icon(Icons.arrow_drop_down),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Average Attendance
                    Text(
                      l10n.averageAttendance,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            l10n.totalAttendance,
                            stats.totalAttendance.toString(),
                            Icons.people,
                            Colors.blue,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            l10n.attendancePercentage,
                            '${stats.attendancePercentage.toStringAsFixed(1)}%',
                            Icons.pie_chart,
                            Colors.green,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Category Distribution
                    Text(
                      l10n.categoryDistribution,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildCategoryCard(
                            l10n.universityStudents,
                            stats.universityCount,
                            stats.universityPercentage,
                            Colors.green,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildCategoryCard(
                            l10n.graduates,
                            stats.graduateCount,
                            stats.graduatePercentage,
                            Colors.orange,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Export Buttons
                    Text(
                      l10n.exportData,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildExportButton(
                      l10n.exportAbsenceExcel,
                      Icons.table_chart,
                      Colors.green,
                      () => _exportToExcel(members, filteredAttendance),
                    ),
                    const SizedBox(height: 12),
                    _buildExportButton(
                      l10n.exportFullReportPdf,
                      Icons.picture_as_pdf,
                      Colors.red,
                      () => _exportToPDF(members, filteredAttendance, stats),
                    ),
                    const SizedBox(height: 24),

                    // Backup Section
                    Card(
                      color: Colors.blue[50],
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.backup, color: Colors.blue[700]),
                                const SizedBox(width: 8),
                                Text(
                                  l10n.backupTitle,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue[700],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.backupDescription,
                              style: TextStyle(color: Colors.blue[900]),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton.icon(
                              onPressed: () {
                                // TODO: Implement backup
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.creatingBackup),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.cloud_upload),
                              label: Text(l10n.createBackup),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue[700],
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Alerts Section
                    Card(
                      color: Colors.orange[50],
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.notifications_active,
                                    color: Colors.orange[700]),
                                const SizedBox(width: 8),
                                Text(
                                  l10n.alertsTitle,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.orange[700],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.alertsDescription,
                              style: TextStyle(color: Colors.orange[900]),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton.icon(
                              onPressed: () {
                                // TODO: Implement alert settings
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.openingAlertSettings),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.settings),
                              label: Text(l10n.alertSettings),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange[700],
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  List<Attendance> _filterAttendanceByDateRange(
      List<Attendance> attendanceList) {
    if (_startDate == null || _endDate == null) return attendanceList;

    return attendanceList.where((attendance) {
      final date = attendance.checkInTime;
      return date.isAfter(_startDate!.subtract(const Duration(days: 1))) &&
          date.isBefore(_endDate!.add(const Duration(days: 1)));
    }).toList();
  }

  _ReportStatistics _calculateStatistics(
      List<Member> members, List<Attendance> attendanceList) {
    final totalAttendance = attendanceList.length;
    final totalMembers = members.length;
    final attendancePercentage =
        totalMembers > 0 ? (totalAttendance / totalMembers) * 100 : 0.0;

    final universityMembers =
        members.where((m) => m.type == MemberType.universityStudent).toList();
    final graduateMembers =
        members.where((m) => m.type == MemberType.graduate).toList();

    final memberById = {for (final m in members) m.id: m};
    var universityAttendance = 0;
    var graduateAttendance = 0;

    for (final a in attendanceList) {
      final member = memberById[a.memberId];
      if (member == null) continue;
      if (member.type == MemberType.universityStudent) {
        universityAttendance++;
      } else if (member.type == MemberType.graduate) {
        graduateAttendance++;
      }
    }

    final universityPercentage = universityMembers.isNotEmpty
        ? (universityAttendance / universityMembers.length) * 100
        : 0.0;

    final graduatePercentage = graduateMembers.isNotEmpty
        ? (graduateAttendance / graduateMembers.length) * 100
        : 0.0;

    return _ReportStatistics(
      totalAttendance: totalAttendance,
      attendancePercentage: attendancePercentage,
      universityCount: universityAttendance,
      universityPercentage: universityPercentage,
      graduateCount: graduateAttendance,
      graduatePercentage: graduatePercentage,
    );
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: color.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(
      String title, int count, double percentage, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${percentage.toStringAsFixed(1)}%',
            style: TextStyle(
              fontSize: 14,
              color: color.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExportButton(
      String label, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Icon(Icons.download, color: color),
          ],
        ),
      ),
    );
  }
}

class _ReportStatistics {
  final int totalAttendance;
  final double attendancePercentage;
  final int universityCount;
  final double universityPercentage;
  final int graduateCount;
  final double graduatePercentage;

  _ReportStatistics({
    required this.totalAttendance,
    required this.attendancePercentage,
    required this.universityCount,
    required this.universityPercentage,
    required this.graduateCount,
    required this.graduatePercentage,
  });
}
