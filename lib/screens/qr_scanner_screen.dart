import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../blocs/attendance/attendance_bloc.dart';
import '../blocs/member/member_bloc.dart';
import '../l10n/l10n_extension.dart';
import '../models/attendance.dart';
import '../models/member.dart';
import '../utils/meeting_date_utils.dart';
import 'code_checkin_screen.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final MobileScannerController _scannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    context.read<MemberBloc>().add(LoadMembers());
    context.read<AttendanceBloc>().add(LoadAttendance());
  }

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;
    final barcode = capture.barcodes.firstOrNull;
    final rawCode = barcode?.rawValue?.trim();
    if (rawCode == null || rawCode.isEmpty) return;

    setState(() => _isProcessing = true);

    final l10n = context.l10n;
    final memberState = context.read<MemberBloc>().state;
    final attendanceState = context.read<AttendanceBloc>().state;

    if (memberState is! MemberLoaded) {
      setState(() => _isProcessing = false);
      return;
    }

    Member? matchedMember;
    for (final m in memberState.members) {
      if (m.code == rawCode) {
        matchedMember = m;
        break;
      }
    }

    if (matchedMember == null) {
      await _showInfoDialog(
        icon: Icons.error_outline,
        color: Colors.red,
        title: l10n.noResults,
        message: l10n.memberNotFound(rawCode),
      );
      if (mounted) setState(() => _isProcessing = false);
      return;
    }

    final now = DateTime.now();
    final currentFriday = MeetingDateUtils.getFridayForDate(now);
    final alreadyCheckedIn = attendanceState is AttendanceLoaded
        ? attendanceState.attendanceList.any(
            (a) =>
                a.memberId == matchedMember!.id &&
                MeetingDateUtils.isSameMeetingWeek(
                    a.checkInTime, currentFriday),
          )
        : AttendanceBloc.isCheckedInOnDate(matchedMember.id, currentFriday);

    if (alreadyCheckedIn) {
      await _showInfoDialog(
        icon: Icons.info_outline,
        color: Colors.orange,
        title: l10n.present,
        message: l10n.alreadyCheckedInToday(matchedMember.fullName),
      );
      if (mounted) setState(() => _isProcessing = false);
      return;
    }

    final attendance = Attendance(
      id: now.millisecondsSinceEpoch.toString(),
      memberId: matchedMember.id,
      meetingId: MeetingDateUtils.meetingIdForDate(currentFriday),
      checkInTime: DateTime(
        currentFriday.year,
        currentFriday.month,
        currentFriday.day,
        now.hour,
        now.minute,
      ),
      method: AttendanceMethod.qrCode,
    );

    context.read<AttendanceBloc>().add(AddAttendance(attendance));

    final typeLabel = matchedMember.type == MemberType.universityStudent
        ? l10n.university
        : l10n.graduate;

    await _showInfoDialog(
      icon: Icons.check_circle,
      color: Colors.green,
      title: l10n.checkInSuccessTitle,
      message: l10n.checkInSuccessMessage(matchedMember.fullName, typeLabel),
    );

    if (mounted) setState(() => _isProcessing = false);
  }

  Future<void> _showInfoDialog({
    required IconData icon,
    required Color color,
    required String title,
    required String message,
  }) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(icon, color: color, size: 48),
        title: Text(title),
        content: Text(
          message,
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.ok),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.scanQr),
        actions: [
          IconButton(
            tooltip: l10n.codeCheckin,
            icon: const Icon(Icons.pin_rounded),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const CodeCheckinScreen(),
                ),
              );
            },
          ),
          IconButton(
            tooltip: l10n.toggleFlash,
            icon: const Icon(Icons.flash_on),
            onPressed: () => _scannerController.toggleTorch(),
          ),
          IconButton(
            tooltip: l10n.switchCamera,
            icon: const Icon(Icons.cameraswitch),
            onPressed: () => _scannerController.switchCamera(),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _scannerController,
            onDetect: _onDetect,
          ),
          Center(
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: const Color(0xFFF5B942),
                  width: 3,
                ),
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 40,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.65),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                l10n.scanQrHint,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
