# TBP Package - Thermal Bluetooth Printer Package

A Flutter package for thermal Bluetooth label printing supporting multiple protocols (CPCL, ESC, TSPL, ZPL) on both iOS and Android platforms.

## Features

- Multi-platform support (iOS & Android)
- Multiple printer protocols (CPCL, ESC, TSPL, ZPL)
- Bluetooth device discovery and connection
- Text, barcode, QR code, and image printing
- Real-time status monitoring
- Event streams for connections and devices

## Installation

Add to your `pubspec.yaml`:

```yaml
dependencies:
  tbp_package: ^1.0.0
```

## Usage

```dart
import 'package:tbp_package/tbp_package.dart';

void main() async {
  final tbp = TBPPackage();
  await tbp.initialize();
  
  // Start device discovery
  await tbp.startDiscovery();
  
  // Listen to discovered devices
  tbp.discoveredDevicesStream.listen((devices) {
    print('Found ${devices.length} devices');
  });
  
  // Connect to a device
  if (tbp.discoveredDevices.isNotEmpty) {
    await tbp.connect(tbp.discoveredDevices.first);
  }
  
  // Print text
  await tbp.printText(
    text: 'Hello World!',
    protocol: TBPPrinterProtocol.cpcl,
  );
}
```

## Supported Protocols

- **CPCL**: Label printing with complex layouts
- **ESC**: Receipt printing (point-of-sale)
- **TSPL**: Label-specific printing
- **ZPL**: Professional label applications

## Platform Setup

### Android
Add Bluetooth permissions to `AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.BLUETOOTH" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
```

### iOS
Add Bluetooth usage descriptions to `Info.plist`:
```xml
<key>NSBluetoothAlwaysUsageDescription</key>
<string>This app needs Bluetooth to connect to printers</string>
```

## License

MIT License 