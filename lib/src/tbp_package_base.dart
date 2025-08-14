import 'models/tbp_device.dart';
import 'models/tbp_print_command.dart';
import 'models/tbp_printer_status.dart';
import 'services/tbp_connection_manager.dart';
import 'services/tbp_printer_service.dart';
import 'utils/tbp_enums.dart';
import 'utils/tbp_exceptions.dart';

/// Main class for the Thermal Bluetooth Printer Package
/// Provides a unified interface for all printer operations
class TBPPackage {
  static final TBPPackage _instance = TBPPackage._internal();
  factory TBPPackage() => _instance;
  TBPPackage._internal();

  final TBPConnectionManager _connectionManager = TBPConnectionManager();
  final TBPPrinterService _printerService = TBPPrinterService();

  /// Initialize the package
  Future<void> initialize() async {
    await _connectionManager.initialize();
  }

  // Connection Management
  
  /// Get the current connection status
  TBPConnectionStatus get connectionStatus => _connectionManager.connectionStatus;
  
  /// Get the currently connected device
  TBPDevice? get connectedDevice => _connectionManager.connectedDevice;
  
  /// Check if a device is currently connected
  bool get isConnected => _connectionManager.isConnected;
  
  /// Get stream of connection status updates
  Stream<TBPConnectionStatus> get connectionStatusStream => 
      _connectionManager.connectionStatusStream;
  
  /// Get stream of discovered devices
  Stream<List<TBPDevice>> get discoveredDevicesStream => 
      _connectionManager.discoveredDevicesStream;
  
  /// Get stream of connection events
  Stream<TBPDevice> get connectionEventsStream => 
      _connectionManager.connectionEventsStream;

  /// Start discovering Bluetooth devices
  Future<void> startDiscovery() async {
    await _connectionManager.startDiscovery();
  }

  /// Stop discovering Bluetooth devices
  Future<void> stopDiscovery() async {
    await _connectionManager.stopDiscovery();
  }

  /// Connect to a Bluetooth device
  Future<void> connect(TBPDevice device) async {
    await _connectionManager.connect(device);
  }

  /// Disconnect from the current device
  Future<void> disconnect() async {
    await _connectionManager.disconnect();
  }

  /// Get the current connection status from the platform
  Future<TBPConnectionStatus> getConnectionStatus() async {
    return await _connectionManager.getConnectionStatus();
  }

  // Printing Operations
  
  /// Print text
  Future<bool> printText({
    required String text,
    required TBPPrinterProtocol protocol,
    TBPTextFormatting? formatting,
    TBPPaperSettings? paperSettings,
  }) async {
    if (!isConnected) {
      throw TBPException('No printer connected');
    }
    
    return await _printerService.printText(
      text: text,
      protocol: protocol,
      formatting: formatting,
      paperSettings: paperSettings,
    );
  }

  /// Print barcode
  Future<bool> printBarcode({
    required String data,
    required TBPPrinterProtocol protocol,
    TBPBarcodeOptions? options,
    TBPPaperSettings? paperSettings,
  }) async {
    if (!isConnected) {
      throw TBPException('No printer connected');
    }
    
    return await _printerService.printBarcode(
      data: data,
      protocol: protocol,
      options: options,
      paperSettings: paperSettings,
    );
  }

  /// Print QR code
  Future<bool> printQRCode({
    required String data,
    required TBPPrinterProtocol protocol,
    TBPQRCodeOptions? options,
    TBPPaperSettings? paperSettings,
  }) async {
    if (!isConnected) {
      throw TBPException('No printer connected');
    }
    
    return await _printerService.printQRCode(
      data: data,
      protocol: protocol,
      options: options,
      paperSettings: paperSettings,
    );
  }

  /// Print image
  Future<bool> printImage({
    required List<int> imageData,
    required TBPPrinterProtocol protocol,
    TBPImageOptions? options,
    TBPPaperSettings? paperSettings,
  }) async {
    if (!isConnected) {
      throw TBPException('No printer connected');
    }
    
    return await _printerService.printImage(
      imageData: imageData,
      protocol: protocol,
      options: options,
      paperSettings: paperSettings,
    );
  }

  /// Send a custom print command
  Future<bool> sendPrintCommand(TBPPrintCommand command) async {
    if (!isConnected) {
      throw TBPException('No printer connected');
    }
    
    return await _printerService.sendPrintCommand(command);
  }

  /// Get printer status
  Future<TBPPrinterStatusInfo> getPrinterStatus() async {
    if (!isConnected) {
      throw TBPException('No printer connected');
    }
    
    return await _printerService.getPrinterStatus();
  }

  // Convenience Methods
  
  /// Print a sample label (for testing)
  Future<bool> printSampleLabel({
    required TBPPrinterProtocol protocol,
    TBPPaperSettings? paperSettings,
  }) async {
    if (!isConnected) {
      throw TBPException('No printer connected');
    }
    
    return await _printerService.printSampleLabel(
      protocol: protocol,
      paperSettings: paperSettings,
    );
  }

  /// Print a receipt
  Future<bool> printReceipt({
    required TBPPrinterProtocol protocol,
    required String businessName,
    required List<Map<String, dynamic>> items,
    required double total,
    TBPPaperSettings? paperSettings,
  }) async {
    if (!isConnected) {
      throw TBPException('No printer connected');
    }
    
    return await _printerService.printReceipt(
      protocol: protocol,
      businessName: businessName,
      items: items,
      total: total,
      paperSettings: paperSettings,
    );
  }

  /// Print a simple label with text and barcode
  Future<bool> printLabelWithBarcode({
    required TBPPrinterProtocol protocol,
    required String labelText,
    required String barcodeData,
    TBPTextFormatting? textFormatting,
    TBPBarcodeOptions? barcodeOptions,
    TBPPaperSettings? paperSettings,
  }) async {
    if (!isConnected) {
      throw TBPException('No printer connected');
    }

    // Create a custom command that combines text and barcode
    final command = TBPPrintCommand(
      protocol: protocol,
      contentType: TBPPrintContentType.text, // We'll handle this specially
      text: labelText,
      textFormatting: textFormatting,
      barcodeData: barcodeData,
      barcodeOptions: barcodeOptions,
      paperSettings: paperSettings ?? const TBPPaperSettings(),
      extraParams: {'combined': true},
    );
    
    return await sendPrintCommand(command);
  }

  // Utility Methods
  
  /// Get the list of discovered devices
  List<TBPDevice> get discoveredDevices => _connectionManager.discoveredDevices;

  /// Check if Bluetooth is supported and enabled
  Future<bool> isBluetoothSupported() async {
    try {
      await _connectionManager.initialize();
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Get supported protocols for the connected device
  List<TBPPrinterProtocol> getSupportedProtocols() {
    // This would typically query the device capabilities
    // For now, return all protocols
    return TBPPrinterProtocol.values;
  }

  /// Get recommended paper settings for a protocol
  TBPPaperSettings getRecommendedPaperSettings(TBPPrinterProtocol protocol) {
    switch (protocol) {
      case TBPPrinterProtocol.cpcl:
        return const TBPPaperSettings(
          type: TBPPaperType.label,
          width: 832,
          height: 1000,
          resolution: 200,
        );
      case TBPPrinterProtocol.esc:
        return const TBPPaperSettings(
          type: TBPPaperType.continuous,
          width: 384,
          height: 0,
          resolution: 200,
        );
      case TBPPrinterProtocol.tspl:
        return const TBPPaperSettings(
          type: TBPPaperType.label,
          width: 832,
          height: 1000,
          resolution: 200,
        );
      case TBPPrinterProtocol.zpl:
        return const TBPPaperSettings(
          type: TBPPaperType.label,
          width: 832,
          height: 1000,
          resolution: 200,
        );
    }
  }

  /// Dispose of resources
  void dispose() {
    _connectionManager.dispose();
  }
}

 