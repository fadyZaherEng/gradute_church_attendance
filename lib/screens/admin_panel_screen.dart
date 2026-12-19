import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/admin/admin_bloc.dart';
import '../l10n/l10n_extension.dart';
import '../models/admin.dart';
import 'add_member_screen.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    context.read<AdminBloc>().add(LoadAdmins());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminPanelTitle),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: [
            Tab(text: l10n.accountsManagementTab),
            Tab(text: l10n.servantsPermissionsTab),
            Tab(text: l10n.meetingYouthTab),
            Tab(text: l10n.addServantTab),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAccountsManagementTab(),
          _buildServantsPermissionsTab(),
          _buildMeetingYouthTab(),
          _buildAddServantTab(),
        ],
      ),
    );
  }

  Widget _buildAccountsManagementTab() {
    final l10n = context.l10n;
    return BlocBuilder<AdminBloc, AdminState>(
      builder: (context, state) {
        if (state is AdminLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is AdminError) {
          return Center(child: Text(l10n.errorWithMessage(state.message)));
        }

        if (state is AdminLoaded) {
          if (state.admins.isEmpty) {
            return Center(
              child: Text(l10n.noAdminAccounts),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: state.admins.length,
            itemBuilder: (context, index) {
              final admin = state.admins[index];
              return _buildAdminCard(admin);
            },
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildAdminCard(Admin admin) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: admin.isActive ? Colors.green : Colors.grey,
          child: Icon(
            admin.isActive ? Icons.check : Icons.block,
            color: Colors.white,
          ),
        ),
        title: Text(admin.name),
        subtitle: Text('${admin.username} - ${_getRoleName(admin.role)}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                // TODO: Edit admin
              },
            ),
            Switch(
              value: admin.isActive,
              onChanged: (value) {
                context.read<AdminBloc>().add(ToggleAdminStatus(admin.id));
              },
            ),
          ],
        ),
      ),
    );
  }

  String _getRoleName(AdminRole role) {
    final l10n = context.l10n;
    switch (role) {
      case AdminRole.superAdmin:
        return l10n.roleSuperAdmin;
      case AdminRole.receptionist:
        return l10n.roleReceptionist;
      case AdminRole.dataEntry:
        return l10n.roleDataEntry;
    }
  }

  Widget _buildServantsPermissionsTab() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(context.l10n.manageServantsPermissions),
      ),
    );
  }

  Widget _buildMeetingYouthTab() {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddMemberScreen(),
                ),
              );
            },
            icon: const Icon(Icons.person_add),
            label: Text(l10n.addYouthToMeeting),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              // TODO: Import from Excel
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.importingYouthList)),
              );
            },
            icon: const Icon(Icons.file_upload),
            label: Text(l10n.importYouthExcel),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddServantTab() {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              decoration: InputDecoration(
                labelText: l10n.servantName,
                prefixIcon: const Icon(Icons.person),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: InputDecoration(
                labelText: l10n.username,
                prefixIcon: const Icon(Icons.account_circle),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: l10n.password,
                prefixIcon: const Icon(Icons.lock),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<AdminRole>(
              decoration: InputDecoration(
                labelText: l10n.role,
                prefixIcon: const Icon(Icons.badge),
                border: const OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem(
                  value: AdminRole.superAdmin,
                  child: Text(l10n.roleSuperAdmin),
                ),
                DropdownMenuItem(
                  value: AdminRole.receptionist,
                  child: Text(l10n.roleReceptionist),
                ),
                DropdownMenuItem(
                  value: AdminRole.dataEntry,
                  child: Text(l10n.roleDataEntry),
                ),
              ],
              onChanged: (value) {},
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                // TODO: Add admin
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.addingAccount)),
                );
              },
              icon: const Icon(Icons.add),
              label: Text(l10n.addServantAccount),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
