import 'package:dart_frog/dart_frog.dart';
import 'package:umkm_platform_api/db/database.dart';
import 'package:umkm_platform_api/utils/api_response.dart';
import 'package:umkm_platform_api/utils/mappers.dart';

/// GET /categories — Mengembalikan seluruh daftar kategori.
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.get) {
    return methodNotAllowedResponse();
  }

  try {
    final db = context.read<Database>();
    final result = await db.execute(
      'SELECT id, name FROM categories ORDER BY id ASC',
    );

    final categories = result.rows.map(categoryRowToJson).toList();
    return Response.json(body: categories);
  } catch (e, st) {
    // ignore: avoid_print
    print('[GET /categories] Error: $e');
    // ignore: avoid_print
    print(st);
    return serverErrorResponse();
  }
}
