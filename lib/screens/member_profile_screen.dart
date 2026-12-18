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
    context.read<AttendanceBloc>().add(LoadAttendanceByMember(widget.memberId));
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

  double _calculateAttendancePercentage(List<Attendance> attendanceList) {
    if (attendanceList.isEmpty) return 0.0;
    // TODO: Calculate based on total meetings
    return attendanceList.length.toDouble();
  }

  int _calculateConsecutiveAbsences(List<Attendance> attendanceList) {
    // TODO: Calculate consecutive absences
    return 0;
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
                List<Attendance> attendanceList = [];
                if (attendanceState is AttendanceLoaded) {
                  attendanceList = attendanceState.attendanceList;
                }

                final attendancePercentage =
                    _calculateAttendancePercentage(attendanceList);
                final consecutiveAbsences =
                    _calculateConsecutiveAbsences(attendanceList);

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
                      if (attendanceList.isEmpty)
                        Center(
                          child: Text(l10n.noAttendanceHistory),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: attendanceList.length,
                          itemBuilder: (context, index) {
                            final attendance = attendanceList[index];
                            return _buildAttendanceCard(attendance);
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

  Widget _buildAttendanceCard(Attendance attendance) {
    final l10n = context.l10n;
    final dateFormat = DateFormat('yyyy-MM-dd', l10n.localeName);
    final timeFormat = DateFormat('HH:mm', l10n.localeName);
    final formattedDate = dateFormat.format(attendance.checkInTime);
    final formattedTime = timeFormat.format(attendance.checkInTime);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Colors.green,
          child: Icon(Icons.check, color: Colors.white),
        ),
        title: Text(l10n.present),
        subtitle: Text('$formattedDate - $formattedTime'),
        trailing: Icon(
          attendance.method == AttendanceMethod.qrCode
              ? Icons.qr_code
              : Icons.edit,
          color: Colors.grey[600],
        ),
      ),
    );
  }
}
