import 'tbp_enums.dart';

/// Constants for the TBP Package
class TBPConstants {
  // Method channel names
  static const String methodChannel = 'tbp_package';
  static const String eventChannel = 'tbp_package_events';
  
  // Method names
  static const String initBluetooth = 'initBluetooth';
  static const String startDiscovery = 'startDiscovery';
  static const String stopDiscovery = 'stopDiscovery';
  static const String connect = 'connect';
  static const String disconnect = 'disconnect';
  static const String sendData = 'sendData';
  static const String getPrinterStatus = 'getPrinterStatus';
  static const String getConnectionStatus = 'getConnectionStatus';
  
  // Default values
  static const int defaultTimeout = 30000; // 30 seconds
  static const int defaultRetryCount = 3;
  static const int defaultPageWidth = 832; // dots
  static const int defaultPageHeight = 1000; // dots
  static const int defaultResolution = 200; // DPI
  
  // Paper dimensions (in dots)
  static const Map<String, Map<String, int>> paperDimensions = {
    '3inch': {'width': 832, 'height': 1000},
    '4inch': {'width': 832, 'height': 1000},
    '6inch': {'width': 832, 'height': 1000},
  };
  
  // Font mappings
  static const Map<TBPFontSize, Map<String, int>> fontMappings = {
    TBPFontSize.size0: {'width': 16, 'height': 16},
    TBPFontSize.size1: {'width': 20, 'height': 20},
    TBPFontSize.size2: {'width': 24, 'height': 24},
    TBPFontSize.size3: {'width': 28, 'height': 28},
    TBPFontSize.size4: {'width': 32, 'height': 32},
    TBPFontSize.size5: {'width': 36, 'height': 36},
    TBPFontSize.size6: {'width': 40, 'height': 40},
    TBPFontSize.size7: {'width': 44, 'height': 44},
    TBPFontSize.size8: {'width': 48, 'height': 48},
    TBPFontSize.size9: {'width': 52, 'height': 52},
  };
  
  // Error messages
  static const String errorBluetoothNotSupported = 'Bluetooth is not supported on this device';
  static const String errorBluetoothNotEnabled = 'Bluetooth is not enabled';
  static const String errorPermissionDenied = 'Bluetooth permission denied';
  static const String errorDeviceNotFound = 'Device not found';
  static const String errorConnectionFailed = 'Connection failed';
  static const String errorNotConnected = 'Not connected to printer';
  static const String errorInvalidCommand = 'Invalid print command';
  static const String errorPrintFailed = 'Print operation failed';
} 