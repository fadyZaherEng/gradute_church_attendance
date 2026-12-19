import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../blocs/attendance/attendance_bloc.dart';
import '../blocs/member/member_bloc.dart';
import '../l10n/l10n_extension.dart';
import '../models/attendance.dart';
import '../models/member.dart';
import '../theme/app_theme.dart';
import '../utils/meeting_date_utils.dart';
import 'member_profile_screen.dart';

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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _initializeDefaultDateRange() {
    final latestFriday = MeetingDateUtils.getFridayForDate();
    final firstOfMonth = DateTime(latestFriday.year, latestFriday.month, 1);
    final monthFridays =
        MeetingDateUtils.getFridaysInRange(firstOfMonth, latestFriday);

    _startDate = monthFridays.isNotEmpty ? monthFridays.first : latestFriday;
    _endDate = latestFriday;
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

  List<DateTime> _getFridaysInRange() {
    if (_startDate == null || _endDate == null) return [];
    return MeetingDateUtils.getFridaysInRange(_startDate!, _endDate!);
  }

  AttendanceStatus _getAttendanceStatusForMember(
    String memberId,
    DateTime friday,
    List<Attendance> attendanceList,
  ) {
    final isPresent = attendanceList.any(
      (a) =>
          a.memberId == memberId &&
          MeetingDateUtils.isSameMeetingWeek(a.checkInTime, friday),
    );
    return isPresent ? AttendanceStatus.present : AttendanceStatus.absent;
  }

  void _toggleAttendance(
      String memberId, DateTime friday, AttendanceStatus targetStatus) {
    if (targetStatus == AttendanceStatus.present) {
      final attendance = Attendance(
        id: '${DateTime.now().millisecondsSinceEpoch}_$memberId',
        memberId: memberId,
        meetingId: MeetingDateUtils.meetingIdForDate(friday),
        checkInTime: DateTime(friday.year, friday.month, friday.day),
        method: AttendanceMethod.manual,
      );
      context.read<AttendanceBloc>().add(AddAttendance(attendance));
    } else {
      context.read<AttendanceBloc>().add(
            RemoveAttendanceForWeek(memberId: memberId, friday: friday),
          );
    }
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
            icon: const Icon(Icons.file_download_rounded),
            onPressed: _exportToExcel,
            tooltip: l10n.exportExcel,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and Date Range (Fridays only)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: l10n.searchByNameOrCode,
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                    ),
                    onChanged: (value) {
                      setState(() => _searchQuery = value.toLowerCase());
                    },
                  ),
                ),
                const SizedBox(width: 12),
                InkWell(
                  onTap: _selectDateRange,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _startDate != null && _endDate != null
                              ? '${DateFormat('dd/MM').format(_startDate!)} - ${DateFormat('dd/MM').format(_endDate!)}'
                              : l10n.selectPeriod,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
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
                      return Center(child: Text(l10n.noMembers));
                    }

                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: SingleChildScrollView(
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: DataTable(
                            columnSpacing: 20,
                            horizontalMargin: 14,
                            headingRowColor: MaterialStateProperty.all(
                              AppColors.primarySoft,
                            ),
                            columns: [
                              DataColumn(
                                label: Text(
                                  l10n.youthColumn,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              ...fridays.map((friday) {
                                return DataColumn(
                                  label: Text(
                                    DateFormat('dd/MM', l10n.localeName)
                                        .format(friday),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                );
                              }),
                            ],
                            rows: filteredMembers.map((member) {
                              final isStudent =
                                  member.type == MemberType.universityStudent;
                              return DataRow(
                                cells: [
                                  DataCell(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              MemberProfileScreen(
                                            memberId: member.id,
                                          ),
                                        ),
                                      );
                                    },
                                    SizedBox(
                                      width: 150,
                                      child: Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 16,
                                            backgroundColor: isStudent
                                                ? AppColors.emeraldSoft
                                                : AppColors.amberSoft,
                                            child: Text(
                                              member.firstName.isNotEmpty
                                                  ? member.firstName[0]
                                                  : '?',
                                              style: TextStyle(
                                                color: isStudent
                                                    ? AppColors.emerald
                                                    : AppColors.amber,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  member.fullName,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w600,
                                                    color:
                                                        AppColors.textPrimary,
                                                  ),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                Text(
                                                  member.code,
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    color:
                                                        AppColors.textSecondary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  ...fridays.map((friday) {
                                    final status =
                                        _getAttendanceStatusForMember(
                                      member.id,
                                      friday,
                                      attendanceList,
                                    );
                                    return DataCell(
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          _buildAttendanceButton(
                                            l10n.present,
                                            AppColors.emerald,
                                            status == AttendanceStatus.present,
                                            () => _toggleAttendance(
                                              member.id,
                                              friday,
                                              AttendanceStatus.present,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          _buildAttendanceButton(
                                            l10n.absent,
                                            AppColors.danger,
                                            status == AttendanceStatus.absent,
                                            () => _toggleAttendance(
                                              member.id,
                                              friday,
                                              AttendanceStatus.absent,
                                            ),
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
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
