import 'package:flutter/material.dart';

import '../../settings/application/settings_controller.dart';
import '../../settings/domain/family_member.dart';
import '../../settings/presentation/widgets/family_member_form.dart';
import '../../settings/presentation/widgets/family_member_list.dart';
import '../../../screens/component/share_delete_dialog.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_tokens.dart';

class FamilyMembersScreen extends StatelessWidget {
  const FamilyMembersScreen({
    super.key,
    required this.settingsController,
  });

  final SettingsController settingsController;

  void _openAddMember(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => FamilyMemberForm(
        onClose: () => Navigator.pop(sheetContext),
        onSave: (draft) async {
          await settingsController.addMember(draft);
          if (sheetContext.mounted) Navigator.pop(sheetContext);
        },
      ),
    );
  }

  void _openMemberSettings(BuildContext context, FamilyMember member) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => FamilyMemberForm(
        initialMember: member,
        onClose: () => Navigator.pop(sheetContext),
        onSave: (draft) async {
          await settingsController.updateMember(
            member.copyWith(
              familyRole: draft.familyRole,
              systemRole: draft.systemRole,
            ),
          );
          if (sheetContext.mounted) Navigator.pop(sheetContext);
        },
        onDelete: member.isCurrentUser
            ? null
            : () {
                Navigator.pop(sheetContext);
                _confirmDelete(context, member);
              },
      ),
    );
  }

  void _confirmDelete(BuildContext context, FamilyMember member) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => DeleteConfirmDialog(
        itemName: member.name,
        message:
            'Bạn có chắc chắn muốn xóa "${member.name}" khỏi gia đình không?',
        onCancel: () => Navigator.pop(dialogContext),
        onConfirm: () async {
          Navigator.pop(dialogContext);
          try {
            await settingsController.removeMember(member.id);
          } catch (_) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Không thể xóa thành viên.')),
              );
            }
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Thành viên gia đình')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _openAddMember(context),
      icon: const Icon(Icons.person_add_alt_1_outlined),
      label: const Text('Thêm thành viên'),
    ),
    body: ListenableBuilder(
      listenable: settingsController,
      builder: (context, _) {
        if (settingsController.isLoading &&
            settingsController.familyMembers.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (settingsController.errorMessage != null &&
            settingsController.familyMembers.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, color: AppColors.danger),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    settingsController.errorMessage!,
                    textAlign: TextAlign.center,
                  ),
                  TextButton(
                    onPressed: settingsController.retry,
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Text(
              '${settingsController.familyMembers.length} thành viên',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            FamilyMemberList(
              members: settingsController.familyMembers,
              onSettingsTap: (member) => _openMemberSettings(context, member),
            ),
            const SizedBox(height: 88),
          ],
        );
      },
    ),
  );
}
