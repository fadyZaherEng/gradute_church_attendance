import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../blocs/member/member_bloc.dart';
import '../l10n/l10n_extension.dart';
import '../models/member.dart';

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

  MemberType _selectedType = MemberType.universityStudent;
  DateTime? _selectedDateOfBirth;
  String? _generatedCode;
  bool _showQRCode = false;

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
    final picked = await showDatePicker(
      context: context,
      initialDate:
          DateTime.now().subtract(const Duration(days: 6570)), // ~18 years ago
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedDateOfBirth = picked;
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

  Widget _buildQRCodeView() {
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: QrImageView(
                data: _generatedCode ?? '',
                version: QrVersions.auto,
                size: 200,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.memberCodeLabel(_generatedCode ?? ''),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${_firstNameController.text} ${_lastNameController.text}',
              style: const TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.check),
                  label: Text(l10n.done),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _showQRCode = false;
                    });
                  },
                  icon: const Icon(Icons.add),
                  label: Text(l10n.addAnother),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
