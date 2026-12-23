import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/locale/locale_cubit.dart';
import '../blocs/theme/theme_cubit.dart';
import '../l10n/l10n_extension.dart';
import '../models/member.dart';
import '../services/hive_service.dart';
import '../theme/app_theme.dart';
import '../utils/meeting_date_utils.dart';
import '../widgets/member_avatar.dart';
import 'admin_panel_screen.dart';
import 'login_screen.dart';
import 'member_profile_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currentLocale = context.watch<LocaleCubit>().state;
    final themeMode = context.watch<ThemeCubit>().state;
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system && context.isDark);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // App Brand Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.appTitle,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.appSubtitle,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Appearance Section
          Text(
            l10n.appearance,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Card(
            child: SwitchListTile(
              secondary: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: context.primarySoftColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                  color: isDark ? AppColors.gold : AppColors.primary,
                ),
              ),
              title: Text(
                l10n.darkMode,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                l10n.darkModeSubtitle,
                style: TextStyle(color: context.textSecondary, fontSize: 12),
              ),
              value: isDark,
              onChanged: (value) {
                context.read<ThemeCubit>().toggleDarkMode(value);
              },
            ),
          ),
          const SizedBox(height: 16),

          // Language Section
          Text(
            l10n.language,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                RadioListTile<String>(
                  title: Text(l10n.arabic),
                  value: 'ar',
                  groupValue: currentLocale.languageCode,
                  onChanged: (value) {
                    if (value != null) {
                      context.read<LocaleCubit>().setLocale(Locale(value));
                    }
                  },
                ),
                const Divider(height: 1),
                RadioListTile<String>(
                  title: Text(l10n.english),
                  value: 'en',
                  groupValue: currentLocale.languageCode,
                  onChanged: (value) {
                    if (value != null) {
                      context.read<LocaleCubit>().setLocale(Locale(value));
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Top 3 Ideal Members Button
          Card(
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: context.isDark
                      ? AppColors.amberSoftDark
                      : AppColors.goldSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: AppColors.gold,
                ),
              ),
              title: Text(
                l10n.topMembersTitle,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                l10n.topMembersSubtitle,
                style: TextStyle(color: context.textSecondary, fontSize: 12),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: AppColors.textMuted,
              ),
              onTap: () => _showTopMembers(context),
            ),
          ),
          const SizedBox(height: 16),

          // Admin Panel Shortcut
          Card(
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.admin_panel_settings_rounded,
                  color: AppColors.primary,
                ),
              ),
              title: Text(
                l10n.adminPanelTitle,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: AppColors.textMuted,
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AdminPanelScreen(),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // Logout Button
          Card(
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.dangerSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  color: AppColors.danger,
                ),
              ),
              title: Text(
                l10n.logout,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.danger,
                ),
              ),
              onTap: () => _confirmLogout(context),
            ),
          ),
        ],
      ),
    );
  }

  void _showTopMembers(BuildContext context) {
    final l10n = context.l10n;
    final topMembers = _getTopMembersByAttendance(limit: 3);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: context.borderColor,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: context.isDark
                            ? AppColors.amberSoftDark
                            : AppColors.goldSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.emoji_events_rounded,
                        color: AppColors.gold,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.topMembersTitle,
                            style: Theme.of(sheetContext)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.topMembersSubtitle,
                            style: Theme.of(sheetContext)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: context.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (topMembers.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: Column(
                      children: [
                        Icon(
                          Icons.event_busy_rounded,
                          size: 48,
                          color: context.textMuted,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          l10n.topMembersEmpty,
                          style: TextStyle(color: context.textSecondary),
                        ),
                      ],
                    ),
                  )
                else
                  ...List.generate(topMembers.length, (index) {
                    final entry = topMembers[index];
                    final member = entry.member;
                    final rank = index + 1;
                    final medalColor = switch (rank) {
                      1 => const Color(0xFFF0B43C),
                      2 => const Color(0xFF94A3B8),
                      _ => const Color(0xFFCD7F32),
                    };
                    final isStudent =
                        member.type == MemberType.universityStudent;

                    return Container(
                      margin: EdgeInsets.only(
                        bottom: index == topMembers.length - 1 ? 0 : 10,
                      ),
                      decoration: BoxDecoration(
                        color: context.bgColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: rank == 1
                              ? medalColor.withOpacity(0.55)
                              : context.borderColor,
                          width: rank == 1 ? 1.5 : 1,
                        ),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        leading: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: medalColor.withOpacity(0.18),
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '$rank',
                                style: TextStyle(
                                  color: medalColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            MemberAvatar(member: member, radius: 22),
                          ],
                        ),
                        title: Text(
                          member.fullName,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          isStudent ? l10n.university : l10n.graduate,
                          style: TextStyle(
                            color: context.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: context.primarySoftColor,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            l10n.attendanceCount(entry.count),
                            style: TextStyle(
                              color: context.isDark
                                  ? AppColors.gold
                                  : AppColors.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        onTap: () {
                          Navigator.pop(sheetContext);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  MemberProfileScreen(memberId: member.id),
                            ),
                          );
                        },
                      ),
                    );
                  }),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    child: Text(l10n.close),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<_TopMemberEntry> _getTopMembersByAttendance({int limit = 3}) {
    final membersById = <String, Member>{
      for (final member in HiveService.membersBox.values) member.id: member,
    };

    final attendedWeeksByMember = <String, Set<String>>{};
    for (final record in HiveService.attendanceBox.values) {
      if (!membersById.containsKey(record.memberId)) continue;
      final weekId = MeetingDateUtils.meetingIdForDate(record.checkInTime);
      attendedWeeksByMember
          .putIfAbsent(record.memberId, () => <String>{})
          .add(weekId);
    }

    final entries = attendedWeeksByMember.entries
        .map(
          (e) => _TopMemberEntry(
            member: membersById[e.key]!,
            count: e.value.length,
          ),
        )
        .toList();

    entries.sort((a, b) {
      final countCompare = b.count.compareTo(a.count);
      if (countCompare != 0) return countCompare;
      return a.member.fullName.compareTo(b.member.fullName);
    });

    return entries.take(limit).toList();
  }

  void _confirmLogout(BuildContext context) {
    final l10n = context.l10n;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.logout_rounded,
          color: AppColors.danger,
          size: 40,
        ),
        title: Text(l10n.logout),
        content: Text(
          l10n.logoutConfirm,
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(dialogContext);
              try {
                await HiveService.settingsBox
                    .put(LoginScreen.rememberMeKey, false);
              } catch (_) {}
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
            },
            child: Text(l10n.logout),
          ),
        ],
      ),
    );
  }
}

class _TopMemberEntry {
  final Member member;
  final int count;

  const _TopMemberEntry({
    required this.member,
    required this.count,
  });
}
