import 'package:uuid/uuid.dart';

const Uuid _uuid = Uuid();

String newIdempotencyKey() => _uuid.v4();
