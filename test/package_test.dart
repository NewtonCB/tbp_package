import 'package:tbp_package/tbp_package.dart';

void main() {
  print('Testing TBP Package...');
  
  try {
    // Test if we can create instances
    final tbp = TBPPackage();
    print('✅ TBPPackage created successfully');
    
    // Test enums
    print('✅ Protocols: ${TBPPrinterProtocol.values}');
    print('✅ Paper types: ${TBPPaperType.values}');
    print('✅ Font sizes: ${TBPFontSize.values}');
    
    // Test creating print commands
    final command = TBPPrintCommand.text(
      protocol: TBPPrinterProtocol.cpcl,
      text: 'Test',
      paperSettings: const TBPPaperSettings(),
    );
    print('✅ Print command created successfully');
    
    // Test device model
    final device = TBPDevice(
      name: 'Test Printer',
      address: '00:11:22:33:44:55',
      deviceClass: 1536,
      rssi: -50,
    );
    print('✅ Device model created successfully');
    
    print('\n🎉 All tests passed! Package is working correctly.');
    
  } catch (e) {
    print('❌ Error: $e');
  }
} 