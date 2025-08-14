import 'dart:async';
import 'package:flutter/services.dart';
import '../models/tbp_device.dart';
import '../utils/tbp_constants.dart';
import '../utils/tbp_enums.dart';
import '../utils/tbp_exceptions.dart';

/// Manages Bluetooth connections to thermal printers
class TBPConnectionManager {
  static const MethodChannel _methodChannel = MethodChannel(TBPConstants.methodChannel);
  static const EventChannel _eventChannel = EventChannel(TBPConstants.eventChannel);
  
  static final TBPConnectionManager _instance = TBPConnectionManager._internal();
  factory TBPConnectionManager() => _instance;
  TBPConnectionManager._internal();

  /// Currently connected device
  TBPDevice? _connectedDevice;
  
  /// Current connection status
  TBPConnectionStatus _connectionStatus = TBPConnectionStatus.disconnected;
  
  /// Stream controller for connection status updates
  final StreamController<TBPConnectionStatus> _connectionStatusController = 
      StreamController<TBPConnectionStatus>.broadcast();
  
  /// Stream controller for discovered devices
  final StreamController<List<TBPDevice>> _discoveredDevicesController = 
      StreamController<List<TBPDevice>>.broadcast();
  
  /// Stream controller for connection events
  final StreamController<TBPDevice> _connectionEventsController = 
      StreamController<TBPDevice>.broadcast();
  
  /// List of discovered devices
  final List<TBPDevice> _discoveredDevices = [];
  
  /// Stream subscriptions
  StreamSubscription? _eventSubscription;
  
  /// Initialize the connection manager
  Future<void> initialize() async {
    try {
      // Set up event channel listener
      _eventSubscription = _eventChannel.receiveBroadcastStream().listen(
        _handleEvent,
        onError: _handleError,
      );
      
      // Initialize Bluetooth
      await _methodChannel.invokeMethod(TBPConstants.initBluetooth);
    } catch (e) {
      throw TBPException('Failed to initialize connection manager: $e');
    }
  }

  /// Get the current connection status
  TBPConnectionStatus get connectionStatus => _connectionStatus;
  
  /// Get the currently connected device
  TBPDevice? get connectedDevice => _connectedDevice;
  
  /// Get stream of connection status updates
  Stream<TBPConnectionStatus> get connectionStatusStream => 
      _connectionStatusController.stream;
  
  /// Get stream of discovered devices
  Stream<List<TBPDevice>> get discoveredDevicesStream => 
      _discoveredDevicesController.stream;
  
  /// Get stream of connection events
  Stream<TBPDevice> get connectionEventsStream => 
      _connectionEventsController.stream;

  /// Start discovering Bluetooth devices
  Future<void> startDiscovery() async {
    try {
      _discoveredDevices.clear();
      _discoveredDevicesController.add(_discoveredDevices);
      
      await _methodChannel.invokeMethod(TBPConstants.startDiscovery);
    } catch (e) {
      throw TBPException('Failed to start device discovery: $e');
    }
  }

  /// Stop discovering Bluetooth devices
  Future<void> stopDiscovery() async {
    try {
      await _methodChannel.invokeMethod(TBPConstants.stopDiscovery);
    } catch (e) {
      throw TBPException('Failed to stop device discovery: $e');
    }
  }

  /// Connect to a Bluetooth device
  Future<void> connect(TBPDevice device) async {
    try {
      _connectionStatus = TBPConnectionStatus.connecting;
      _connectionStatusController.add(_connectionStatus);
      
      final result = await _methodChannel.invokeMethod(
        TBPConstants.connect,
        device.toMap(),
      );
      
      if (result == true) {
        _connectedDevice = device.copyWith(isConnected: true);
        _connectionStatus = TBPConnectionStatus.connected;
        _connectionEventsController.add(_connectedDevice!);
      } else {
        _connectionStatus = TBPConnectionStatus.failed;
        throw TBPException('Connection failed');
      }
      
      _connectionStatusController.add(_connectionStatus);
    } catch (e) {
      _connectionStatus = TBPConnectionStatus.failed;
      _connectionStatusController.add(_connectionStatus);
      throw TBPException('Failed to connect to device: $e');
    }
  }

  /// Disconnect from the current device
  Future<void> disconnect() async {
    try {
      if (_connectedDevice == null) return;
      
      await _methodChannel.invokeMethod(TBPConstants.disconnect);
      
      _connectedDevice = null;
      _connectionStatus = TBPConnectionStatus.disconnected;
      _connectionStatusController.add(_connectionStatus);
    } catch (e) {
      throw TBPException('Failed to disconnect: $e');
    }
  }

  /// Get the current connection status from the platform
  Future<TBPConnectionStatus> getConnectionStatus() async {
    try {
      final status = await _methodChannel.invokeMethod(TBPConstants.getConnectionStatus);
      _connectionStatus = TBPConnectionStatus.values[status as int? ?? 0];
      return _connectionStatus;
    } catch (e) {
      throw TBPException('Failed to get connection status: $e');
    }
  }

  /// Handle events from the platform
  void _handleEvent(dynamic event) {
    if (event is Map<String, dynamic>) {
      final eventType = event['type'] as String?;
      
      switch (eventType) {
        case 'device_discovered':
          _handleDeviceDiscovered(event);
          break;
        case 'connection_status_changed':
          _handleConnectionStatusChanged(event);
          break;
        case 'device_connected':
          _handleDeviceConnected(event);
          break;
        case 'device_disconnected':
          _handleDeviceDisconnected(event);
          break;
      }
    }
  }

  /// Handle device discovered event
  void _handleDeviceDiscovered(Map<String, dynamic> event) {
    final device = TBPDevice.fromMap(event['device'] as Map<String, dynamic>);
    
    // Check if device is already in the list
    final existingIndex = _discoveredDevices.indexWhere(
      (d) => d.address == device.address
    );
    
    if (existingIndex >= 0) {
      _discoveredDevices[existingIndex] = device;
    } else {
      _discoveredDevices.add(device);
    }
    
    _discoveredDevicesController.add(_discoveredDevices);
  }

  /// Handle connection status changed event
  void _handleConnectionStatusChanged(Map<String, dynamic> event) {
    final status = TBPConnectionStatus.values[event['status'] as int? ?? 0];
    _connectionStatus = status;
    _connectionStatusController.add(status);
  }

  /// Handle device connected event
  void _handleDeviceConnected(Map<String, dynamic> event) {
    final device = TBPDevice.fromMap(event['device'] as Map<String, dynamic>);
    _connectedDevice = device;
    _connectionStatus = TBPConnectionStatus.connected;
    _connectionStatusController.add(_connectionStatus);
    _connectionEventsController.add(device);
  }

  /// Handle device disconnected event
  void _handleDeviceDisconnected(Map<String, dynamic> event) {
    _connectedDevice = null;
    _connectionStatus = TBPConnectionStatus.disconnected;
    _connectionStatusController.add(_connectionStatus);
  }

  /// Handle errors from the platform
  void _handleError(dynamic error) {
    // Handle platform errors
    print('TBP Connection Manager Error: $error');
  }

  /// Check if a device is currently connected
  bool get isConnected => _connectedDevice != null && 
                         _connectionStatus == TBPConnectionStatus.connected;

  /// Get the list of discovered devices
  List<TBPDevice> get discoveredDevices => List.unmodifiable(_discoveredDevices);

  /// Dispose of resources
  void dispose() {
    _eventSubscription?.cancel();
    _connectionStatusController.close();
    _discoveredDevicesController.close();
    _connectionEventsController.close();
  }
}

 