import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../blocs/attendance/attendance_bloc.dart';
import '../blocs/member/member_bloc.dart';
import '../l10n/l10n_extension.dart';
import '../models/attendance.dart';
import '../models/member.dart';

class WeeklyAttendanceSheetScreen extends StatefulWidget {
  const WeeklyAttendanceSheetScreen({super.key});

  @override
  State<WeeklyAttendanceSheetScreen> createState() =>
      _WeeklyAttendanceSheetScreenState();
}

class _WeeklyAttendanceSheetScreenState
    extends State<WeeklyAttendanceSheetScreen> {
  DateTime? _startDate;
  DateTime? _endDate;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _initializeDefaultDateRange();
    context.read<MemberBloc>().add(LoadMembers());
    context.read<AttendanceBloc>().add(LoadAttendance());
  }

  void _initializeDefaultDateRange() {
    final now = DateTime.now();
    setState(() {
      _startDate = DateTime(now.year, now.month, 1);
      _endDate = now;
    });
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(
        start: _startDate ?? DateTime.now(),
        end: _endDate ?? DateTime.now(),
      ),
      locale: Localizations.localeOf(context),
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  List<DateTime> _getFridaysInRange() {
    if (_startDate == null || _endDate == null) return [];

    final fridays = <DateTime>[];
    var current = _startDate!;
    final end = _endDate!;

    while (current.isBefore(end) || current.isAtSameMomentAs(end)) {
      if (current.weekday == DateTime.friday) {
        fridays.add(current);
      }
      current = current.add(const Duration(days: 1));
    }

    return fridays;
  }

  AttendanceStatus _getAttendanceStatusForMember(
    String memberId,
    DateTime friday,
    List<Attendance> attendanceList,
  ) {
    final attendance = attendanceList.firstWhere(
      (a) =>
          a.memberId == memberId &&
          a.checkInTime.year == friday.year &&
          a.checkInTime.month == friday.month &&
          a.checkInTime.day == friday.day,
      orElse: () => Attendance(
        id: '',
        memberId: '',
        meetingId: '',
        checkInTime: DateTime.now(),
        method: AttendanceMethod.manual,
      ),
    );

    if (attendance.id.isEmpty) return AttendanceStatus.absent;
    return AttendanceStatus.present;
  }

  void _toggleAttendance(
      String memberId, DateTime friday, AttendanceStatus status) {
    // TODO: Implement attendance toggle
  }

  void _exportToExcel() {
    // TODO: Implement Excel export
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.exportingExcel)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fridays = _getFridaysInRange();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.weeklySheetTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download),
            onPressed: _exportToExcel,
            tooltip: l10n.exportExcel,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and Date Range
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: l10n.searchByNameOrCode,
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {
                                      _searchQuery = '';
                                    });
                                  },
                                )
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value.toLowerCase();
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InkWell(
                        onTap: _selectDateRange,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _startDate != null && _endDate != null
                                      ? '${DateFormat('dd/MM').format(_startDate!)} - ${DateFormat('dd/MM').format(_endDate!)}'
                                      : l10n.selectPeriod,
                                  style: TextStyle(
                                    color: _startDate != null
                                        ? Colors.black
                                        : Colors.grey[600],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Attendance Table
          Expanded(
            child: BlocBuilder<MemberBloc, MemberState>(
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

                    final filteredMembers = members.where((member) {
                      if (_searchQuery.isEmpty) return true;
                      return member.firstName
                              .toLowerCase()
                              .contains(_searchQuery) ||
                          member.lastName
                              .toLowerCase()
                              .contains(_searchQuery) ||
                          member.code.toLowerCase().contains(_searchQuery);
                    }).toList();

                    if (members.isEmpty) {
                      return Center(
                        child: Text(l10n.noMembers),
                      );
                    }

                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SingleChildScrollView(
                        child: DataTable(
                          columns: [
                            DataColumn(label: Text(l10n.youthColumn)),
                            ...fridays.map((friday) {
                              return DataColumn(
                                label: Text(
                                  DateFormat('dd/MM').format(friday),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                              );
                            }),
                          ],
                          rows: filteredMembers.map((member) {
                            return DataRow(
                              cells: [
                                DataCell(
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 16,
                                        backgroundColor: member.type ==
                                                MemberType.universityStudent
                                            ? Colors.green.withOpacity(0.2)
                                            : Colors.orange.withOpacity(0.2),
                                        child: Text(
                                          member.firstName.isNotEmpty
                                              ? member.firstName[0]
                                              : '?',
                                          style: TextStyle(
                                            color: member.type ==
                                                    MemberType.universityStudent
                                                ? Colors.green
                                                : Colors.orange,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              member.fullName,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            Text(
                                              member.code,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                ...fridays.map((friday) {
                                  final status = _getAttendanceStatusForMember(
                                    member.id,
                                    friday,
                                    attendanceList,
                                  );
                                  return DataCell(
                                    Row(
                                      children: [
                                        _buildAttendanceButton(
                                          l10n.present,
                                          Colors.green,
                                          status == AttendanceStatus.present,
                                          () => _toggleAttendance(member.id,
                                              friday, AttendanceStatus.present),
                                        ),
                                        const SizedBox(width: 4),
                                        _buildAttendanceButton(
                                          l10n.absent,
                                          Colors.red,
                                          status == AttendanceStatus.absent,
                                          () => _toggleAttendance(member.id,
                                              friday, AttendanceStatus.absent),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceButton(
    String label,
    Color color,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? color : color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : color,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

enum AttendanceStatus {
  present,
  absent,
}
