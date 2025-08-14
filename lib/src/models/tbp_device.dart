import 'package:flutter/foundation.dart';

/// Represents a Bluetooth printer device
class TBPDevice {
  /// Device name
  final String? name;
  
  /// Device address (MAC address)
  final String address;
  
  /// Device class (major device class)
  final int deviceClass;
  
  /// Signal strength (RSSI)
  final int rssi;
  
  /// Whether the device is bonded/paired
  final bool isBonded;
  
  /// Whether the device is currently connected
  final bool isConnected;
  
  /// Device type (printer, scanner, etc.)
  final String? deviceType;
  
  /// Additional device information
  final Map<String, dynamic>? extraData;

  const TBPDevice({
    this.name,
    required this.address,
    required this.deviceClass,
    required this.rssi,
    this.isBonded = false,
    this.isConnected = false,
    this.deviceType,
    this.extraData,
  });

  /// Create a TBPDevice from a map (useful for platform channel communication)
  factory TBPDevice.fromMap(Map<String, dynamic> map) {
    return TBPDevice(
      name: map['name'] as String?,
      address: map['address'] as String,
      deviceClass: map['deviceClass'] as int? ?? 0,
      rssi: map['rssi'] as int? ?? 0,
      isBonded: map['isBonded'] as bool? ?? false,
      isConnected: map['isConnected'] as bool? ?? false,
      deviceType: map['deviceType'] as String?,
      extraData: map['extraData'] as Map<String, dynamic>?,
    );
  }

  /// Convert TBPDevice to a map for platform channel communication
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'address': address,
      'deviceClass': deviceClass,
      'rssi': rssi,
      'isBonded': isBonded,
      'isConnected': isConnected,
      'deviceType': deviceType,
      'extraData': extraData,
    };
  }

  /// Create a copy of this device with updated properties
  TBPDevice copyWith({
    String? name,
    String? address,
    int? deviceClass,
    int? rssi,
    bool? isBonded,
    bool? isConnected,
    String? deviceType,
    Map<String, dynamic>? extraData,
  }) {
    return TBPDevice(
      name: name ?? this.name,
      address: address ?? this.address,
      deviceClass: deviceClass ?? this.deviceClass,
      rssi: rssi ?? this.rssi,
      isBonded: isBonded ?? this.isBonded,
      isConnected: isConnected ?? this.isConnected,
      deviceType: deviceType ?? this.deviceType,
      extraData: extraData ?? this.extraData,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TBPDevice &&
        other.address == address;
  }

  @override
  int get hashCode => address.hashCode;

  @override
  String toString() {
    return 'TBPDevice(name: $name, address: $address, deviceClass: $deviceClass, rssi: $rssi, isBonded: $isBonded, isConnected: $isConnected)';
  }
} 