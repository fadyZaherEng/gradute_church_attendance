import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../blocs/attendance/attendance_bloc.dart';
import '../blocs/member/member_bloc.dart';
import '../l10n/l10n_extension.dart';
import '../models/attendance.dart';
import '../models/member.dart';
import '../theme/app_theme.dart';
import '../utils/meeting_date_utils.dart';

class MemberProfileScreen extends StatefulWidget {
  final String memberId;

  const MemberProfileScreen({super.key, required this.memberId});

  @override
  State<MemberProfileScreen> createState() => _MemberProfileScreenState();
}

class _MemberProfileScreenState extends State<MemberProfileScreen> {
  @override
  void initState() {
    super.initState();
    final attendanceState = context.read<AttendanceBloc>().state;
    if (attendanceState is! AttendanceLoaded) {
      context.read<AttendanceBloc>().add(LoadAttendance());
    }
  }

  Future<void> _launchWhatsApp(String phone) async {
    final whatsappUrl = 'https://wa.me/$phone';
    final uri = Uri.parse(whatsappUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.unableToOpenWhatsApp)),
        );
      }
    }
  }

  void _confirmDeleteMember(Member member) {
    final l10n = context.l10n;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.warning_amber_rounded,
          color: Colors.red,
          size: 44,
        ),
        title: Text(l10n.deleteMember),
        content: Text(
          l10n.deleteMemberConfirm(member.fullName),
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<MemberBloc>().add(DeleteMember(member.id));
              context.read<AttendanceBloc>().add(LoadAttendance());
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.memberDeleted)),
              );
              Navigator.pop(context);
            },
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }

  void _showQRCode(Member member) {
    final l10n = context.l10n;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.memberQrCode),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: QrImageView(
                data: member.code,
                version: QrVersions.auto,
                size: 200,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              member.code,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  List<DateTime> _getTrackedFridays(
    Member member,
    List<Attendance> allAttendance,
  ) {
    final latestFriday = MeetingDateUtils.getFridayForDate();
    var firstFriday = MeetingDateUtils.getFridayForDate(member.createdAt);

    for (final a in allAttendance) {
      if (a.memberId == member.id) {
        final f = MeetingDateUtils.getFridayForDate(a.checkInTime);
        if (f.isBefore(firstFriday)) firstFriday = f;
      }
    }

    return MeetingDateUtils.getFridaysInRange(firstFriday, latestFriday)
        .reversed
        .toList();
  }

  double _calculateAttendancePercentage(
    List<DateTime> fridays,
    List<Attendance> memberAttendance,
  ) {
    if (fridays.isEmpty) return 0.0;
    final presentCount = fridays
        .where((f) => memberAttendance
            .any((a) => MeetingDateUtils.isSameMeetingWeek(a.checkInTime, f)))
        .length;
    return (presentCount / fridays.length) * 100;
  }

  int _calculateConsecutiveAbsences(
    List<DateTime> fridays,
    List<Attendance> memberAttendance,
  ) {
    var count = 0;
    for (final f in fridays) {
      final isPresent = memberAttendance
          .any((a) => MeetingDateUtils.isSameMeetingWeek(a.checkInTime, f));
      if (isPresent) break;
      count++;
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.memberProfileTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code),
            onPressed: () {
              final state = context.read<MemberBloc>().state;
              if (state is MemberLoaded && state.members.isNotEmpty) {
                final member = state.members.firstWhere(
                  (m) => m.id == widget.memberId,
                  orElse: () => state.members.first,
                );
                _showQRCode(member);
              }
            },
          ),
          IconButton(
            tooltip: l10n.deleteMember,
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
            onPressed: () {
              final state = context.read<MemberBloc>().state;
              if (state is MemberLoaded && state.members.isNotEmpty) {
                final member = state.members.firstWhere(
                  (m) => m.id == widget.memberId,
                  orElse: () => state.members.first,
                );
                _confirmDeleteMember(member);
              }
            },
          ),
        ],
      ),
      body: BlocBuilder<MemberBloc, MemberState>(
        builder: (context, memberState) {
          if (memberState is MemberLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (memberState is MemberError) {
            return Center(
              child: Text(l10n.errorWithMessage(memberState.message)),
            );
          }

          if (memberState is MemberLoaded) {
            if (memberState.members.isEmpty) {
              return Center(child: Text(l10n.noMembers));
            }
            final member = memberState.members.firstWhere(
              (m) => m.id == widget.memberId,
              orElse: () => memberState.members.first,
            );

            return BlocBuilder<AttendanceBloc, AttendanceState>(
              builder: (context, attendanceState) {
                final allAttendance = attendanceState is AttendanceLoaded
                    ? attendanceState.attendanceList
                    : <Attendance>[];
                final memberAttendance = allAttendance
                    .where((a) => a.memberId == member.id)
                    .toList();
                final trackedFridays =
                    _getTrackedFridays(member, allAttendance);

                final attendancePercentage = _calculateAttendancePercentage(
                    trackedFridays, memberAttendance);
                final consecutiveAbsences = _calculateConsecutiveAbsences(
                    trackedFridays, memberAttendance);

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Member Info Card
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              CircleAvatar(
                                radius: 50,
                                backgroundColor:
                                    member.type == MemberType.universityStudent
                                        ? Colors.green.withOpacity(0.2)
                                        : Colors.orange.withOpacity(0.2),
                                child: Icon(
                                  member.type == MemberType.universityStudent
                                      ? Icons.school
                                      : Icons.work,
                                  size: 50,
                                  color: member.type ==
                                          MemberType.universityStudent
                                      ? Colors.green
                                      : Colors.orange,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                member.fullName,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                member.type == MemberType.universityStudent
                                    ? l10n.university
                                    : l10n.graduate,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 8),
                              if (member.phone != null)
                                Text(
                                  member.phone!,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[500],
                                  ),
                                ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  _buildInfoChip(
                                    Icons.code,
                                    l10n.code,
                                    member.code,
                                  ),
                                  if (member.dateOfBirth != null)
                                    _buildInfoChip(
                                      Icons.cake,
                                      l10n.birthDate,
                                      DateFormat('yyyy-MM-dd')
                                          .format(member.dateOfBirth!),
                                    ),
                                ],
                              ),
                              if (member.type ==
                                  MemberType.universityStudent) ...[
                                const SizedBox(height: 8),
                                if (member.college != null)
                                  Text(
                                    l10n.collegeValue(member.college!),
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                if (member.academicYear != null)
                                  Text(
                                    l10n.academicYearValue(
                                        member.academicYear!),
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                              ] else ...[
                                const SizedBox(height: 8),
                                if (member.specialization != null)
                                  Text(
                                    l10n.specializationValue(
                                        member.specialization!),
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                if (member.occupation != null)
                                  Text(
                                    l10n.occupationValue(member.occupation!),
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Attendance Summary
                      Text(
                        l10n.attendanceSummary,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              l10n.attendancePercentage,
                              '${attendancePercentage.toStringAsFixed(0)}%',
                              Icons.pie_chart,
                              Colors.blue,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              l10n.consecutiveAbsences,
                              consecutiveAbsences.toString(),
                              Icons.event_busy,
                              Colors.red,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Action Buttons
                      Text(
                        l10n.actions,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (member.phone != null)
                        _buildActionButton(
                          l10n.shareQrWhatsApp,
                          Icons.message,
                          Colors.green,
                          () => _launchWhatsApp(member.phone!),
                        ),
                      const SizedBox(height: 8),
                      _buildActionButton(
                        l10n.contactForFollowUp,
                        Icons.phone,
                        Colors.blue,
                        () => _launchWhatsApp(member.phone ?? ''),
                      ),
                      const SizedBox(height: 8),
                      _buildActionButton(
                        l10n.resendMembershipCard,
                        Icons.card_membership,
                        Colors.purple,
                        () => _showQRCode(member),
                      ),
                      const SizedBox(height: 24),

                      // Recent Meetings Log
                      Text(
                        l10n.recentMeetingsLog,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (trackedFridays.isEmpty)
                        Center(
                          child: Text(l10n.noAttendanceHistory),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: trackedFridays.length,
                          itemBuilder: (context, index) {
                            final friday = trackedFridays[index];
                            Attendance? record;
                            for (final a in memberAttendance) {
                              if (MeetingDateUtils.isSameMeetingWeek(
                                  a.checkInTime, friday)) {
                                record = a;
                                break;
                              }
                            }
                            return _buildMeetingStatusCard(friday, record);
                          },
                        ),
                    ],
                  ),
                );
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.grey[600]),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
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

  Widget _buildActionButton(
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
            Icon(Icons.arrow_forward_ios, color: color, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildMeetingStatusCard(DateTime friday, Attendance? attendance) {
    final l10n = context.l10n;
    final dateFormat = DateFormat('EEEE, yyyy-MM-dd', l10n.localeName);
    final formattedDate = dateFormat.format(friday);
    final isPresent = attendance != null;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              isPresent ? AppColors.emeraldSoft : AppColors.dangerSoft,
          child: Icon(
            isPresent ? Icons.check_rounded : Icons.close_rounded,
            color: isPresent ? AppColors.emerald : AppColors.danger,
          ),
        ),
        title: Text(
          isPresent ? l10n.present : l10n.absent,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: isPresent ? AppColors.emerald : AppColors.danger,
          ),
        ),
        subtitle: Text(formattedDate),
        trailing: isPresent
            ? Icon(
                attendance.method == AttendanceMethod.qrCode
                    ? Icons.qr_code_rounded
                    : Icons.edit_rounded,
                color: AppColors.textMuted,
              )
            : null,
      ),
    );
  }
}
