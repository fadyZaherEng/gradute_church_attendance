import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../blocs/member/member_bloc.dart';
import '../l10n/l10n_extension.dart';
import '../models/member.dart';
import '../theme/app_theme.dart';

class AddMemberScreen extends StatefulWidget {
  const AddMemberScreen({super.key});

  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _collegeController = TextEditingController();
  final _academicYearController = TextEditingController();
  final _specializationController = TextEditingController();
  final _occupationController = TextEditingController();

  final GlobalKey _qrBoundaryKey = GlobalKey();
  MemberType _selectedType = MemberType.universityStudent;
  DateTime? _selectedDateOfBirth;
  String? _generatedCode;
  bool _showQRCode = false;
  bool _isSharing = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _collegeController.dispose();
    _academicYearController.dispose();
    _specializationController.dispose();
    _occupationController.dispose();
    super.dispose();
  }

  String _generateCode() {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    return timestamp.substring(timestamp.length - 6);
  }

  Future<void> _selectDateOfBirth() async {
    final l10n = context.l10n;
    final now = DateTime.now();
    final initialDate = _selectedDateOfBirth ?? DateTime(now.year - 20, 1, 1);
    DateTime tempPicked = initialDate;

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SizedBox(
            height: 320,
            child: Column(
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(sheetContext, false),
                        child: Text(l10n.cancel),
                      ),
                      Text(
                        l10n.dateOfBirth,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(sheetContext, true),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 8,
                          ),
                        ),
                        child: Text(l10n.confirm),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: CupertinoDatePicker(
                    mode: CupertinoDatePickerMode.date,
                    initialDateTime: initialDate,
                    minimumDate: DateTime(1950),
                    maximumDate: now,
                    onDateTimeChanged: (date) {
                      tempPicked = date;
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (confirmed == true && mounted) {
      setState(() {
        _selectedDateOfBirth = tempPicked;
      });
    }
  }

  void _saveMember() {
    if (!_formKey.currentState!.validate()) return;

    _generatedCode = _generateCode();

    final member = Member(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      code: _generatedCode!,
      phone: _phoneController.text.trim().isEmpty
          ? null
          : _phoneController.text.trim(),
      type: _selectedType,
      group: _selectedType == MemberType.universityStudent
          ? _academicYearController.text.trim()
          : null,
      createdAt: DateTime.now(),
      dateOfBirth: _selectedDateOfBirth,
      college: _selectedType == MemberType.universityStudent
          ? _collegeController.text.trim()
          : null,
      academicYear: _selectedType == MemberType.universityStudent
          ? _academicYearController.text.trim()
          : null,
      specialization: _selectedType == MemberType.graduate
          ? _specializationController.text.trim()
          : null,
      occupation: _selectedType == MemberType.graduate
          ? _occupationController.text.trim()
          : null,
    );

    context.read<MemberBloc>().add(AddMember(member));

    setState(() {
      _showQRCode = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.addMemberTitle),
      ),
      body: _showQRCode ? _buildQRCodeView() : _buildForm(),
    );
  }

  Widget _buildForm() {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Full Name
            TextFormField(
              controller: _firstNameController,
              decoration: InputDecoration(
                labelText: l10n.firstName,
                prefixIcon: const Icon(Icons.person),
                border: const OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.firstNameRequired;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _lastNameController,
              decoration: InputDecoration(
                labelText: l10n.lastName,
                prefixIcon: const Icon(Icons.person_outline),
                border: const OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.lastNameRequired;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Phone Number
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: l10n.phoneWhatsApp,
                prefixIcon: const Icon(Icons.phone),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Category Toggle
            Text(
              l10n.type,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SegmentedButton<MemberType>(
              segments: [
                ButtonSegment(
                  value: MemberType.universityStudent,
                  label: Text(l10n.university),
                  icon: const Icon(Icons.school),
                ),
                ButtonSegment(
                  value: MemberType.graduate,
                  label: Text(l10n.graduate),
                  icon: const Icon(Icons.work),
                ),
              ],
              selected: {_selectedType},
              onSelectionChanged: (Set<MemberType> selected) {
                setState(() {
                  _selectedType = selected.first;
                });
              },
            ),
            const SizedBox(height: 16),

            // Conditional Fields
            if (_selectedType == MemberType.universityStudent) ...[
              TextFormField(
                controller: _collegeController,
                decoration: InputDecoration(
                  labelText: l10n.college,
                  prefixIcon: const Icon(Icons.business),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _academicYearController,
                decoration: InputDecoration(
                  labelText: l10n.academicYear,
                  prefixIcon: const Icon(Icons.grade),
                  border: const OutlineInputBorder(),
                ),
              ),
            ] else ...[
              TextFormField(
                controller: _specializationController,
                decoration: InputDecoration(
                  labelText: l10n.specialization,
                  prefixIcon: const Icon(Icons.star),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _occupationController,
                decoration: InputDecoration(
                  labelText: l10n.occupation,
                  prefixIcon: const Icon(Icons.work_outline),
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
            const SizedBox(height: 16),

            // Date of Birth
            InkWell(
              onTap: _selectDateOfBirth,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: l10n.dateOfBirth,
                  prefixIcon: const Icon(Icons.calendar_today),
                  border: const OutlineInputBorder(),
                ),
                child: Text(
                  _selectedDateOfBirth != null
                      ? DateFormat('yyyy-MM-dd').format(_selectedDateOfBirth!)
                      : l10n.selectDateOfBirth,
                  style: TextStyle(
                    color: _selectedDateOfBirth != null
                        ? Colors.black
                        : Colors.grey,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Save Button
            ElevatedButton.icon(
              onPressed: _saveMember,
              icon: const Icon(Icons.save),
              label: Text(l10n.saveAndGenerateQr),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _shareQrCode() async {
    if (_isSharing) return;
    setState(() => _isSharing = true);

    try {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final boundary = _qrBoundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) {
        throw Exception('QR boundary not ready');
      }

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw Exception('Failed to encode QR image');
      }

      final pngBytes = byteData.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      final code = _generatedCode ?? 'member';
      final file = File('${tempDir.path}/member_qr_$code.png');
      await file.writeAsBytes(pngBytes);

      final fullName =
          '${_firstNameController.text} ${_lastNameController.text}'.trim();
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'image/png')],
        text: '$fullName ($code)',
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.shareQrError)),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }
  }

  Widget _buildQRCodeView() {
    final l10n = context.l10n;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            RepaintBoundary(
              key: _qrBoundaryKey,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.08),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    QrImageView(
                      data: _generatedCode ?? '',
                      version: QrVersions.auto,
                      size: 200,
                      backgroundColor: Colors.white,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      l10n.memberCodeLabel(_generatedCode ?? ''),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${_firstNameController.text} ${_lastNameController.text}'
                          .trim(),
                      style: const TextStyle(
                        fontSize: 17,
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isSharing ? null : _shareQrCode,
                icon: _isSharing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.share_rounded),
                label: Text(l10n.shareQr),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.amber,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.check_rounded),
                    label: Text(l10n.done),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.emerald,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _showQRCode = false;
                      });
                    },
                    icon: const Icon(Icons.add_rounded),
                    label: Text(l10n.addAnother),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
