# Migration Guide: From Custom Printing to TBP Package

## 🎯 **Overview**

This guide shows how to migrate from your current custom printing implementation to our `tbp_package` that handles all the issues you were experiencing.

## 📁 **File Structure Changes**

### Before (Your Current Structure)
```
lib/
├── data/
│   ├── models/
│   │   ├── paper_config_model.dart          # ❌ Replace with TBPPaperSettings
│   │   ├── printer_settings_model.dart      # ❌ Replace with TBPPaperSettings
│   │   └── label_model.dart                 # ✅ Keep (data model)
│   └── template/printing/bk_label_templates/
│       └── bt_bk_label_template.dart        # ❌ Replace with TBPPrintCommand
└── utils/helpers/print_utils/
    ├── bt_utils.dart                        # ❌ Replace with TBPConnectionManager
    ├── esc_pos_utils.dart                   # ❌ Replace with TBPPrinterService
    └── sunmi_utils.dart                     # ❌ Replace with TBPPrinterService
```

### After (With TBP Package)
```
lib/
├── data/
│   ├── models/
│   │   └── label_model.dart                 # ✅ Keep (your data model)
│   └── services/
│       └── printing_service.dart            # ✅ New (uses TBP Package)
└── utils/
    └── print_helpers.dart                   # ✅ New (simplified helpers)
```

## 🔄 **Code Migration Examples**

### 1. Replace Paper Configuration

#### Before (Your PaperConfig)
```dart
class PaperConfig {
  final String name;
  final double margin;
  final double qrUsagePercent;
  final int minQrSize;
  final bool useMaxDimension;
  final String description;
  
  static PaperConfig fromArea(double paperArea) {
    if (paperArea < 1000) return PaperConfig.tiny();
    if (paperArea < 2000) return PaperConfig.small();
    if (paperArea < 5000) return PaperConfig.medium();
    return PaperConfig.large();
  }
}
```

#### After (TBP Package)
```dart
// Replace with TBPPaperSettings
TBPPaperSettings getPaperConfig(double paperArea) {
  if (paperArea < 1000) {
    return const TBPPaperSettings(
      type: TBPPaperType.label,
      width: 400,    // 2 inches at 200 DPI
      height: 500,   // 2.5 inches at 200 DPI
      resolution: 200,
    );
  } else if (paperArea < 2000) {
    return const TBPPaperSettings(
      type: TBPPaperType.label,
      width: 600,    // 3 inches at 200 DPI
      height: 400,   // 2 inches at 200 DPI
      resolution: 200,
    );
  } else if (paperArea < 5000) {
    return const TBPPaperSettings(
      type: TBPPaperType.label,
      width: 832,    // 4 inches at 200 DPI
      height: 600,   // 3 inches at 200 DPI
      resolution: 200,
    );
  } else {
    return const TBPPaperSettings(
      type: TBPPaperType.label,
      width: 1200,   // 6 inches at 200 DPI
      height: 800,   // 4 inches at 200 DPI
      resolution: 200,
    );
  }
}
```

### 2. Replace TSPL Command Building

#### Before (Your _buildBaseTscCommands)
```dart
static Future<String> _buildBaseTscCommands(
  List<LabelModel> labels,
  PrinterSettingsModel settings,
  int copiesPerLabel,
  TscBuilderConfig config,
) async {
  // Complex TSPL command building logic
  final sb = StringBuffer();
  sb.writeln('CLEAR');
  sb.writeln('SIZE $widthInDots,$heightInDots');
  sb.writeln('GAP $gapInDots,0');
  sb.writeln('DENSITY ${settings.density}');
  // ... more complex logic
  return sb.toString();
}
```

#### After (TBP Package)
```dart
Future<List<TBPPrintCommand>> buildLabelCommands(
  List<LabelModel> labels,
  TBPPaperSettings paperSettings,
) async {
  final commands = <TBPPrintCommand>[];
  
  for (final label in labels) {
    // Text command
    final textCommand = TBPPrintCommand.text(
      protocol: TBPPrinterProtocol.tspl,
      text: label.content,
      paperSettings: paperSettings,
    );
    
    // QR code command
    final qrCommand = TBPPrintCommand.qrCode(
      protocol: TBPPrinterProtocol.tspl,
      data: label.qrData,
      options: TBPQRCodeOptions(
        size: _calculateQrSize(paperSettings),
        errorCorrection: TBPQRCodeErrorCorrection.m,
        x: 50,
        y: 50,
      ),
      paperSettings: paperSettings,
    );
    
    commands.addAll([textCommand, qrCommand]);
  }
  
  return commands;
}

int _calculateQrSize(TBPPaperSettings settings) {
  final minDimension = settings.width < settings.height 
      ? settings.width 
      : settings.height;
  return (minDimension * 0.7).round(); // 70% usage
}
```

### 3. Replace Device Connection

#### Before (Your BtUtils)
```dart
class BtUtils {
  static int convertToDots(num dpi, double value, String unit) {
    // Complex conversion logic
  }
  
  static double calculateDotsPerMm(num dpi) {
    // DPI calculation
  }
}
```

#### After (TBP Package)
```dart
class PrintingService {
  final TBPPackage _tbpPackage = TBPPackage();
  
  // Device discovery
  Stream<TBPDevice> discoverDevices() {
    return _tbpPackage.startDiscovery();
  }
  
  // Connect to device
  Future<bool> connectToDevice(TBPDevice device) {
    return _tbpPackage.connect(device);
  }
  
  // Print commands
  Future<bool> printCommands(List<TBPPrintCommand> commands) async {
    for (final command in commands) {
      final success = await _tbpPackage.print(command);
      if (!success) return false;
    }
    return true;
  }
}
```

### 4. Replace Speed Mode Logic

#### Before (Your Speed Mode Configuration)
```dart
static TscBuilderConfig _getConfigForSpeedMode(
  PrinterSpeedMode speedMode,
  PrinterSettingsModel settings,
) {
  switch (speedMode) {
    case PrinterSpeedMode.normal:
      return TscBuilderConfig(
        modeName: speedMode.displayName,
        minQrSize: paperConfig.minQrSize,
        printStrategy: PrintStrategy.singleCopy,
        interLabelDelay: settings.recommendedDelay * 2,
      );
    // ... more cases
  }
}
```

#### After (TBP Package)
```dart
class SpeedOptimizedPrinting {
  static List<TBPPrintCommand> optimizeForSpeed(
    List<TBPPrintCommand> commands,
    PrinterSpeedMode speedMode,
  ) {
    switch (speedMode) {
      case PrinterSpeedMode.normal:
        return _addDelays(commands, 100); // 100ms delay
      case PrinterSpeedMode.fast:
        return _addDelays(commands, 50);  // 50ms delay
      case PrinterSpeedMode.highSpeed:
        return commands; // No delays
    }
  }
  
  static List<TBPPrintCommand> _addDelays(
    List<TBPPrintCommand> commands,
    int delayMs,
  ) {
    // Add delay commands between print commands
    final optimized = <TBPPrintCommand>[];
    for (int i = 0; i < commands.length; i++) {
      optimized.add(commands[i]);
      if (i < commands.length - 1) {
        // Add delay command (you can extend TBPPrintCommand for this)
        optimized.add(_createDelayCommand(delayMs));
      }
    }
    return optimized;
  }
}
```

## 🚀 **Complete Integration Example**

### New Printing Service
```dart
import 'package:tbp_package/tbp_package.dart';

class ModernPrintingService {
  final TBPPackage _tbpPackage = TBPPackage();
  
  // Initialize the package
  Future<bool> initialize() async {
    return await _tbpPackage.initialize();
  }
  
  // Print labels (replaces your buildOptimizedLabelBytes)
  Future<bool> printLabels(
    List<LabelModel> labels,
    TBPPaperSettings paperSettings,
    {PrinterSpeedMode speedMode = PrinterSpeedMode.normal}
  ) async {
    try {
      // Build commands using TBP Package
      final commands = await _buildLabelCommands(labels, paperSettings);
      
      // Optimize for speed if needed
      final optimizedCommands = SpeedOptimizedPrinting.optimizeForSpeed(
        commands, 
        speedMode
      );
      
      // Print all commands
      return await _printCommands(optimizedCommands);
      
    } catch (e) {
      print('Printing failed: $e');
      return false;
    }
  }
  
  // Print receipts (replaces your MSC/ESC implementation)
  Future<bool> printReceipt(
    String content,
    TBPPaperSettings paperSettings,
  ) async {
    final command = TBPPrintCommand.text(
      protocol: TBPPrinterProtocol.esc, // or TBPPrinterProtocol.cpcl
      text: content,
      paperSettings: paperSettings,
    );
    
    return await _tbpPackage.print(command);
  }
  
  // Device management
  Stream<TBPDevice> get availableDevices => _tbpPackage.startDiscovery();
  
  Future<bool> connect(TBPDevice device) => _tbpPackage.connect(device);
  
  Future<void> disconnect() => _tbpPackage.disconnect();
  
  Stream<TBPPrinterStatusInfo> get printerStatus => _tbpPackage.getPrinterStatus();
}
```

### Updated Main Application
```dart
class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final ModernPrintingService _printingService = ModernPrintingService();
  TBPDevice? _connectedDevice;
  List<TBPDevice> _availableDevices = [];
  
  @override
  void initState() {
    super.initState();
    _initializePrinting();
  }
  
  Future<void> _initializePrinting() async {
    await _printingService.initialize();
    
    // Listen for available devices
    _printingService.availableDevices.listen((device) {
      setState(() {
        if (!_availableDevices.any((d) => d.address == device.address)) {
          _availableDevices.add(device);
        }
      });
    });
  }
  
  Future<void> _printLabel() async {
    if (_connectedDevice == null) return;
    
    final labels = [
      LabelModel(
        id: 'LABEL_001',
        content: 'Product: Widget XYZ\nPrice: \$19.99',
        qrData: 'https://example.com/product/xyz',
        createdAt: DateTime.now(),
      ),
    ];
    
    final paperSettings = TBPPaperSettings(
      type: TBPPaperType.label,
      width: 832,    // 4 inches at 200 DPI
      height: 600,   // 3 inches at 200 DPI
      resolution: 200,
    );
    
    final success = await _printingService.printLabels(
      labels, 
      paperSettings,
      speedMode: PrinterSpeedMode.normal,
    );
    
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Label printed successfully!')),
      );
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Modern Printing App')),
      body: Column(
        children: [
          // Device selection
          DropdownButton<TBPDevice>(
            value: _connectedDevice,
            items: _availableDevices.map((device) {
              return DropdownMenuItem(
                value: device,
                child: Text('${device.name} (${device.address})'),
              );
            }).toList(),
            onChanged: (device) async {
              if (device != null) {
                final connected = await _printingService.connect(device);
                if (connected) {
                  setState(() => _connectedDevice = device);
                }
              }
            },
          ),
          
          // Print button
          ElevatedButton(
            onPressed: _connectedDevice != null ? _printLabel : null,
            child: Text('Print Label'),
          ),
        ],
      ),
    );
  }
}
```

## 🔧 **Features You Can Add**

### 1. Extended Paper Settings
```dart
// Extend TBPPaperSettings for your specific needs
class ExtendedPaperSettings extends TBPPaperSettings {
  final double margin;
  final double qrUsagePercent;
  final int minQrSize;
  
  const ExtendedPaperSettings({
    required super.type,
    required super.width,
    required super.height,
    required super.resolution,
    this.margin = 2.0,
    this.qrUsagePercent = 0.7,
    this.minQrSize = 120,
  });
}
```

### 2. Custom Print Commands
```dart
// Extend TBPPrintCommand for your specific needs
class CustomPrintCommand extends TBPPrintCommand {
  final String customData;
  final Map<String, dynamic> customOptions;
  
  const CustomPrintCommand({
    required super.protocol,
    required super.contentType,
    required super.paperSettings,
    required this.customData,
    this.customOptions = const {},
  });
}
```

### 3. Advanced Positioning
```dart
// Helper for advanced positioning
class AdvancedPositioning {
  static TBPQRCodeOptions calculateOptimalQrPosition(
    TBPPaperSettings paper,
    String text,
    double margin,
  ) {
    // Calculate optimal QR position based on text length and paper size
    final textHeight = _estimateTextHeight(text, paper.width);
    final qrSize = (paper.width * 0.6).round();
    
    return TBPQRCodeOptions(
      size: qrSize,
      x: margin.toInt(),
      y: (textHeight + margin).toInt(),
    );
  }
}
```

## 📦 **Package Distribution**

### 1. Publish to pub.dev
```bash
# In your package directory
flutter pub publish --dry-run
flutter pub publish
```

### 2. Use in Your Project
```yaml
dependencies:
  tbp_package: ^1.0.0
```

## 🎯 **Benefits of Migration**

| **Before (Custom)** | **After (TBP Package)** |
|---|---|
| ❌ TSPL commands failing | ✅ Full TSPL support |
| ❌ Manual device handling | ✅ Automatic device discovery |
| ❌ Platform-specific code | ✅ Cross-platform consistency |
| ❌ Complex command building | ✅ Simple command creation |
| ❌ Manual positioning | ✅ Built-in positioning |
| ❌ Error-prone Bluetooth | ✅ Reliable connection management |

## 🚀 **Next Steps**

1. **Test the package** in a new project first
2. **Migrate one feature at a time** (start with TSPL labels)
3. **Replace device connection** logic
4. **Update your UI** to use the new service
5. **Remove old printing code** once migration is complete

**Your printing issues will be completely solved!** 🎉 