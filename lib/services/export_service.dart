import 'dart:io';

import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/l10n_extension.dart';
import '../models/attendance.dart';
import '../models/member.dart';
import '../utils/meeting_date_utils.dart';

class ExportService {
  ExportService._();

  static Future<void> exportWeeklySheetExcel({
    required List<Member> members,
    required List<Attendance> attendanceList,
    required List<DateTime> fridays,
    required AppLocalizations l10n,
  }) async {
    final excel = Excel.createExcel();
    const sheetName = 'Weekly_Attendance';
    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null && defaultSheet != sheetName) {
      excel.rename(defaultSheet, sheetName);
    }
    final sheet = excel[sheetName];
    if (l10n.localeName == 'ar') {
      sheet.isRTL = true;
    }

    // Header row
    sheet.appendRow([
      TextCellValue(l10n.name),
      TextCellValue(l10n.code),
      TextCellValue(l10n.type),
      TextCellValue(l10n.phone),
      ...fridays.map(
        (f) => TextCellValue(DateFormat('dd/MM/yyyy').format(f)),
      ),
      TextCellValue(l10n.total),
    ]);

    for (final member in members) {
      final typeLabel = member.type == MemberType.universityStudent
          ? l10n.university
          : l10n.graduate;
      var presentCount = 0;

      final fridayCells = fridays.map((friday) {
        final isPresent = attendanceList.any(
          (a) =>
              a.memberId == member.id &&
              MeetingDateUtils.isSameMeetingWeek(a.checkInTime, friday),
        );
        if (isPresent) presentCount++;
        return TextCellValue(isPresent ? l10n.present : l10n.absent);
      }).toList();

      sheet.appendRow([
        TextCellValue(member.fullName),
        TextCellValue(member.code),
        TextCellValue(typeLabel),
        TextCellValue(member.phone ?? '-'),
        ...fridayCells,
        IntCellValue(presentCount),
      ]);
    }

    final bytes = excel.save();
    if (bytes == null) {
      throw Exception('Could not generate Excel bytes');
    }

    final tempDir = await getTemporaryDirectory();
    final stamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final file = File('${tempDir.path}/weekly_attendance_$stamp.xlsx');
    await file.writeAsBytes(bytes, flush: true);

    await Share.shareXFiles(
      [
        XFile(
          file.path,
          mimeType:
              'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        ),
      ],
      subject: l10n.weeklySheetTitle,
    );
  }

  static Future<void> exportAbsenceExcel({
    required List<Member> members,
    required List<Attendance> attendanceList,
    required DateTime startDate,
    required DateTime endDate,
    required AppLocalizations l10n,
  }) async {
    final fridays = MeetingDateUtils.getFridaysInRange(startDate, endDate);
    final excel = Excel.createExcel();
    const sheetName = 'Absence_Report';
    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null && defaultSheet != sheetName) {
      excel.rename(defaultSheet, sheetName);
    }
    final sheet = excel[sheetName];
    if (l10n.localeName == 'ar') {
      sheet.isRTL = true;
    }

    sheet.appendRow([
      TextCellValue(l10n.name),
      TextCellValue(l10n.code),
      TextCellValue(l10n.type),
      TextCellValue(l10n.phone),
      TextCellValue(l10n.present),
      TextCellValue(l10n.absent),
      TextCellValue(l10n.date),
    ]);

    for (final member in members) {
      final typeLabel = member.type == MemberType.universityStudent
          ? l10n.university
          : l10n.graduate;
      final missedDates = <String>[];
      var presentCount = 0;

      for (final friday in fridays) {
        final isPresent = attendanceList.any(
          (a) =>
              a.memberId == member.id &&
              MeetingDateUtils.isSameMeetingWeek(a.checkInTime, friday),
        );
        if (isPresent) {
          presentCount++;
        } else {
          missedDates.add(DateFormat('dd/MM').format(friday));
        }
      }

      if (missedDates.isNotEmpty) {
        sheet.appendRow([
          TextCellValue(member.fullName),
          TextCellValue(member.code),
          TextCellValue(typeLabel),
          TextCellValue(member.phone ?? '-'),
          IntCellValue(presentCount),
          IntCellValue(missedDates.length),
          TextCellValue(missedDates.join(', ')),
        ]);
      }
    }

    final bytes = excel.save();
    if (bytes == null) {
      throw Exception('Could not generate Excel bytes');
    }

    final tempDir = await getTemporaryDirectory();
    final stamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final file = File('${tempDir.path}/absence_report_$stamp.xlsx');
    await file.writeAsBytes(bytes, flush: true);

    await Share.shareXFiles(
      [
        XFile(
          file.path,
          mimeType:
              'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        ),
      ],
      subject: l10n.exportAbsenceExcel,
    );
  }

  static Future<void> exportFullReportPdf({
    required List<Member> members,
    required List<Attendance> attendanceList,
    required DateTime startDate,
    required DateTime endDate,
    required int totalAttendance,
    required double attendancePercentage,
    required int universityCount,
    required int graduateCount,
    required AppLocalizations l10n,
  }) async {
    pw.Font? regularFont;
    pw.Font? boldFont;
    try {
      regularFont = await PdfGoogleFonts.cairoRegular();
      boldFont = await PdfGoogleFonts.cairoBold();
    } catch (_) {
      // Fallback to default PDF font if offline
    }

    final isArabic = l10n.localeName == 'ar';
    final fridays = MeetingDateUtils.getFridaysInRange(startDate, endDate);
    final dateRangeText =
        '${DateFormat('yyyy-MM-dd').format(startDate)} - ${DateFormat('yyyy-MM-dd').format(endDate)}';

    final pdf = pw.Document();
    final baseStyle = pw.TextStyle(font: regularFont, fontSize: 11);
    final boldStyle = pw.TextStyle(
      font: boldFont ?? regularFont,
      fontSize: 12,
      fontWeight: pw.FontWeight.bold,
    );

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        textDirection: isArabic ? pw.TextDirection.rtl : pw.TextDirection.ltr,
        theme: regularFont != null
            ? pw.ThemeData.withFont(
                base: regularFont,
                bold: boldFont ?? regularFont,
              )
            : null,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  '${l10n.appTitle} - ${l10n.reportsTitle}',
                  style: boldStyle.copyWith(fontSize: 18),
                ),
                pw.SizedBox(height: 4),
                pw.Text(dateRangeText, style: baseStyle),
              ],
            ),
          ),
          pw.SizedBox(height: 12),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              _pdfStatBox(
                l10n.totalAttendance,
                totalAttendance.toString(),
                boldStyle,
                baseStyle,
              ),
              _pdfStatBox(
                l10n.attendancePercentage,
                '${attendancePercentage.toStringAsFixed(1)}%',
                boldStyle,
                baseStyle,
              ),
              _pdfStatBox(
                l10n.universityStudents,
                universityCount.toString(),
                boldStyle,
                baseStyle,
              ),
              _pdfStatBox(
                l10n.graduates,
                graduateCount.toString(),
                boldStyle,
                baseStyle,
              ),
            ],
          ),
          pw.SizedBox(height: 18),
          pw.TableHelper.fromTextArray(
            headerStyle: boldStyle.copyWith(color: PdfColors.white),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColor.fromInt(0xFF1B4D9B),
            ),
            cellStyle: baseStyle,
            cellAlignment:
                isArabic ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
            headers: [
              l10n.name,
              l10n.code,
              l10n.type,
              l10n.present,
              l10n.absent,
            ],
            data: members.map((member) {
              var presentCount = 0;
              for (final friday in fridays) {
                final isPresent = attendanceList.any(
                  (a) =>
                      a.memberId == member.id &&
                      MeetingDateUtils.isSameMeetingWeek(a.checkInTime, friday),
                );
                if (isPresent) presentCount++;
              }
              final absentCount = (fridays.length - presentCount).clamp(0, 999);
              return [
                member.fullName,
                member.code,
                member.type == MemberType.universityStudent
                    ? l10n.university
                    : l10n.graduate,
                presentCount.toString(),
                absentCount.toString(),
              ];
            }).toList(),
          ),
        ],
      ),
    );

    final stamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'attendance_report_$stamp.pdf',
    );
  }

  static pw.Widget _pdfStatBox(
    String label,
    String value,
    pw.TextStyle boldStyle,
    pw.TextStyle baseStyle,
  ) {
    return pw.Expanded(
      child: pw.Container(
        margin: const pw.EdgeInsets.symmetric(horizontal: 4),
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.grey300),
          borderRadius: pw.BorderRadius.circular(8),
        ),
        child: pw.Column(
          children: [
            pw.Text(value, style: boldStyle.copyWith(fontSize: 16)),
            pw.SizedBox(height: 4),
            pw.Text(label, style: baseStyle.copyWith(fontSize: 10)),
          ],
        ),
      ),
    );
  }
}
