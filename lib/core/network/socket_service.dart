import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

import '../storage/secure_storage_service.dart';
import 'app_host.dart';

final socketProvider = Provider<SocketService>((ref) {
  final storage = ref.watch(secureStorageProvider);
  final service = SocketService(storage);
  ref.onDispose(() => service.disconnect());
  return service;
});

class SocketService {
  SocketService(this._storage) {
    _connect();
  }

  final SecureStorageService _storage;
  io.Socket? socket;
  Function(Map<String, dynamic>)? onNewTransaction;

  Future<void> _connect() async {
    final token = await _storage.getAccessToken();
    if (token == null || token.isEmpty) return;
    socket = io.io(socketBaseUrl, <String, dynamic>{
      'transports': ['websocket', 'polling'],
      'autoConnect': true,
      'auth': <String, dynamic>{'token': token},
    });
    socket!.onConnect((_) {
      debugPrint('Connected to Real-time Node.js Socket');
    });
    socket!.on('transaction_broadcast', (data) {
      if (onNewTransaction != null && data is Map<String, dynamic>) {
        onNewTransaction!(data);
      }
    });
  }

  void disconnect() {
    socket?.disconnect();
    socket = null;
  }
}
