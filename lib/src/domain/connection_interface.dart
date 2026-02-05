import 'dart:async';
import 'dart:typed_data';

/// Represents the current state of the printer connection.
enum PrinterConnectionState {
  disconnected,
  connecting,
  connected,
  disconnecting,
  error,
}

/// Abstract base class for all transport implementations (Bluetooth, USB, TCP).
abstract class IPrinterTransport {
  /// Stream of connection state changes.
  Stream<PrinterConnectionState> get state;

  /// Current state of the connection.
  PrinterConnectionState get currentState;

  /// Connects to the device.
  /// Throws [PrinterConnectionException] if connection fails.
  Future<void> connect();

  /// Disconnects from the device.
  Future<void> disconnect();

  /// Writes raw bytes to the printer.
  /// Throws [PrinterWriteException] if writing fails.
  Future<void> write(Uint8List data);
}

class PrinterConnectionException implements Exception {
  final String message;
  PrinterConnectionException(this.message);
  @override
  String toString() => 'PrinterConnectionException: $message';
}

class PrinterWriteException implements Exception {
  final String message;
  PrinterWriteException(this.message);
  @override
  String toString() => 'PrinterWriteException: $message';
}
