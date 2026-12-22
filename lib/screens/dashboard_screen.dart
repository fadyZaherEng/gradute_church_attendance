import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../blocs/attendance/attendance_bloc.dart';
import '../blocs/locale/locale_cubit.dart';
import '../blocs/member/member_bloc.dart';
import '../l10n/l10n_extension.dart';
import '../models/attendance.dart';
import '../models/member.dart';
import '../theme/app_theme.dart';
import '../utils/meeting_date_utils.dart';
import '../widgets/member_avatar.dart';
import 'add_member_screen.dart';
import 'code_checkin_screen.dart';
import 'manual_checkin_screen.dart';
import 'member_profile_screen.dart';
import 'qr_scanner_screen.dart';
import 'reports_screen.dart';
import 'settings_screen.dart';
import 'weekly_attendance_sheet_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    context.read<AttendanceBloc>().add(LoadAttendance());
    context.read<MemberBloc>().add(LoadMembers());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currentFriday = MeetingDateUtils.getFridayForDate();
    final dateFormatter = DateFormat('EEEE, MMMM d, y', l10n.localeName);
    final formattedDate = dateFormatter.format(currentFriday);

    return Scaffold(
      backgroundColor: context.bgColor,
      body: Column(
        children: [
          // Header
          Container(
            decoration: BoxDecoration(
              gradient: AppColors.headerGradient,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.18),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: AppColors.gold.withOpacity(0.85),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(13.5),
                        child: Image.asset(
                          'assets/images/logo.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.dashboardTitle,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${l10n.fridayMeeting} • $formattedDate',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.white.withOpacity(0.88),
                                    ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Tooltip(
                      message: l10n.switchLanguage,
                      child: InkWell(
                        onTap: () => context.read<LocaleCubit>().toggleLocale(),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.16),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.32),
                            ),
                          ),
                          child: Text(
                            l10n.shortSwitchLabel,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Attendance Stats
                  BlocBuilder<AttendanceBloc, AttendanceState>(
                    builder: (context, attendanceState) {
                      int totalAttendance = 0;
                      int universityCount = 0;
                      int graduateCount = 0;

                      if (attendanceState is AttendanceLoaded) {
                        totalAttendance = attendanceState.attendanceList.length;
                      }

                      return BlocBuilder<MemberBloc, MemberState>(
                        builder: (context, memberState) {
                          if (memberState is MemberLoaded &&
                              memberState.members.isNotEmpty) {
                            final weekAttendance =
                                attendanceState is AttendanceLoaded
                                    ? attendanceState.attendanceList
                                        .where((a) =>
                                            MeetingDateUtils.isSameMeetingWeek(
                                                a.checkInTime, currentFriday))
                                        .toList()
                                    : <Attendance>[];

                            final memberById = {
                              for (final m in memberState.members) m.id: m,
                            };

                            for (final a in weekAttendance) {
                              final member = memberById[a.memberId];
                              if (member == null) continue;
                              if (member.type == MemberType.universityStudent) {
                                universityCount++;
                              } else if (member.type == MemberType.graduate) {
                                graduateCount++;
                              }
                            }
                          }

                          return Row(
                            children: [
                              Expanded(
                                child: _buildStatCard(
                                  context,
                                  l10n.totalAttendance,
                                  totalAttendance.toString(),
                                  Icons.people_rounded,
                                  AppColors.primary,
                                  context.primarySoftColor,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildStatCard(
                                  context,
                                  l10n.universityStudents,
                                  universityCount.toString(),
                                  Icons.school_rounded,
                                  AppColors.emerald,
                                  context.emeraldSoftColor,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildStatCard(
                                  context,
                                  l10n.graduates,
                                  graduateCount.toString(),
                                  Icons.work_rounded,
                                  AppColors.amber,
                                  context.amberSoftColor,
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 26),

                  // Quick Actions
                  Text(
                    l10n.quickActions,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: context.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _buildActionButton(
                          context,
                          l10n.scanQr,
                          Icons.qr_code_scanner_rounded,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const QrScannerScreen(),
                              ),
                            ).then(
                              (value) {
                                context.read<MemberBloc>().add(LoadMembers());
                              },
                            );
                          },
                          AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildActionButton(
                          context,
                          l10n.codeCheckin,
                          Icons.pin_rounded,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const CodeCheckinScreen(),
                              ),
                            ).then(
                              (value) {
                                context.read<MemberBloc>().add(LoadMembers());
                              },
                            );
                          },
                          AppColors.primaryLight,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildActionButton(
                          context,
                          l10n.manualCheckin,
                          Icons.edit_note_rounded,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const ManualCheckinScreen(),
                              ),
                            ).then(
                              (value) {
                                context.read<MemberBloc>().add(LoadMembers());
                              },
                            );
                          },
                          AppColors.emerald,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildActionButton(
                          context,
                          l10n.addMember,
                          Icons.person_add_rounded,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AddMemberScreen(),
                              ),
                            ).then(
                              (value) {
                                context.read<MemberBloc>().add(LoadMembers());
                              },
                            );
                          },
                          AppColors.amber,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 26),

                  // Recently Registered
                  Text(
                    l10n.recentlyRegistered,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: context.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),

                  BlocBuilder<AttendanceBloc, AttendanceState>(
                    builder: (context, attendanceState) {
                      if (attendanceState is AttendanceLoaded) {
                        final weekAttendance = attendanceState.attendanceList
                            .where((a) => MeetingDateUtils.isSameMeetingWeek(
                                a.checkInTime, currentFriday))
                            .toList();

                        if (weekAttendance.isEmpty) {
                          return _buildEmptyRecentList();
                        }

                        return BlocBuilder<MemberBloc, MemberState>(
                          builder: (context, memberState) {
                            if (memberState is MemberLoaded) {
                              final memberById = {
                                for (final m in memberState.members) m.id: m,
                              };
                              return ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: weekAttendance.length,
                                itemBuilder: (context, index) {
                                  final attendance = weekAttendance[index];
                                  final member =
                                      memberById[attendance.memberId] ??
                                          Member(
                                            id: '',
                                            firstName: l10n.unknown,
                                            lastName: '',
                                            code: '',
                                            type: MemberType.universityStudent,
                                            createdAt: DateTime.now(),
                                          );
                                  return _buildRecentMemberCard(
                                      member, attendance);
                                },
                              );
                            }
                            return _buildEmptyRecentList();
                          },
                        );
                      }
                      return _buildEmptyRecentList();
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: context.surfaceColor,
          border: Border(top: BorderSide(color: context.borderColor)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          elevation: 0,
          backgroundColor: Colors.transparent,
          onTap: (index) async {
            if (index == 0) {
              setState(() => _selectedIndex = 0);
              return;
            }
            Widget? destination;
            if (index == 1) {
              destination = const WeeklyAttendanceSheetScreen();
            } else if (index == 2) {
              destination = const QrScannerScreen();
            } else if (index == 3) {
              destination = const ReportsScreen();
            } else if (index == 4) {
              destination = const SettingsScreen();
            }
            if (destination != null) {
              setState(() => _selectedIndex = index);
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => destination!),
              );
              if (mounted) {
                setState(() => _selectedIndex = 0);
              }
            } else {
              setState(() => _selectedIndex = index);
            }
          },
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_rounded),
              label: l10n.navHome,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.event_rounded),
              label: l10n.navMeetings,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.qr_code_scanner_rounded),
              label: l10n.navScan,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.bar_chart_rounded),
              label: l10n.navReports,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.settings_rounded),
              label: l10n.navSettings,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
    Color softColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.borderColor),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: softColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: context.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: context.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String label,
    IconData icon,
    VoidCallback onTap,
    Color color,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 18),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.28),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              Icon(icon, color: Colors.white, size: 28),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyRecentList() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.primarySoftColor,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.people_outline_rounded,
              size: 32,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            context.l10n.noRegisteredYet,
            style: TextStyle(
              color: context.textSecondary,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentMemberCard(Member member, Attendance attendance) {
    final l10n = context.l10n;
    final timeFormat = DateFormat('HH:mm', l10n.localeName);
    final formattedTime = timeFormat.format(attendance.checkInTime);
    final isStudent = member.type == MemberType.universityStudent;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: member.id.isEmpty
            ? null
            : () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        MemberProfileScreen(memberId: member.id),
                  ),
                );
              },
        leading: MemberAvatar(
          member: member,
          radius: 22,
          iconSize: 20,
        ),
        title: Text(
          member.fullName,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: context.textPrimary,
          ),
        ),
        subtitle: Text(
          '${isStudent ? l10n.university : l10n.graduate} • $formattedTime',
          style: TextStyle(color: context.textSecondary),
        ),
        trailing: const Icon(
          Icons.check_circle_rounded,
          color: AppColors.emerald,
        ),
      ),
    );
  }
}
