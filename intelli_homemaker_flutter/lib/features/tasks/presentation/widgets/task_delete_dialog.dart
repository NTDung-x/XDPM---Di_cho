import 'package:flutter/material.dart';
import '../../../../screens/component/share_delete_dialog.dart';

class TaskDeleteDialog extends StatelessWidget {
  const TaskDeleteDialog({
    super.key,
    required this.taskTitle,
    required this.onCancel,
    required this.onConfirm,
  });

  final String taskTitle;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return DeleteConfirmDialog(
      itemName: taskTitle,
      message:
          'Are you sure you want to delete "$taskTitle"? This action cannot be undone.',
      onCancel: onCancel,
      onConfirm: onConfirm,
    );
  }
}
