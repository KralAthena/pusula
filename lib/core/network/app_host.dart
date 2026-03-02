// Platforma göre doğru host: web'de dart:io yok, mobilde 10.0.2.2 / 127.0.0.1

export 'app_host_stub.dart' if (dart.library.io) 'app_host_io.dart';
