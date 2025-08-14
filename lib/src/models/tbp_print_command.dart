import '../utils/tbp_enums.dart';

/// Represents a print command that can be sent to a printer
class TBPPrintCommand {
  /// The protocol to use for this command
  final TBPPrinterProtocol protocol;
  
  /// The type of content to print
  final TBPPrintContentType contentType;
  
  /// Text content (if printing text)
  final String? text;
  
  /// Text formatting options
  final TBPTextFormatting? textFormatting;
  
  /// Barcode data (if printing barcode)
  final String? barcodeData;
  
  /// Barcode options
  final TBPBarcodeOptions? barcodeOptions;
  
  /// QR code data (if printing QR code)
  final String? qrCodeData;
  
  /// QR code options
  final TBPQRCodeOptions? qrCodeOptions;
  
  /// Image data (if printing image)
  final List<int>? imageData;
  
  /// Image options
  final TBPImageOptions? imageOptions;
  
  /// Paper settings
  final TBPPaperSettings paperSettings;
  
  /// Additional command parameters
  final Map<String, dynamic>? extraParams;

  const TBPPrintCommand({
    required this.protocol,
    required this.contentType,
    this.text,
    this.textFormatting,
    this.barcodeData,
    this.barcodeOptions,
    this.qrCodeData,
    this.qrCodeOptions,
    this.imageData,
    this.imageOptions,
    required this.paperSettings,
    this.extraParams,
  });

  /// Create a text print command
  factory TBPPrintCommand.text({
    required TBPPrinterProtocol protocol,
    required String text,
    TBPTextFormatting? formatting,
    required TBPPaperSettings paperSettings,
  }) {
    return TBPPrintCommand(
      protocol: protocol,
      contentType: TBPPrintContentType.text,
      text: text,
      textFormatting: formatting,
      paperSettings: paperSettings,
    );
  }

  /// Create a barcode print command
  factory TBPPrintCommand.barcode({
    required TBPPrinterProtocol protocol,
    required String data,
    TBPBarcodeOptions? options,
    required TBPPaperSettings paperSettings,
  }) {
    return TBPPrintCommand(
      protocol: protocol,
      contentType: TBPPrintContentType.barcode,
      barcodeData: data,
      barcodeOptions: options,
      paperSettings: paperSettings,
    );
  }

  /// Create a QR code print command
  factory TBPPrintCommand.qrCode({
    required TBPPrinterProtocol protocol,
    required String data,
    TBPQRCodeOptions? options,
    required TBPPaperSettings paperSettings,
  }) {
    return TBPPrintCommand(
      protocol: protocol,
      contentType: TBPPrintContentType.qrCode,
      qrCodeData: data,
      qrCodeOptions: options,
      paperSettings: paperSettings,
    );
  }

  /// Create an image print command
  factory TBPPrintCommand.image({
    required TBPPrinterProtocol protocol,
    required List<int> imageData,
    TBPImageOptions? options,
    required TBPPaperSettings paperSettings,
  }) {
    return TBPPrintCommand(
      protocol: protocol,
      contentType: TBPPrintContentType.image,
      imageData: imageData,
      imageOptions: options,
      paperSettings: paperSettings,
    );
  }

  /// Convert the command to a map for platform channel communication
  Map<String, dynamic> toMap() {
    return {
      'protocol': protocol.index,
      'contentType': contentType.index,
      'text': text,
      'textFormatting': textFormatting?.toMap(),
      'barcodeData': barcodeData,
      'barcodeOptions': barcodeOptions?.toMap(),
      'qrCodeData': qrCodeData,
      'qrCodeOptions': qrCodeOptions?.toMap(),
      'imageData': imageData,
      'imageOptions': imageOptions?.toMap(),
      'paperSettings': paperSettings.toMap(),
      'extraParams': extraParams,
    };
  }

  /// Create a command from a map
  factory TBPPrintCommand.fromMap(Map<String, dynamic> map) {
    return TBPPrintCommand(
      protocol: TBPPrinterProtocol.values[map['protocol'] as int? ?? 0],
      contentType: TBPPrintContentType.values[map['contentType'] as int? ?? 0],
      text: map['text'] as String?,
      textFormatting: map['textFormatting'] != null 
          ? TBPTextFormatting.fromMap(map['textFormatting'] as Map<String, dynamic>)
          : null,
      barcodeData: map['barcodeData'] as String?,
      barcodeOptions: map['barcodeOptions'] != null
          ? TBPBarcodeOptions.fromMap(map['barcodeOptions'] as Map<String, dynamic>)
          : null,
      qrCodeData: map['qrCodeData'] as String?,
      qrCodeOptions: map['qrCodeOptions'] != null
          ? TBPQRCodeOptions.fromMap(map['qrCodeOptions'] as Map<String, dynamic>)
          : null,
      imageData: map['imageData'] as List<int>?,
      imageOptions: map['imageOptions'] != null
          ? TBPImageOptions.fromMap(map['imageOptions'] as Map<String, dynamic>)
          : null,
      paperSettings: TBPPaperSettings.fromMap(map['paperSettings'] as Map<String, dynamic>),
      extraParams: map['extraParams'] as Map<String, dynamic>?,
    );
  }
}

/// Types of content that can be printed
enum TBPPrintContentType {
  text,
  barcode,
  qrCode,
  image,
}

/// Text formatting options
class TBPTextFormatting {
  final TBPFontSize fontSize;
  final TBPTextRotation rotation;
  final bool isBold;
  final bool isItalic;
  final bool isUnderlined;
  final int x;
  final int y;
  final int? maxWidth;
  final int? lineSpacing;

  const TBPTextFormatting({
    this.fontSize = TBPFontSize.size0,
    this.rotation = TBPTextRotation.rotation0,
    this.isBold = false,
    this.isItalic = false,
    this.isUnderlined = false,
    this.x = 0,
    this.y = 0,
    this.maxWidth,
    this.lineSpacing,
  });

  Map<String, dynamic> toMap() {
    return {
      'fontSize': fontSize.index,
      'rotation': rotation.index,
      'isBold': isBold,
      'isItalic': isItalic,
      'isUnderlined': isUnderlined,
      'x': x,
      'y': y,
      'maxWidth': maxWidth,
      'lineSpacing': lineSpacing,
    };
  }

  factory TBPTextFormatting.fromMap(Map<String, dynamic> map) {
    return TBPTextFormatting(
      fontSize: TBPFontSize.values[map['fontSize'] as int? ?? 0],
      rotation: TBPTextRotation.values[map['rotation'] as int? ?? 0],
      isBold: map['isBold'] as bool? ?? false,
      isItalic: map['isItalic'] as bool? ?? false,
      isUnderlined: map['isUnderlined'] as bool? ?? false,
      x: map['x'] as int? ?? 0,
      y: map['y'] as int? ?? 0,
      maxWidth: map['maxWidth'] as int?,
      lineSpacing: map['lineSpacing'] as int?,
    );
  }
}

/// Barcode options
class TBPBarcodeOptions {
  final TBPBarcodeType type;
  final int height;
  final int width;
  final TBPTextRotation rotation;
  final bool showText;
  final int x;
  final int y;

  const TBPBarcodeOptions({
    this.type = TBPBarcodeType.code128,
    this.height = 50,
    this.width = 2,
    this.rotation = TBPTextRotation.rotation0,
    this.showText = true,
    this.x = 0,
    this.y = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'type': type.index,
      'height': height,
      'width': width,
      'rotation': rotation.index,
      'showText': showText,
      'x': x,
      'y': y,
    };
  }

  factory TBPBarcodeOptions.fromMap(Map<String, dynamic> map) {
    return TBPBarcodeOptions(
      type: TBPBarcodeType.values[map['type'] as int? ?? 0],
      height: map['height'] as int? ?? 50,
      width: map['width'] as int? ?? 2,
      rotation: TBPTextRotation.values[map['rotation'] as int? ?? 0],
      showText: map['showText'] as bool? ?? true,
      x: map['x'] as int? ?? 0,
      y: map['y'] as int? ?? 0,
    );
  }
}

/// QR code options
class TBPQRCodeOptions {
  final int size;
  final TBPQRCodeErrorCorrection errorCorrection;
  final TBPTextRotation rotation;
  final int x;
  final int y;

  const TBPQRCodeOptions({
    this.size = 100,
    this.errorCorrection = TBPQRCodeErrorCorrection.m,
    this.rotation = TBPTextRotation.rotation0,
    this.x = 0,
    this.y = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'size': size,
      'errorCorrection': errorCorrection.index,
      'rotation': rotation.index,
      'x': x,
      'y': y,
    };
  }

  factory TBPQRCodeOptions.fromMap(Map<String, dynamic> map) {
    return TBPQRCodeOptions(
      size: map['size'] as int? ?? 100,
      errorCorrection: TBPQRCodeErrorCorrection.values[map['errorCorrection'] as int? ?? 1],
      rotation: TBPTextRotation.values[map['rotation'] as int? ?? 0],
      x: map['x'] as int? ?? 0,
      y: map['y'] as int? ?? 0,
    );
  }
}

/// Image options
class TBPImageOptions {
  final int x;
  final int y;
  final int? width;
  final int? height;
  final TBPTextRotation rotation;

  const TBPImageOptions({
    this.x = 0,
    this.y = 0,
    this.width,
    this.height,
    this.rotation = TBPTextRotation.rotation0,
  });

  Map<String, dynamic> toMap() {
    return {
      'x': x,
      'y': y,
      'width': width,
      'height': height,
      'rotation': rotation.index,
    };
  }

  factory TBPImageOptions.fromMap(Map<String, dynamic> map) {
    return TBPImageOptions(
      x: map['x'] as int? ?? 0,
      y: map['y'] as int? ?? 0,
      width: map['width'] as int?,
      height: map['height'] as int?,
      rotation: TBPTextRotation.values[map['rotation'] as int? ?? 0],
    );
  }
}

/// Paper settings
class TBPPaperSettings {
  final TBPPaperType type;
  final int width;
  final int height;
  final int resolution;
  final int quantity;

  const TBPPaperSettings({
    this.type = TBPPaperType.label,
    this.width = 832,
    this.height = 1000,
    this.resolution = 200,
    this.quantity = 1,
  });

  Map<String, dynamic> toMap() {
    return {
      'type': type.index,
      'width': width,
      'height': height,
      'resolution': resolution,
      'quantity': quantity,
    };
  }

  factory TBPPaperSettings.fromMap(Map<String, dynamic> map) {
    return TBPPaperSettings(
      type: TBPPaperType.values[map['type'] as int? ?? 1],
      width: map['width'] as int? ?? 832,
      height: map['height'] as int? ?? 1000,
      resolution: map['resolution'] as int? ?? 200,
      quantity: map['quantity'] as int? ?? 1,
    );
  }
} 