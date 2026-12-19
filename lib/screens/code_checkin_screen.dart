import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/attendance/attendance_bloc.dart';
import '../blocs/member/member_bloc.dart';
import '../l10n/l10n_extension.dart';
import '../models/attendance.dart';
import '../models/member.dart';
import '../theme/app_theme.dart';
import '../utils/meeting_date_utils.dart';
import 'member_profile_screen.dart';

class CodeCheckinScreen extends StatefulWidget {
  const CodeCheckinScreen({super.key});

  @override
  State<CodeCheckinScreen> createState() => _CodeCheckinScreenState();
}

class _CodeCheckinScreenState extends State<CodeCheckinScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  String _enteredCode = '';

  @override
  void initState() {
    super.initState();
    context.read<MemberBloc>().add(LoadMembers());
    context.read<AttendanceBloc>().add(LoadAttendance());
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Member? _findMemberByCode(List<Member> members, String code) {
    final normalized = code.trim();
    if (normalized.isEmpty) return null;
    for (final m in members) {
      if (m.code == normalized) return m;
    }
    return null;
  }

  Future<void> _submitCode() async {
    if (!_formKey.currentState!.validate()) return;

    final l10n = context.l10n;
    final code = _codeController.text.trim();
    final memberState = context.read<MemberBloc>().state;

    if (memberState is! MemberLoaded) return;

    final member = _findMemberByCode(memberState.members, code);
    if (member == null) {
      await _showDialog(
        icon: Icons.error_outline_rounded,
        color: AppColors.danger,
        title: l10n.noResults,
        message: l10n.memberNotFound(code),
      );
      return;
    }

    final now = DateTime.now();
    final currentFriday = MeetingDateUtils.getFridayForDate(now);
    final attendanceState = context.read<AttendanceBloc>().state;
    final alreadyCheckedIn = attendanceState is AttendanceLoaded
        ? attendanceState.attendanceList.any(
            (a) =>
                a.memberId == member.id &&
                MeetingDateUtils.isSameMeetingWeek(
                    a.checkInTime, currentFriday),
          )
        : AttendanceBloc.isCheckedInOnDate(member.id, currentFriday);

    if (alreadyCheckedIn) {
      await _showDialog(
        icon: Icons.info_outline_rounded,
        color: AppColors.amber,
        title: l10n.present,
        message: l10n.alreadyCheckedInToday(member.fullName),
      );
      return;
    }

    final attendance = Attendance(
      id: now.millisecondsSinceEpoch.toString(),
      memberId: member.id,
      meetingId: MeetingDateUtils.meetingIdForDate(currentFriday),
      checkInTime: DateTime(
        currentFriday.year,
        currentFriday.month,
        currentFriday.day,
        now.hour,
        now.minute,
      ),
      method: AttendanceMethod.manual,
    );

    context.read<AttendanceBloc>().add(AddAttendance(attendance));

    final typeLabel = member.type == MemberType.universityStudent
        ? l10n.university
        : l10n.graduate;

    await _showDialog(
      icon: Icons.check_circle_rounded,
      color: AppColors.emerald,
      title: l10n.checkInSuccessTitle,
      message: l10n.checkInSuccessMessage(member.fullName, typeLabel),
    );

    if (mounted) {
      _codeController.clear();
      setState(() => _enteredCode = '');
    }
  }

  Future<void> _showDialog({
    required IconData icon,
    required Color color,
    required String title,
    required String message,
  }) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(icon, color: color, size: 48),
        title: Text(title),
        content: Text(message, textAlign: TextAlign.center),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(context.l10n.ok),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currentFriday = MeetingDateUtils.getFridayForDate();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.codeCheckinTitle),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: const BoxDecoration(
                          color: AppColors.primarySoft,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.pin_rounded,
                          size: 36,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        l10n.enterMemberCode,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 18),
                      TextFormField(
                        controller: _codeController,
                        autofocus: true,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 3,
                        ),
                        decoration: InputDecoration(
                          hintText: l10n.enterCodeHint,
                          prefixIcon: const Icon(Icons.tag_rounded),
                          suffixIcon: _enteredCode.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear_rounded),
                                  onPressed: () {
                                    _codeController.clear();
                                    setState(() => _enteredCode = '');
                                  },
                                )
                              : null,
                        ),
                        onChanged: (value) {
                          setState(() => _enteredCode = value.trim());
                        },
                        onFieldSubmitted: (_) => _submitCode(),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return l10n.codeRequired;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),
                      ElevatedButton.icon(
                        onPressed: _submitCode,
                        icon: const Icon(Icons.check_circle_outline_rounded),
                        label: Text(l10n.register),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.emerald,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Live Member Preview when code matches
              BlocBuilder<MemberBloc, MemberState>(
                builder: (context, memberState) {
                  if (memberState is! MemberLoaded || _enteredCode.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  final matched =
                      _findMemberByCode(memberState.members, _enteredCode);
                  if (matched == null) {
                    return const SizedBox.shrink();
                  }

                  final isStudent =
                      matched.type == MemberType.universityStudent;

                  return BlocBuilder<AttendanceBloc, AttendanceState>(
                    builder: (context, attendanceState) {
                      final isPresent = attendanceState is AttendanceLoaded
                          ? attendanceState.attendanceList.any(
                              (a) =>
                                  a.memberId == matched.id &&
                                  MeetingDateUtils.isSameMeetingWeek(
                                      a.checkInTime, currentFriday),
                            )
                          : AttendanceBloc.isCheckedInOnDate(
                              matched.id, currentFriday);

                      return Card(
                        child: ListTile(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    MemberProfileScreen(memberId: matched.id),
                              ),
                            );
                          },
                          leading: CircleAvatar(
                            backgroundColor: isStudent
                                ? AppColors.emeraldSoft
                                : AppColors.amberSoft,
                            child: Icon(
                              isStudent
                                  ? Icons.school_rounded
                                  : Icons.work_rounded,
                              color: isStudent
                                  ? AppColors.emerald
                                  : AppColors.amber,
                            ),
                          ),
                          title: Text(
                            matched.fullName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          subtitle: Text(
                            '${isStudent ? l10n.university : l10n.graduate} • ${l10n.codeLabel(matched.code)}',
                          ),
                          trailing: isPresent
                              ? Chip(
                                  label: Text(
                                    l10n.present,
                                    style: const TextStyle(
                                      color: AppColors.emerald,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  backgroundColor: AppColors.emeraldSoft,
                                  side: BorderSide.none,
                                )
                              : const Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 16,
                                  color: AppColors.textMuted,
                                ),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
