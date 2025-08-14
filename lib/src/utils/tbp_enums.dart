/// Enum for different printer protocols
enum TBPPrinterProtocol {
  cpcl,
  esc,
  tspl,
  zpl,
}

/// Enum for connection types
enum TBPConnectionType {
  bluetooth,
  wifi,
  usb,
}

/// Enum for paper types
enum TBPPaperType {
  continuous,
  label,
}

/// Enum for text rotation
enum TBPTextRotation {
  rotation0,
  rotation90,
  rotation180,
  rotation270,
}

/// Enum for font sizes
enum TBPFontSize {
  size0,
  size1,
  size2,
  size3,
  size4,
  size5,
  size6,
  size7,
  size8,
  size9,
}

/// Enum for barcode types
enum TBPBarcodeType {
  code128,
  code39,
  ean13,
  ean8,
  upca,
  upce,
  itf14,
  codabar,
}

/// Enum for QR code error correction levels
enum TBPQRCodeErrorCorrection {
  l, // Low - 7%
  m, // Medium - 15%
  q, // Quartile - 25%
  h, // High - 30%
}

/// Enum for printer status
enum TBPPrinterStatus {
  idle,
  printing,
  error,
  paperOut,
  headUp,
  ribbonOut,
  disconnected,
}

/// Enum for connection status
enum TBPConnectionStatus {
  disconnected,
  connecting,
  connected,
  failed,
} 