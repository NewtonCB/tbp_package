import 'package:flutter/material.dart';
import 'package:tbp_package/tbp_package.dart';

void main() {
  runApp(const TBPExampleApp());
}

class TBPExampleApp extends StatelessWidget {
  const TBPExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TBP Package Example',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const TBPExamplePage(),
    );
  }
}

class TBPExamplePage extends StatefulWidget {
  const TBPExamplePage({super.key});

  @override
  State<TBPExamplePage> createState() => _TBPExamplePageState();
}

class _TBPExamplePageState extends State<TBPExamplePage> {
  final TBPPackage _tbp = TBPPackage();
  List<TBPDevice> _discoveredDevices = [];
  TBPDevice? _connectedDevice;
  TBPConnectionStatus _connectionStatus = TBPConnectionStatus.disconnected;
  bool _isDiscovering = false;
  String _statusMessage = 'Initializing...';

  @override
  void initState() {
    super.initState();
    _initializeTBP();
  }

  Future<void> _initializeTBP() async {
    try {
      await _tbp.initialize();
      _setupListeners();
      setState(() {
        _statusMessage = 'Ready';
      });
    } catch (e) {
      setState(() {
        _statusMessage = 'Initialization failed: $e';
      });
    }
  }

  void _setupListeners() {
    _tbp.connectionStatusStream.listen((status) {
      setState(() {
        _connectionStatus = status;
        _statusMessage = 'Connection: ${status.name}';
      });
    });

    _tbp.discoveredDevicesStream.listen((devices) {
      setState(() {
        _discoveredDevices = devices;
      });
    });

    _tbp.connectionEventsStream.listen((device) {
      setState(() {
        _connectedDevice = device;
      });
    });
  }

  Future<void> _startDiscovery() async {
    try {
      setState(() {
        _isDiscovering = true;
        _statusMessage = 'Discovering devices...';
      });
      
      await _tbp.startDiscovery();
    } catch (e) {
      setState(() {
        _statusMessage = 'Discovery failed: $e';
      });
    }
  }

  Future<void> _stopDiscovery() async {
    try {
      await _tbp.stopDiscovery();
      setState(() {
        _isDiscovering = false;
        _statusMessage = 'Discovery stopped';
      });
    } catch (e) {
      setState(() {
        _statusMessage = 'Stop discovery failed: $e';
      });
    }
  }

  Future<void> _connectToDevice(TBPDevice device) async {
    try {
      setState(() {
        _statusMessage = 'Connecting to ${device.name}...';
      });
      
      await _tbp.connect(device);
      setState(() {
        _statusMessage = 'Connected to ${device.name}';
      });
    } catch (e) {
      setState(() {
        _statusMessage = 'Connection failed: $e';
      });
    }
  }

  Future<void> _disconnect() async {
    try {
      await _tbp.disconnect();
      setState(() {
        _connectedDevice = null;
        _statusMessage = 'Disconnected';
      });
    } catch (e) {
      setState(() {
        _statusMessage = 'Disconnect failed: $e';
      });
    }
  }

  Future<void> _printSampleText() async {
    if (_connectedDevice == null) {
      setState(() {
        _statusMessage = 'No device connected';
      });
      return;
    }

    try {
      setState(() {
        _statusMessage = 'Printing...';
      });
      
      await _tbp.printText(
        text: 'Hello from TBP Package!\nSample Text Print\n${DateTime.now()}',
        protocol: TBPPrinterProtocol.cpcl,
        formatting: const TBPTextFormatting(
          fontSize: TBPFontSize.size2,
          x: 10,
          y: 10,
        ),
      );
      
      setState(() {
        _statusMessage = 'Print successful!';
      });
    } catch (e) {
      setState(() {
        _statusMessage = 'Print failed: $e';
      });
    }
  }

  Future<void> _printBarcode() async {
    if (_connectedDevice == null) {
      setState(() {
        _statusMessage = 'No device connected';
      });
      return;
    }

    try {
      setState(() {
        _statusMessage = 'Printing barcode...';
      });
      
      await _tbp.printBarcode(
        data: '123456789',
        protocol: TBPPrinterProtocol.cpcl,
        options: const TBPBarcodeOptions(
          type: TBPBarcodeType.code128,
          height: 50,
          width: 2,
          x: 10,
          y: 50,
        ),
      );
      
      setState(() {
        _statusMessage = 'Barcode printed!';
      });
    } catch (e) {
      setState(() {
        _statusMessage = 'Barcode print failed: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TBP Package Example'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Status: $_statusMessage',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text('Connection: ${_connectionStatus.name}'),
                    if (_connectedDevice != null)
                      Text('Connected to: ${_connectedDevice!.name ?? "Unknown"}'),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Control Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isDiscovering ? _stopDiscovery : _startDiscovery,
                    child: Text(_isDiscovering ? 'Stop Discovery' : 'Start Discovery'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _connectedDevice != null ? _disconnect : null,
                    child: const Text('Disconnect'),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Print Buttons
            if (_connectedDevice != null) ...[
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _printSampleText,
                      child: const Text('Print Text'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _printBarcode,
                      child: const Text('Print Barcode'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
            
            // Discovered Devices
            Expanded(
              child: Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        'Discovered Devices (${_discoveredDevices.length})',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _discoveredDevices.length,
                        itemBuilder: (context, index) {
                          final device = _discoveredDevices[index];
                          final isConnected = _connectedDevice?.address == device.address;
                          
                          return ListTile(
                            title: Text(device.name ?? 'Unknown Device'),
                            subtitle: Text(device.address),
                            trailing: isConnected
                                ? const Icon(Icons.check_circle, color: Colors.green)
                                : ElevatedButton(
                                    onPressed: () => _connectToDevice(device),
                                    child: const Text('Connect'),
                                  ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _tbp.dispose();
    super.dispose();
  }
} 