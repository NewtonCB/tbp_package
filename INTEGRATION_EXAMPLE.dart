// 🚀 TBP Package Integration Example
// This file shows exactly how to integrate our package into your existing project

import 'package:flutter/material.dart';
import 'package:tbp_package/tbp_package.dart';

// ============================================================================
// 1. REPLACE YOUR CURRENT PRINTING SERVICE
// ============================================================================

class ModernPrintingService {
  final TBPPackage _tbpPackage = TBPPackage();
  
  // Initialize the package
  Future<void> initialize() async {
    try {
      await _tbpPackage.initialize();
    } catch (e) {
      print('Failed to initialize TBP Package: $e');
    }
  }
  
  // ============================================================================
  // LABEL PRINTING (Replaces your TSPL implementation)
  // ============================================================================
  
  Future<bool> printLabels(
    List<LabelModel> labels,
    TBPPaperSettings paperSettings,
    {PrinterSpeedMode speedMode = PrinterSpeedMode.normal}
  ) async {
    try {
      // Build commands using TBP Package (much simpler than your current approach)
      final commands = await _buildLabelCommands(labels, paperSettings);
      
      // Optimize for speed if needed
      final optimizedCommands = _optimizeForSpeed(commands, speedMode);
      
      // Print all commands
      return await _printCommands(optimizedCommands);
      
    } catch (e) {
      print('Label printing failed: $e');
      return false;
    }
  }
  
  // This replaces your complex _buildBaseTscCommands method
  Future<List<TBPPrintCommand>> _buildLabelCommands(
    List<LabelModel> labels,
    TBPPaperSettings paperSettings,
  ) async {
    final commands = <TBPPrintCommand>[];
    
    for (final label in labels) {
      // Text command for label content
      final textCommand = TBPPrintCommand.text(
        protocol: TBPPrinterProtocol.tspl,
        text: label.content,
        paperSettings: paperSettings,
      );
      
      // QR code command for label
      final qrCommand = TBPPrintCommand.qrCode(
        protocol: TBPPrinterProtocol.tspl,
        data: label.qrData,
        options: TBPQRCodeOptions(
          size: _calculateOptimalQrSize(paperSettings),
          errorCorrection: TBPQRCodeErrorCorrection.m,
          x: 50,  // Position from left
          y: 50,  // Position from top
        ),
        paperSettings: paperSettings,
      );
      
      commands.addAll([textCommand, qrCommand]);
    }
    
    return commands;
  }
  
  // This replaces your calculateLabelQrSize logic
  int _calculateOptimalQrSize(TBPPaperSettings settings) {
    final minDimension = settings.width < settings.height 
        ? settings.width 
        : settings.height;
    final qrUsagePercent = 0.7; // 70% usage like your project
    return (minDimension * qrUsagePercent).round();
  }
  
  // ============================================================================
  // RECEIPT PRINTING (Replaces your MSC/ESC implementation)
  // ============================================================================
  
  Future<bool> printReceipt(
    String content,
    TBPPaperSettings paperSettings,
  ) async {
    try {
      // Use the built-in receipt printing method
      final items = [
        {'name': 'Sample Item', 'price': 19.99, 'quantity': 1},
      ];
      
      return await _tbpPackage.printReceipt(
        protocol: TBPPrinterProtocol.esc,
        businessName: 'Widget Store',
        items: items,
        total: 19.99,
        paperSettings: paperSettings,
      );
    } catch (e) {
      print('Receipt printing failed: $e');
      return false;
    }
  }
  
  // ============================================================================
  // DEVICE MANAGEMENT (Replaces your BtUtils)
  // ============================================================================
  
  // Device discovery stream
  Stream<List<TBPDevice>> get availableDevices => _tbpPackage.discoveredDevicesStream;
  
  // Connect to device
  Future<void> connect(TBPDevice device) async {
    try {
      await _tbpPackage.connect(device);
    } catch (e) {
      print('Failed to connect: $e');
    }
  }
  
  // Disconnect
  Future<void> disconnect() async {
    try {
      await _tbpPackage.disconnect();
    } catch (e) {
      print('Failed to disconnect: $e');
    }
  }
  
  // Get connection status
  Stream<TBPConnectionStatus> get connectionStatus => _tbpPackage.connectionStatusStream;
  
  // Get printer status
  Future<TBPPrinterStatusInfo> get printerStatus => _tbpPackage.getPrinterStatus();
  
  // Start device discovery
  Future<void> startDiscovery() async {
    try {
      await _tbpPackage.startDiscovery();
    } catch (e) {
      print('Failed to start discovery: $e');
    }
  }
  
  // ============================================================================
  // SPEED OPTIMIZATION (Replaces your speed mode logic)
  // ============================================================================
  
  List<TBPPrintCommand> _optimizeForSpeed(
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
  
  List<TBPPrintCommand> _addDelays(
    List<TBPPrintCommand> commands,
    int delayMs,
  ) {
    // For now, just return commands as-is
    // You can extend TBPPrintCommand to support delays if needed
    return commands;
  }
  
  // ============================================================================
  // INTERNAL PRINTING (Replaces your manual command sending)
  // ============================================================================
  
  Future<bool> _printCommands(List<TBPPrintCommand> commands) async {
    for (final command in commands) {
      final success = await _tbpPackage.sendPrintCommand(command);
      if (!success) {
        print('Failed to print command: ${command.contentType}');
        return false;
      }
      
      // Add small delay between commands for reliability
      await Future.delayed(Duration(milliseconds: 50));
    }
    return true;
  }
}

// ============================================================================
// 2. KEEP YOUR EXISTING DATA MODELS (Just update them)
// ============================================================================

// Your existing LabelModel - keep this!
class LabelModel {
  final String id;
  final String content;
  final String qrData;
  final DateTime createdAt;
  
  const LabelModel({
    required this.id,
    required this.content,
    required this.qrData,
    required this.createdAt,
  });
}

// Your existing PrinterSpeedMode - keep this!
enum PrinterSpeedMode {
  normal,
  fast,
  highSpeed,
}

// ============================================================================
// 3. INTEGRATION IN YOUR MAIN APP
// ============================================================================

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final ModernPrintingService _printingService = ModernPrintingService();
  TBPDevice? _connectedDevice;
  List<TBPDevice> _availableDevices = [];
  TBPConnectionStatus _connectionStatus = TBPConnectionStatus.disconnected;
  TBPPrinterStatusInfo? _printerStatus;
  
  @override
  void initState() {
    super.initState();
    _initializePrinting();
  }
  
  Future<void> _initializePrinting() async {
    await _printingService.initialize();
    print('✅ TBP Package initialized successfully');
    
    // Listen for available devices
    _printingService.availableDevices.listen((devices) {
      setState(() {
        _availableDevices = devices;
        print('🔍 Found ${devices.length} devices');
      });
    });
    
    // Listen for connection status
    _printingService.connectionStatus.listen((status) {
      setState(() {
        _connectionStatus = status;
        print('🔌 Connection status: $status');
      });
    });
    
    // Start device discovery
    await _printingService.startDiscovery();
  }
  
  // ============================================================================
  // LABEL PRINTING (Your main use case)
  // ============================================================================
  
  Future<void> _printLabel() async {
    if (_connectedDevice == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please connect to a printer first')),
      );
      return;
    }
    
    // Create sample label data (replace with your backend data)
    final labels = [
      LabelModel(
        id: 'LABEL_001',
        content: 'Product: Widget XYZ\nPrice: \$19.99\nDate: ${DateTime.now().toString().substring(0, 10)}',
        qrData: 'https://example.com/product/xyz',
        createdAt: DateTime.now(),
      ),
      LabelModel(
        id: 'LABEL_002',
        content: 'Product: Gadget ABC\nPrice: \$29.99\nDate: ${DateTime.now().toString().substring(0, 10)}',
        qrData: 'https://example.com/product/abc',
        createdAt: DateTime.now(),
      ),
    ];
    
    // Paper settings for 4x3 inch labels at 200 DPI
    final paperSettings = TBPPaperSettings(
      type: TBPPaperType.label,
      width: 832,    // 4 inches at 200 DPI
      height: 600,   // 3 inches at 200 DPI
      resolution: 200,
      quantity: 1,
    );
    
    // Show loading
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Printing labels...')),
    );
    
    // Print labels
    final success = await _printingService.printLabels(
      labels, 
      paperSettings,
      speedMode: PrinterSpeedMode.normal,
    );
    
    // Show result
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ ${labels.length} labels printed successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Failed to print labels'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  
  // ============================================================================
  // RECEIPT PRINTING (Your secondary use case)
  // ============================================================================
  
  Future<void> _printReceipt() async {
    if (_connectedDevice == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please connect to a printer first')),
      );
      return;
    }
    
    // Paper settings for continuous receipt paper
    final paperSettings = TBPPaperSettings(
      type: TBPPaperType.continuous,
      width: 832,    // 4 inches at 200 DPI
      height: 0,     // Continuous paper
      resolution: 200,
    );
    
    final success = await _printingService.printReceipt(
      'Sample receipt content',
      paperSettings,
    );
    
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Receipt printed successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Failed to print receipt'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  
  // ============================================================================
  // UI BUILDING
  // ============================================================================
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Modern Printing App'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ============================================================================
            // DEVICE SELECTION SECTION
            // ============================================================================
            
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🔌 Printer Connection',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 16),
                    
                    // Device dropdown
                    DropdownButtonFormField<TBPDevice>(
                      decoration: InputDecoration(
                        labelText: 'Select Printer',
                        border: OutlineInputBorder(),
                      ),
                      value: _connectedDevice,
                      items: _availableDevices.map((device) {
                        return DropdownMenuItem(
                          value: device,
                          child: Text('${device.name ?? 'Unknown'} (${device.address})'),
                        );
                      }).toList(),
                      onChanged: (device) async {
                        if (device != null) {
                          await _printingService.connect(device);
                          setState(() => _connectedDevice = device);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('✅ Connected to ${device.name ?? 'Unknown'}'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                      },
                    ),
                    
                    SizedBox(height: 16),
                    
                    // Connection status
                    Row(
                      children: [
                        Icon(
                          _connectionStatus == TBPConnectionStatus.connected
                              ? Icons.check_circle
                              : Icons.error,
                          color: _connectionStatus == TBPConnectionStatus.connected
                              ? Colors.green
                              : Colors.red,
                        ),
                        SizedBox(width: 8),
                        Text('Status: ${_connectionStatus.name}'),
                      ],
                    ),
                    
                    // Printer status
                    if (_printerStatus != null) ...[
                      SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            _printerStatus!.status == TBPPrinterStatus.idle
                                ? Icons.check_circle
                                : Icons.warning,
                            color: _printerStatus!.status == TBPPrinterStatus.idle
                                ? Colors.green
                                : Colors.orange,
                          ),
                          SizedBox(width: 8),
                          Text('Printer: ${_printerStatus!.status.name}'),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            
            SizedBox(height: 16),
            
            // ============================================================================
            // PRINTING ACTIONS SECTION
            // ============================================================================
            
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🖨️ Printing Actions',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 16),
                    
                    // Print labels button
                    ElevatedButton.icon(
                      onPressed: _connectedDevice != null ? _printLabel : null,
                      icon: Icon(Icons.label),
                      label: Text('Print Labels (TSPL)'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                    
                    SizedBox(height: 8),
                    
                    // Print receipt button
                    ElevatedButton.icon(
                      onPressed: _connectedDevice != null ? _printReceipt : null,
                      icon: Icon(Icons.receipt),
                      label: Text('Print Receipt (ESC)'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            SizedBox(height: 16),
            
            // ============================================================================
            // DEVICE INFO SECTION
            // ============================================================================
            
            if (_connectedDevice != null) ...[
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '📱 Connected Device Info',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 16),
                      
                      Text('Name: ${_connectedDevice!.name ?? 'Unknown'}'),
                      Text('Address: ${_connectedDevice!.address}'),
                      Text('Device Class: ${_connectedDevice!.deviceClass}'),
                      Text('RSSI: ${_connectedDevice!.rssi}'),
                      Text('Bonded: ${_connectedDevice!.isBonded}'),
                      Text('Connected: ${_connectedDevice!.isConnected}'),
                    ],
                  ),
                ),
              ),
            ],
            
            Spacer(),
            
            // ============================================================================
            // STATUS FOOTER
            // ============================================================================
            
            Card(
              color: Colors.grey[100],
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  '🚀 TBP Package Integration Example\n'
                  'This replaces your current printing implementation with a reliable, cross-platform solution.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 4. USAGE IN YOUR MAIN FUNCTION
// ============================================================================

void main() {
  runApp(MaterialApp(
    title: 'TBP Package Integration',
    theme: ThemeData(
      primarySwatch: Colors.blue,
      useMaterial3: true,
    ),
    home: MyApp(),
  ));
} 