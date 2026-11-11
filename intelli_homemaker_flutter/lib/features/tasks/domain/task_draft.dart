import 'task_assignee.dart';
import 'task_item.dart';

class TaskDraft {
  const TaskDraft({
    required this.title,
    required this.scope,
    this.quantity,
    this.unit,
    this.dueDate,
    this.assignee,
  });

  final String title;
  final TaskScope scope;
  final double? quantity;
  final String? unit;
  final DateTime? dueDate;
  final TaskAssignee? assignee;

  void validate() {
    if (title.trim().isEmpty) {
      throw ArgumentError('Task title must not be empty');
    }
    if (quantity != null && (quantity! <= 0 || !quantity!.isFinite)) {
      throw ArgumentError('Quantity must be a positive finite number');
    }
  }

  TaskDraft normalized() {
    validate();
    return TaskDraft(
      title: title.trim(),
      scope: scope,
      quantity: quantity,
      unit: (unit == null || unit!.trim().isEmpty) ? null : unit!.trim(),
      dueDate: dueDate,
      assignee: scope == TaskScope.personal ? null : assignee,
    );
  }
}
