import 'package:dart_frog/dart_frog.dart';
import 'package:umkm_platform_api/db/database.dart';

/// Middleware global untuk menyediakan koneksi database ke seluruh route.
Handler middleware(Handler handler) {
  return handler.use(
    provider<Database>((_) => Database.instance),
  );
}
