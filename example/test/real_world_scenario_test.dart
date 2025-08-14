import 'package:flutter_test/flutter_test.dart';
import 'package:tbp_package/tbp_package.dart';

void main() {
  group('Real-World Label Printing Scenario Test', () {
    
    test('Package can handle TSPL label printing workflow', () {
      // Test 1: Create printer settings for label printing
      final printerSettings = TBPPaperSettings(
        type: TBPPaperType.label,
        width: 832,    // 4 inches at 200 DPI
        height: 600,   // 3 inches at 200 DPI
        resolution: 200,
        quantity: 1,
      );
      
      // Test 2: Create label data from backend (like user's LabelModel)
      final labelData = {
        'id': 'LABEL_001',
        'content': 'Product: Widget XYZ\nPrice: \$19.99\nDate: 2024-08-14',
        'qrData': 'https://example.com/product/xyz',
        'createdAt': DateTime.now(),
      };
      
      // Test 3: Create TSPL print command for label with text
      final textCommand = TBPPrintCommand.text(
        protocol: TBPPrinterProtocol.tspl,
        text: labelData['content'] as String,
        paperSettings: printerSettings,
      );
      
      // Test 4: Create TSPL print command for QR code
      final qrCommand = TBPPrintCommand.qrCode(
        protocol: TBPPrinterProtocol.tspl,
        data: labelData['qrData'] as String,
        options: TBPQRCodeOptions(
          size: 120,
          errorCorrection: TBPQRCodeErrorCorrection.m,
          x: 50,
          y: 50,
        ),
        paperSettings: printerSettings,
      );
      
      // Test 5: Verify command structure
      expect(textCommand.protocol, equals(TBPPrinterProtocol.tspl));
      expect(textCommand.contentType, equals(TBPPrintContentType.text));
      expect(textCommand.text, equals(labelData['content']));
      expect(textCommand.paperSettings.width, equals(832));
      expect(textCommand.paperSettings.type, equals(TBPPaperType.label));
      
      expect(qrCommand.protocol, equals(TBPPrinterProtocol.tspl));
      expect(qrCommand.contentType, equals(TBPPrintContentType.qrCode));
      expect(qrCommand.qrCodeData, equals(labelData['qrData']));
      expect(qrCommand.qrCodeOptions?.size, equals(120));
      
      print('✅ TSPL Label Commands Created Successfully');
      print('   - Text Command: ${textCommand.protocol}');
      print('   - QR Command: ${qrCommand.protocol}');
      print('   - Paper: ${textCommand.paperSettings.width}x${textCommand.paperSettings.height} dots');
      print('   - Resolution: ${textCommand.paperSettings.resolution} DPI');
    });
    
    test('Package supports different paper configurations like user project', () {
      // Test different paper sizes from user's PaperConfig
      final paperConfigs = [
        {'name': 'Tiny', 'width': 400, 'height': 500, 'type': TBPPaperType.label},
        {'name': 'Small', 'width': 600, 'height': 400, 'type': TBPPaperType.label},
        {'name': 'Medium', 'width': 832, 'height': 600, 'type': TBPPaperType.label},
        {'name': 'Large', 'width': 1200, 'height': 800, 'type': TBPPaperType.label},
        {'name': 'Continuous', 'width': 832, 'height': 0, 'type': TBPPaperType.continuous},
      ];
      
      for (final config in paperConfigs) {
        final settings = TBPPaperSettings(
          type: config['type'] as TBPPaperType,
          width: config['width'] as int,
          height: config['height'] as int,
          resolution: 200,
        );
        
        final command = TBPPrintCommand.text(
          protocol: TBPPrinterProtocol.tspl,
          text: 'Test ${config['name']} Label',
          paperSettings: settings,
        );
        
        expect(command.paperSettings.width, equals(config['width']));
        expect(command.paperSettings.height, equals(config['height']));
        expect(command.paperSettings.type, equals(config['type']));
        
        print('✅ ${config['name']} Paper Config: ${config['width']}x${config['height']} dots, ${config['type']}');
      }
    });
    
    test('Package handles QR code positioning and sizing like user project', () {
      // Test QR code positioning similar to user's calculateLabelQrSize logic
      final paperWidth = 832;  // 4 inches at 200 DPI
      final paperHeight = 600; // 3 inches at 200 DPI
      
      // Calculate QR size based on paper dimensions (like user's logic)
      final minDimension = paperWidth < paperHeight ? paperWidth : paperHeight;
      final qrUsagePercent = 0.7; // 70% of available space
      final qrSize = (minDimension * qrUsagePercent).round();
      
      final qrOptions = TBPQRCodeOptions(
        size: qrSize,
        errorCorrection: TBPQRCodeErrorCorrection.m,
        x: 50,  // Position from left
        y: 50,  // Position from top
      );
      
      final command = TBPPrintCommand.qrCode(
        protocol: TBPPrinterProtocol.tspl,
        data: 'https://example.com/product/123',
        options: qrOptions,
        paperSettings: TBPPaperSettings(
          type: TBPPaperType.label,
          width: paperWidth,
          height: paperHeight,
          resolution: 200,
        ),
      );
      
      expect(command.qrCodeOptions?.size, equals(qrSize));
      expect(command.qrCodeOptions?.x, equals(50));
      expect(command.qrCodeOptions?.y, equals(50));
      
      print('✅ QR Code Positioning: Size=${qrSize}, Position=(${command.qrCodeOptions?.x}, ${command.qrCodeOptions?.y})');
      print('   - Paper: ${paperWidth}x${paperHeight} dots');
      print('   - QR Size: ${qrSize} dots (${(qrSize / 200 * 25.4).toStringAsFixed(1)}mm)');
    });
    
    test('Package supports different printer protocols like user project', () {
      // Test all protocols user mentioned (MSC/ESC for receipts, TSPL for labels)
      final protocols = [
        TBPPrinterProtocol.esc,   // For receipts (like user's MSC)
        TBPPrinterProtocol.tspl,  // For labels
        TBPPrinterProtocol.cpcl,  // Alternative label protocol
        TBPPrinterProtocol.zpl,   // ZPL support
      ];
      
      for (final protocol in protocols) {
        final command = TBPPrintCommand.text(
          protocol: protocol,
          text: 'Test ${protocol.name} Protocol',
          paperSettings: TBPPaperSettings(
            type: TBPPaperType.continuous, // Continuous paper for receipts
            width: 832,
            height: 0, // Continuous paper
            resolution: 200,
          ),
        );
        
        expect(command.protocol, equals(protocol));
        print('✅ ${protocol.name.toUpperCase()} Protocol Supported');
      }
    });
    
    test('Package handles batch printing like user project', () {
      // Simulate user's buildOptimizedLabelBytes scenario
      final labels = [
        {'id': 'LABEL_001', 'content': 'Product A', 'qrData': 'https://example.com/a'},
        {'id': 'LABEL_002', 'content': 'Product B', 'qrData': 'https://example.com/b'},
        {'id': 'LABEL_003', 'content': 'Product C', 'qrData': 'https://example.com/c'},
      ];
      
      final batchCommands = <TBPPrintCommand>[];
      
      for (final label in labels) {
        // Create text command for label content
        final textCommand = TBPPrintCommand.text(
          protocol: TBPPrinterProtocol.tspl,
          text: label['content'] as String,
          paperSettings: TBPPaperSettings(
            type: TBPPaperType.label,
            width: 832,
            height: 600,
            resolution: 200,
          ),
        );
        
        // Create QR code command for label
        final qrCommand = TBPPrintCommand.qrCode(
          protocol: TBPPrinterProtocol.tspl,
          data: label['qrData'] as String,
          options: TBPQRCodeOptions(
            size: 120,
            errorCorrection: TBPQRCodeErrorCorrection.m,
            x: 50,
            y: 50,
          ),
          paperSettings: TBPPaperSettings(
            type: TBPPaperType.label,
            width: 832,
            height: 600,
            resolution: 200,
          ),
        );
        
        batchCommands.addAll([textCommand, qrCommand]);
      }
      
      expect(batchCommands.length, equals(6)); // 3 labels × 2 commands each
      expect(batchCommands.every((cmd) => cmd.protocol == TBPPrinterProtocol.tspl), isTrue);
      
      print('✅ Batch Printing: ${batchCommands.length} commands prepared');
      print('   - All use TSPL protocol');
      print('   - Consistent paper settings');
      print('   - Text + QR code for each label');
    });
    
    test('Package supports different content types like user project', () {
      // Test all content types user needs
      final contentTypes = [
        TBPPrintContentType.text,      // Regular text
        TBPPrintContentType.barcode,   // Barcodes
        TBPPrintContentType.qrCode,    // QR codes
        TBPPrintContentType.image,     // Images
      ];
      
      for (final contentType in contentTypes) {
        TBPPrintCommand command;
        
        switch (contentType) {
          case TBPPrintContentType.text:
            command = TBPPrintCommand.text(
              protocol: TBPPrinterProtocol.tspl,
              text: 'Test Text',
              paperSettings: TBPPaperSettings(width: 832, resolution: 200),
            );
            break;
          case TBPPrintContentType.barcode:
            command = TBPPrintCommand.barcode(
              protocol: TBPPrinterProtocol.tspl,
              data: '123456789',
              options: TBPBarcodeOptions(type: TBPBarcodeType.code128),
              paperSettings: TBPPaperSettings(width: 832, resolution: 200),
            );
            break;
          case TBPPrintContentType.qrCode:
            command = TBPPrintCommand.qrCode(
              protocol: TBPPrinterProtocol.tspl,
              data: 'https://example.com',
              options: TBPQRCodeOptions(size: 120),
              paperSettings: TBPPaperSettings(width: 832, resolution: 200),
            );
            break;
          case TBPPrintContentType.image:
            command = TBPPrintCommand.image(
              protocol: TBPPrinterProtocol.tspl,
              imageData: [0x89, 0x50, 0x4E, 0x47], // PNG header
              options: TBPImageOptions(x: 0, y: 0),
              paperSettings: TBPPaperSettings(width: 832, resolution: 200),
            );
            break;
        }
        
        expect(command.contentType, equals(contentType));
        print('✅ ${contentType.name} Content Type Supported');
      }
    });
    
    test('Package handles paper type selection like user project', () {
      // Test paper type selection for different use cases
      final useCases = [
        {
          'name': 'Receipt Printing',
          'type': TBPPaperType.continuous,
          'width': 832,
          'height': 0, // Continuous
          'description': 'For receipt printing (like user\'s MSC/ESC)'
        },
        {
          'name': 'Label Printing',
          'type': TBPPaperType.label,
          'width': 832,
          'height': 600,
          'description': 'For label printing (like user\'s TSPL)'
        }
      ];
      
      for (final useCase in useCases) {
        final settings = TBPPaperSettings(
          type: useCase['type'] as TBPPaperType,
          width: useCase['width'] as int,
          height: useCase['height'] as int,
          resolution: 200,
        );
        
        final command = TBPPrintCommand.text(
          protocol: TBPPrinterProtocol.tspl,
          text: 'Test ${useCase['name']}',
          paperSettings: settings,
        );
        
        expect(command.paperSettings.type, equals(useCase['type']));
        print('✅ ${useCase['name']}: ${useCase['type']} paper');
        print('   - ${useCase['description']}');
        print('   - Size: ${useCase['width']}x${useCase['height']} dots');
      }
    });
  });
} 