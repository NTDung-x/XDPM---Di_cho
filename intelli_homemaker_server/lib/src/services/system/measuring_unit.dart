import 'package:intelli_homemaker_server/src/generated/protocol.dart'
	as protocol;

import 'package:serverpod/serverpod.dart'
    as serverpod;

import 'package:intelli_homemaker_server/src/helpers/string_helper.dart';

class MeasuringUnitService {
	Future<protocol.MeasuringUnit> create(
		serverpod.Session session,
		protocol.MeasuringUnit unit,
	) {
		return protocol.MeasuringUnit.db.insertRow(session, unit);
	}

	Future<protocol.MeasuringUnit?> getById(
		serverpod.Session session,
		serverpod.UuidValue id,
	) {
		return protocol.MeasuringUnit.db.findById(session, id);
	}

	Future<List<protocol.MeasuringUnit>> getAll(
        serverpod.Session session, {
            String? nameQuery,
            serverpod.UuidValue? baseUnitId,
            int? limit = 10,                 
            int? offset,
        }
    ) {
		return await protocol.MeasuringUnit.db.find(
            session,
            where: (t) {
                serverpod.Expression? condition;

                if (nameQuery != null && nameQuery.trim().isNotEmpty) {
                    condition = StringHelper.NormalizeString(t.name).like('%${StringHelper.NormalizeString(nameQuery.trim())}%');
                }

                if (baseUnitId != null) {
                    final baseCondition = t.baseUnitId.equals(baseUnitId);
                    condition = (condition != null) ? condition & baseCondition : baseCondition;
                }

                return condition ?? t.id.notEquals(null); 
            },
            orderBy: (table) => table.name,
            limit: limit,
            offset: offset,
        );
	}

	Future<protocol.MeasuringUnit> update(
		serverpod.Session session,
		protocol.MeasuringUnit unit,
	) {
        if (unit.baseUnitId != null && unit.baseUnitId == unit.id && unit.scaleFactor != 1) {
            throw Exception('Invalid Value');
        }
		return protocol.MeasuringUnit.db.updateRow(session, unit);
	}

	Future<bool> delete(
		serverpod.Session session,
		serverpod.UuidValue id,
	) async {
		final deleted = await protocol.MeasuringUnit.db.deleteWhere(
			session,
			where: (table) => table.id.equals(id),
		);
		return deleted.isNotEmpty;
	}
}