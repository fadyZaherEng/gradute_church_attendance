import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../blocs/attendance/attendance_bloc.dart';
import '../blocs/locale/locale_cubit.dart';
import '../blocs/member/member_bloc.dart';
import '../l10n/l10n_extension.dart';
import '../models/member.dart';
import '../models/attendance.dart';
import 'add_member_screen.dart';
import 'manual_checkin_screen.dart';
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
    final now = DateTime.now();
    final dateFormatter = DateFormat('EEEE, MMMM d, y', l10n.localeName);
    final formattedDate = dateFormatter.format(now);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    Theme.of(context).colorScheme.primary.withOpacity(0.8),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: const Color(0xFFF5B942).withOpacity(0.8),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.18),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12.5),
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
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${l10n.fridayMeeting} - $formattedDate',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withOpacity(0.9),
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
                          color: Colors.white.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.35),
                          ),
                        ),
                        child: Text(
                          l10n.shortSwitchLabel,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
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
                              // Calculate counts from today's attendance
                              final today = DateTime.now();
                              final todayStr = '${today.year}-${today.month}-${today.day}';

                              final todayAttendance = attendanceState is AttendanceLoaded
                                  ? attendanceState.attendanceList.where((a) {
                                      final dateStr = '${a.checkInTime.year}-${a.checkInTime.month}-${a.checkInTime.day}';
                                      return dateStr == todayStr;
                                    }).toList()
                                  : <Attendance>[];

                              final memberById = {
                                for (final m in memberState.members) m.id: m,
                              };

                              for (final a in todayAttendance) {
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
                                    Icons.people,
                                    Colors.blue,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildStatCard(
                                    context,
                                    l10n.universityStudents,
                                    universityCount.toString(),
                                    Icons.school,
                                    Colors.green,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildStatCard(
                                    context,
                                    l10n.graduates,
                                    graduateCount.toString(),
                                    Icons.work,
                                    Colors.orange,
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    // Quick Actions
                    Text(
                      l10n.quickActions,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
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
                            Icons.qr_code_scanner,
                            () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const QrScannerScreen(),
                                ),
                              );
                            },
                            Colors.purple,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildActionButton(
                            context,
                            l10n.manualCheckin,
                            Icons.edit_note,
                            () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const ManualCheckinScreen(),
                                ),
                              );
                            },
                            Colors.teal,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildActionButton(
                            context,
                            l10n.addMember,
                            Icons.person_add,
                            () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const AddMemberScreen(),
                                ),
                              );
                            },
                            Colors.indigo,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Recently Registered
                    Text(
                      l10n.recentlyRegistered,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),

                    BlocBuilder<AttendanceBloc, AttendanceState>(
                      builder: (context, attendanceState) {
                        if (attendanceState is AttendanceLoaded) {
                          final today = DateTime.now();
                          final todayAttendance = attendanceState.attendanceList.where((a) {
                            final dateStr = '${a.checkInTime.year}-${a.checkInTime.month}-${a.checkInTime.day}';
                            final todayStr = '${today.year}-${today.month}-${today.day}';
                            return dateStr == todayStr;
                          }).toList();

                          if (todayAttendance.isEmpty) {
                            return _buildEmptyRecentList();
                          }

                          return BlocBuilder<MemberBloc, MemberState>(
                            builder: (context, memberState) {
                              if (memberState is MemberLoaded) {
                                return ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: todayAttendance.length,
                                  itemBuilder: (context, index) {
                                    final attendance = todayAttendance[index];
                                    final member = memberState.members.firstWhere(
                                      (m) => m.id == attendance.memberId,
                                      orElse: () => memberState.members.isNotEmpty
                                          ? memberState.members.first
                                          : Member(
                                              id: '',
                                              firstName: l10n.unknown,
                                              lastName: '',
                                              code: '',
                                              type: MemberType.universityStudent,
                                              createdAt: DateTime.now(),
                                            ),
                                    );
                                    return _buildRecentMemberCard(member, attendance);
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
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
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
            icon: const Icon(Icons.home),
            label: l10n.navHome,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.event),
            label: l10n.navMeetings,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.qr_code_scanner),
            label: l10n.navScan,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.bar_chart),
            label: l10n.navReports,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings),
            label: l10n.navSettings,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color.withOpacity(0.8),
                ),
            textAlign: TextAlign.center,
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyRecentList() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.people_outline,
              size: 48,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 12),
            Text(
              context.l10n.noRegisteredYet,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentMemberCard(Member member, Attendance attendance) {
    final l10n = context.l10n;
    final timeFormat = DateFormat('HH:mm', l10n.localeName);
    final formattedTime = timeFormat.format(attendance.checkInTime);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: member.type == MemberType.universityStudent
              ? Colors.green.withOpacity(0.2)
              : Colors.orange.withOpacity(0.2),
          child: Icon(
            member.type == MemberType.universityStudent
                ? Icons.school
                : Icons.work,
            color: member.type == MemberType.universityStudent
                ? Colors.green
                : Colors.orange,
          ),
        ),
        title: Text(member.fullName),
        subtitle: Text(
          '${member.type == MemberType.universityStudent ? l10n.university : l10n.graduate} - $formattedTime',
        ),
        trailing: Icon(
          Icons.check_circle,
          color: Colors.green,
        ),
      ),
    );
  }
}
