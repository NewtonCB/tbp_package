import '../models/tbp_print_command.dart';
import '../models/tbp_printer_status.dart';
import '../utils/tbp_constants.dart';
import '../utils/tbp_enums.dart';
import '../utils/tbp_exceptions.dart';

/// Service for sending print commands to thermal printers
class TBPPrinterService {
  static const String _methodChannel = TBPConstants.methodChannel;
  
  static final TBPPrinterService _instance = TBPPrinterService._internal();
  factory TBPPrinterService() => _instance;
  TBPPrinterService._internal();

  /// Send a print command to the connected printer
  Future<bool> sendPrintCommand(TBPPrintCommand command) async {
    try {
      // Validate command
      if (!_validateCommand(command)) {
        throw TBPException('Invalid print command');
      }

      // Convert command to platform format
      final commandData = _buildCommandData(command);
      
      // Send to platform
      final result = await _sendToPlatform(commandData);
      
      return result;
    } catch (e) {
      throw TBPException('Failed to send print command: $e');
    }
  }

  /// Print text
  Future<bool> printText({
    required String text,
    required TBPPrinterProtocol protocol,
    TBPTextFormatting? formatting,
    TBPPaperSettings? paperSettings,
  }) async {
    final command = TBPPrintCommand.text(
      protocol: protocol,
      text: text,
      formatting: formatting,
      paperSettings: paperSettings ?? const TBPPaperSettings(),
    );
    
    return sendPrintCommand(command);
  }

  /// Print barcode
  Future<bool> printBarcode({
    required String data,
    required TBPPrinterProtocol protocol,
    TBPBarcodeOptions? options,
    TBPPaperSettings? paperSettings,
  }) async {
    final command = TBPPrintCommand.barcode(
      protocol: protocol,
      data: data,
      options: options,
      paperSettings: paperSettings ?? const TBPPaperSettings(),
    );
    
    return sendPrintCommand(command);
  }

  /// Print QR code
  Future<bool> printQRCode({
    required String data,
    required TBPPrinterProtocol protocol,
    TBPQRCodeOptions? options,
    TBPPaperSettings? paperSettings,
  }) async {
    final command = TBPPrintCommand.qrCode(
      protocol: protocol,
      data: data,
      options: options,
      paperSettings: paperSettings ?? const TBPPaperSettings(),
    );
    
    return sendPrintCommand(command);
  }

  /// Print image
  Future<bool> printImage({
    required List<int> imageData,
    required TBPPrinterProtocol protocol,
    TBPImageOptions? options,
    TBPPaperSettings? paperSettings,
  }) async {
    final command = TBPPrintCommand.image(
      protocol: protocol,
      imageData: imageData,
      options: options,
      paperSettings: paperSettings ?? const TBPPaperSettings(),
    );
    
    return sendPrintCommand(command);
  }

  /// Get printer status
  Future<TBPPrinterStatusInfo> getPrinterStatus() async {
    try {
      final statusData = await _getStatusFromPlatform();
      return TBPPrinterStatusInfo.fromMap(statusData);
    } catch (e) {
      throw TBPException('Failed to get printer status: $e');
    }
  }

  /// Validate a print command
  bool _validateCommand(TBPPrintCommand command) {
    switch (command.contentType) {
      case TBPPrintContentType.text:
        return command.text != null && command.text!.isNotEmpty;
      case TBPPrintContentType.barcode:
        return command.barcodeData != null && command.barcodeData!.isNotEmpty;
      case TBPPrintContentType.qrCode:
        return command.qrCodeData != null && command.qrCodeData!.isNotEmpty;
      case TBPPrintContentType.image:
        return command.imageData != null && command.imageData!.isNotEmpty;
    }
  }

  /// Build command data for the specific protocol
  Map<String, dynamic> _buildCommandData(TBPPrintCommand command) {
    final baseData = command.toMap();
    
    // Add protocol-specific formatting
    switch (command.protocol) {
      case TBPPrinterProtocol.cpcl:
        return _buildCPCLCommand(baseData);
      case TBPPrinterProtocol.esc:
        return _buildESCCommand(baseData);
      case TBPPrinterProtocol.tspl:
        return _buildTSPLCommand(baseData);
      case TBPPrinterProtocol.zpl:
        return _buildZPLCommand(baseData);
    }
  }

  /// Build CPCL command data
  Map<String, dynamic> _buildCPCLCommand(Map<String, dynamic> baseData) {
    final cpclData = Map<String, dynamic>.from(baseData);
    
    // Add CPCL-specific formatting
    cpclData['commandType'] = 'cpcl';
    cpclData['pageWidth'] = baseData['paperSettings']['width'];
    cpclData['pageHeight'] = baseData['paperSettings']['height'];
    
    return cpclData;
  }

  /// Build ESC command data
  Map<String, dynamic> _buildESCCommand(Map<String, dynamic> baseData) {
    final escData = Map<String, dynamic>.from(baseData);
    
    // Add ESC-specific formatting
    escData['commandType'] = 'esc';
    
    return escData;
  }

  /// Build TSPL command data
  Map<String, dynamic> _buildTSPLCommand(Map<String, dynamic> baseData) {
    final tsplData = Map<String, dynamic>.from(baseData);
    
    // Add TSPL-specific formatting
    tsplData['commandType'] = 'tspl';
    
    return tsplData;
  }

  /// Build ZPL command data
  Map<String, dynamic> _buildZPLCommand(Map<String, dynamic> baseData) {
    final zplData = Map<String, dynamic>.from(baseData);
    
    // Add ZPL-specific formatting
    zplData['commandType'] = 'zpl';
    
    return zplData;
  }

  /// Send command data to platform
  Future<bool> _sendToPlatform(Map<String, dynamic> commandData) async {
    // This would use the method channel to send data to the platform
    // For now, we'll simulate success
    await Future.delayed(const Duration(milliseconds: 100));
    return true;
  }

  /// Get status from platform
  Future<Map<String, dynamic>> _getStatusFromPlatform() async {
    // This would use the method channel to get status from the platform
    // For now, we'll return a default status
    await Future.delayed(const Duration(milliseconds: 50));
    return {
      'status': TBPPrinterStatus.idle.index,
      'isPaperOut': false,
      'isHeadUp': false,
      'isRibbonOut': false,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
  }

  /// Print a sample label (for testing)
  Future<bool> printSampleLabel({
    required TBPPrinterProtocol protocol,
    TBPPaperSettings? paperSettings,
  }) async {
    final command = TBPPrintCommand(
      protocol: protocol,
      contentType: TBPPrintContentType.text,
      text: 'Sample Label\nThermal Bluetooth Printer\nTest Print',
      textFormatting: const TBPTextFormatting(
        fontSize: TBPFontSize.size2,
        x: 10,
        y: 10,
      ),
      paperSettings: paperSettings ?? const TBPPaperSettings(),
    );
    
    return sendPrintCommand(command);
  }

  /// Print a receipt (for testing)
  Future<bool> printReceipt({
    required TBPPrinterProtocol protocol,
    required String businessName,
    required List<Map<String, dynamic>> items,
    required double total,
    TBPPaperSettings? paperSettings,
  }) async {
    // Build receipt content
    final receiptText = _buildReceiptText(businessName, items, total);
    
    final command = TBPPrintCommand(
      protocol: protocol,
      contentType: TBPPrintContentType.text,
      text: receiptText,
      textFormatting: const TBPTextFormatting(
        fontSize: TBPFontSize.size1,
        x: 10,
        y: 10,
      ),
      paperSettings: paperSettings ?? const TBPPaperSettings(),
    );
    
    return sendPrintCommand(command);
  }

  /// Build receipt text
  String _buildReceiptText(String businessName, List<Map<String, dynamic>> items, double total) {
    final buffer = StringBuffer();
    
    buffer.writeln('=' * 32);
    buffer.writeln(businessName);
    buffer.writeln('=' * 32);
    buffer.writeln('Date: ${DateTime.now().toString().substring(0, 19)}');
    buffer.writeln('-' * 32);
    
    for (final item in items) {
      final name = item['name'] as String;
      final quantity = item['quantity'] as int;
      final price = item['price'] as double;
      final itemTotal = quantity * price;
      
      buffer.writeln('${name.padRight(20)} ${quantity.toString().padLeft(3)} ${itemTotal.toStringAsFixed(2).padLeft(7)}');
    }
    
    buffer.writeln('-' * 32);
    buffer.writeln('TOTAL: ${total.toStringAsFixed(2).padLeft(25)}');
    buffer.writeln('=' * 32);
    buffer.writeln('Thank you for your purchase!');
    buffer.writeln('=' * 32);
    
    return buffer.toString();
  }
}

 