import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/attendance/attendance_bloc.dart';
import '../blocs/member/member_bloc.dart';
import '../l10n/l10n_extension.dart';
import '../models/attendance.dart';
import '../models/member.dart';
import '../utils/meeting_date_utils.dart';
import 'member_profile_screen.dart';

class ManualCheckinScreen extends StatefulWidget {
  const ManualCheckinScreen({super.key});

  @override
  State<ManualCheckinScreen> createState() => _ManualCheckinScreenState();
}

class _ManualCheckinScreenState extends State<ManualCheckinScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    context.read<MemberBloc>().add(LoadMembers());
    context.read<AttendanceBloc>().add(LoadAttendance());
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.manualCheckinTitle),
        actions: [
          IconButton(
            tooltip: l10n.deleteAllMembers,
            icon: const Icon(Icons.delete_sweep_rounded, color: Colors.red),
            onPressed: _confirmDeleteAllMembers,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n.universityStudents),
            Tab(text: l10n.graduates),
          ],
        ),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: l10n.searchByNameCodePhone,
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
                filled: true,
                fillColor: Colors.grey[100],
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
            ),
          ),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildMemberList(MemberType.universityStudent),
                _buildMemberList(MemberType.graduate),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberList(MemberType type) {
    final l10n = context.l10n;
    return BlocBuilder<MemberBloc, MemberState>(
      builder: (context, state) {
        if (state is MemberLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is MemberError) {
          return Center(
            child: Text(
              l10n.errorWithMessage(state.message),
              style: TextStyle(color: Colors.red[700]),
            ),
          );
        }

        if (state is MemberLoaded) {
          final filteredMembers = state.members.where((member) {
            if (member.type != type) return false;

            final query = _searchQuery;
            if (query.isEmpty) return true;

            return member.firstName.toLowerCase().contains(query) ||
                member.lastName.toLowerCase().contains(query) ||
                member.code.toLowerCase().contains(query) ||
                (member.phone?.contains(query) ?? false);
          }).toList();

          if (filteredMembers.isEmpty) {
            final typeLabel = type == MemberType.universityStudent
                ? l10n.universityStudents
                : l10n.graduates;
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.search_off,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _searchQuery.isEmpty
                        ? l10n.noMembersOfType(typeLabel)
                        : l10n.noResults,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: filteredMembers.length,
            itemBuilder: (context, index) {
              final member = filteredMembers[index];
              return _buildMemberCard(member);
            },
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildMemberCard(Member member) {
    final l10n = context.l10n;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MemberProfileScreen(memberId: member.id),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Avatar
            CircleAvatar(
              radius: 28,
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
            const SizedBox(width: 16),

            // Member Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.fullName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.codeLabel(member.code),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (member.type == MemberType.universityStudent &&
                      member.group != null)
                    Text(
                      '${l10n.university} - ${member.group}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    )
                  else
                    Text(
                      member.type == MemberType.universityStudent
                          ? l10n.university
                          : l10n.graduate,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                ],
              ),
            ),

            // Register Button
            BlocBuilder<AttendanceBloc, AttendanceState>(
              builder: (context, attendanceState) {
                final currentFriday = MeetingDateUtils.getFridayForDate();
                final alreadyCheckedIn = attendanceState is AttendanceLoaded
                    ? attendanceState.attendanceList.any(
                        (a) =>
                            a.memberId == member.id &&
                            MeetingDateUtils.isSameMeetingWeek(
                                a.checkInTime, currentFriday),
                      )
                    : AttendanceBloc.isCheckedInOnDate(
                        member.id, currentFriday);

                if (alreadyCheckedIn) {
                  return OutlinedButton.icon(
                    onPressed: () => _showAlreadyCheckedInDialog(member),
                    icon: const Icon(Icons.check_circle_rounded, size: 18),
                    label: Text(l10n.present),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.green,
                      side: const BorderSide(color: Colors.green),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                }

                return ElevatedButton(
                  onPressed: () {
                    _registerAttendance(member);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(l10n.register),
                );
              },
            ),
            const SizedBox(width: 4),
            IconButton(
              tooltip: l10n.deleteMember,
              icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
              onPressed: () => _confirmDeleteMember(member),
            ),
          ],
        ),
        ),
      ),
    );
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
            },
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteAllMembers() {
    final memberState = context.read<MemberBloc>().state;
    if (memberState is! MemberLoaded || memberState.members.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.noMembers)),
      );
      return;
    }

    final l10n = context.l10n;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.delete_forever_rounded,
          color: Colors.red,
          size: 44,
        ),
        title: Text(l10n.deleteAllMembers),
        content: Text(
          l10n.deleteAllConfirm,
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
              context.read<MemberBloc>().add(DeleteAllMembers());
              context.read<AttendanceBloc>().add(LoadAttendance());
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.allMembersDeleted)),
              );
            },
            child: Text(l10n.deleteAllMembers),
          ),
        ],
      ),
    );
  }

  void _registerAttendance(Member member) {
    final now = DateTime.now();
    final currentFriday = MeetingDateUtils.getFridayForDate(now);
    if (AttendanceBloc.isCheckedInOnDate(member.id, currentFriday)) {
      _showAlreadyCheckedInDialog(member);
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
    _showAttendanceSuccessDialog(member);
  }

  void _showAlreadyCheckedInDialog(Member member) {
    final l10n = context.l10n;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.info_outline,
          color: Colors.orange,
          size: 48,
        ),
        title: Text(l10n.present),
        content: Text(
          l10n.alreadyCheckedInToday(member.fullName),
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }

  void _showAttendanceSuccessDialog(Member member) {
    final l10n = context.l10n;
    final typeLabel = member.type == MemberType.universityStudent
        ? l10n.university
        : l10n.graduate;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.check_circle,
          color: Colors.green,
          size: 48,
        ),
        title: Text(l10n.checkInSuccessTitle),
        content: Text(
          l10n.checkInSuccessMessage(member.fullName, typeLabel),
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }
}
