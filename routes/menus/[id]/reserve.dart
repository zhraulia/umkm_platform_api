import 'dart:convert';

import 'package:dart_frog/dart_frog.dart';
import 'package:umkm_platform_api/db/database.dart';
import 'package:umkm_platform_api/utils/api_response.dart';
import 'package:umkm_platform_api/utils/stock_helpers.dart';

/// POST /menus/{id}/reserve — mengurangi stok secara atomik.
Future<Response> onRequest(RequestContext context, String id) async {
  if (context.request.method != HttpMethod.post) {
    return methodNotAllowedResponse();
  }

  final menuId = parsePositiveIntId(id);
  if (menuId == null) return notFound('Menu tidak ditemukan.');

  dynamic decoded;
  try {
    decoded = jsonDecode(await context.request.body());
  } catch (_) {
    return validationError('Body permintaan harus berupa JSON yang valid.');
  }
  if (decoded is! Map<String, dynamic>) {
    return validationError('Body permintaan harus berupa objek JSON.');
  }

  final quantity = parsePositiveQuantity(decoded['quantity']);
  if (quantity == null) {
    return validationError(
      'quantity harus berupa bilangan bulat positif.',
    );
  }

  try {
    final db = context.read<Database>();
    final update = await db.execute(
      'UPDATE menus SET stock = stock - :quantity '
      'WHERE id = :id AND is_active = 1 AND stock >= :quantity',
      {'id': menuId, 'quantity': quantity},
    );

    if (update.affectedRows.toInt() == 0) {
      final menu = await db.execute(
        'SELECT stock FROM menus WHERE id = :id AND is_active = 1 LIMIT 1',
        {'id': menuId},
      );
      if (menu.rows.isEmpty) return notFound('Menu tidak ditemukan.');
      return conflict('Stok menu tidak mencukupi.');
    }

    final result = await db.execute(
      'SELECT stock FROM menus WHERE id = :id LIMIT 1',
      {'id': menuId},
    );
    final stock = int.tryParse(result.rows.first.colByName('stock') ?? '');
    if (stock == null) return serverErrorResponse();

    return Response.json(
      body: {
        'menuId': menuId.toString(),
        'reservedQuantity': quantity,
        'stock': stock,
      },
    );
  } catch (e, st) {
    print('[POST /menus/$id/reserve] Error: $e');
    print(st);
    return serverErrorResponse();
  }
}
