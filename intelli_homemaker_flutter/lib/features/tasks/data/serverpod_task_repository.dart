import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;

import '../../../client.dart' as app_client;
import '../domain/task_assignee.dart';
import '../domain/task_draft.dart';
import '../domain/task_item.dart';
import 'task_repository.dart';

/// Repository công việc gia đình và danh sách mua sắm kết nối Serverpod Endpoint ([FamilyTaskEndpoint]).
class ServerpodTaskRepository implements TaskRepository {
  ServerpodTaskRepository({
    this.client,
    this.activeFamilyGroupIdProvider,
  });

  final protocol.Client? client;
  final protocol.UuidValue? Function()? activeFamilyGroupIdProvider;

  protocol.Client get _client => client ?? app_client.client;

  static const String _donePrefix = '[DONE] ';
  static const String _personalTag = '[PERSONAL] ';

  @override
  Future<List<TaskItem>> getTasks(TaskScope scope) async {
    final familyId = activeFamilyGroupIdProvider?.call();
    if (familyId == null) return const [];

    try {
      final tasks = await _client.familyTask.listByFamily(familyId);
      final mapped = tasks.map(_mapTask).toList();

      if (scope == TaskScope.personal) {
        return mapped.where((t) => t.scope == TaskScope.personal).toList();
      }
      return mapped.where((t) => t.scope == TaskScope.family).toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<List<TaskAssignee>> getAssignees() async {
    final familyId = activeFamilyGroupIdProvider?.call();
    if (familyId == null) return const [];

    try {
      final members = await _client.familyGroup.listMembers(familyId);
      return members.map((m) {
        final id = m.appUserId.toString();
        return TaskAssignee(
          id: id,
          name: 'Thành viên #$id',
          avatarText: 'TV',
        );
      }).toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<TaskItem> addTask(TaskDraft draft) async {
    final familyId = activeFamilyGroupIdProvider?.call();
    if (familyId == null) {
      throw StateError('Chưa chọn nhóm gia đình.');
    }

    final normalized = draft.normalized();
    final members = await _client.familyGroup.listMembers(familyId);
    if (members.isEmpty) {
      throw StateError('Nhóm gia đình chưa có thành viên.');
    }

    int resolvedAssigneeId;
    if (normalized.assignee?.id != null) {
      final parsed = int.tryParse(normalized.assignee!.id);
      if (parsed != null && members.any((m) => m.appUserId == parsed)) {
        resolvedAssigneeId = parsed;
      } else {
        resolvedAssigneeId = members.first.appUserId;
      }
    } else {
      resolvedAssigneeId = members.first.appUserId;
    }

    var description = '';
    if (normalized.scope == TaskScope.personal) {
      description = _personalTag;
    }

    final task = protocol.FamilyTask(
      familyGroupId: familyId,
      name: normalized.title,
      description: description,
      items: const [],
      assignedToId: resolvedAssigneeId,
      createById: resolvedAssigneeId,
      dueDate: normalized.dueDate,
    );

    final created = await _client.familyTask.create(task);
    return _mapTask(created);
  }

  @override
  Future<TaskItem> updateTask(TaskItem task) async {
    final familyId = activeFamilyGroupIdProvider?.call();
    if (familyId == null) {
      throw StateError('Chưa chọn nhóm gia đình.');
    }

    final members = await _client.familyGroup.listMembers(familyId);
    int resolvedAssigneeId;
    if (task.assignee?.id != null) {
      final parsed = int.tryParse(task.assignee!.id);
      if (parsed != null && members.any((m) => m.appUserId == parsed)) {
        resolvedAssigneeId = parsed;
      } else {
        resolvedAssigneeId = members.isNotEmpty ? members.first.appUserId : 1;
      }
    } else {
      resolvedAssigneeId = members.isNotEmpty ? members.first.appUserId : 1;
    }

    final isDone = task.isDone;
    final isPersonal = task.scope == TaskScope.personal;

    final existing = await _client.familyTask.getById(
      protocol.UuidValue.fromString(task.id),
    );

    var description = existing.description ?? '';
    if (isPersonal && !description.contains(_personalTag)) {
      description = '$_personalTag$description';
    } else if (!isPersonal && description.contains(_personalTag)) {
      description = description.replaceAll(_personalTag, '');
    }

    if (isDone && !description.contains(_donePrefix)) {
      description = '$_donePrefix$description';
    } else if (!isDone && description.contains(_donePrefix)) {
      description = description.replaceAll(_donePrefix, '');
    }

    final updated = protocol.FamilyTask(
      id: protocol.UuidValue.fromString(task.id),
      familyGroupId: familyId,
      name: task.title,
      description: description,
      items: existing.items,
      assignedToId: resolvedAssigneeId,
      createById: existing.createById,
      dueDate: task.dueDate,
    );

    final result = await _client.familyTask.update(updated);
    return _mapTask(result);
  }

  @override
  Future<void> deleteTask(String taskId) async {
    await _client.familyTask.delete(protocol.UuidValue.fromString(taskId));
  }

  @override
  Future<TaskItem> setTaskDone(String taskId, bool isDone) async {
    final task = await _client.familyTask.getById(
      protocol.UuidValue.fromString(taskId),
    );

    var description = task.description ?? '';
    if (isDone && !description.contains(_donePrefix)) {
      description = '$_donePrefix$description';
    } else if (!isDone && description.contains(_donePrefix)) {
      description = description.replaceAll(_donePrefix, '');
    }

    final updated = task.copyWith(description: description);
    final result = await _client.familyTask.update(updated);
    return _mapTask(result);
  }

  TaskItem _mapTask(protocol.FamilyTask task) {
    final description = task.description ?? '';
    final isDone = description.contains(_donePrefix);
    final isPersonal = description.contains(_personalTag);
    final title = task.name ?? 'Công việc';

    TaskAssignee? assignee;
    if (task.assignedToId > 0) {
      assignee = TaskAssignee(
        id: task.assignedToId.toString(),
        name: 'Thành viên #${task.assignedToId}',
        avatarText: 'TV',
      );
    }

    return TaskItem(
      id: task.id!.uuid,
      title: title,
      scope: isPersonal ? TaskScope.personal : TaskScope.family,
      isDone: isDone,
      dueDate: task.dueDate,
      assignee: assignee,
    );
  }
}
