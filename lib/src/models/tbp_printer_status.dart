import '../utils/tbp_enums.dart';

/// Represents the current status of a connected printer
class TBPPrinterStatusInfo {
  /// Current printer status
  final TBPPrinterStatus status;
  
  /// Paper status (true if paper is out)
  final bool isPaperOut;
  
  /// Head status (true if head is up)
  final bool isHeadUp;
  
  /// Ribbon status (true if ribbon is out)
  final bool isRibbonOut;
  
  /// Error code if any
  final int? errorCode;
  
  /// Error message if any
  final String? errorMessage;
  
  /// Additional status information
  final Map<String, dynamic>? extraData;
  
  /// Timestamp when status was last updated
  final DateTime timestamp;

  TBPPrinterStatusInfo({
    required this.status,
    this.isPaperOut = false,
    this.isHeadUp = false,
    this.isRibbonOut = false,
    this.errorCode,
    this.errorMessage,
    this.extraData,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  /// Create TBPPrinterStatusInfo from a map
  factory TBPPrinterStatusInfo.fromMap(Map<String, dynamic> map) {
    return TBPPrinterStatusInfo(
      status: TBPPrinterStatus.values[map['status'] as int? ?? 0],
      isPaperOut: map['isPaperOut'] as bool? ?? false,
      isHeadUp: map['isHeadUp'] as bool? ?? false,
      isRibbonOut: map['isRibbonOut'] as bool? ?? false,
      errorCode: map['errorCode'] as int?,
      errorMessage: map['errorMessage'] as String?,
      extraData: map['extraData'] as Map<String, dynamic>?,
      timestamp: map['timestamp'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int)
          : null,
    );
  }

  /// Convert TBPPrinterStatus to a map
  Map<String, dynamic> toMap() {
    return {
      'status': status.index,
      'isPaperOut': isPaperOut,
      'isHeadUp': isHeadUp,
      'isRibbonOut': isRibbonOut,
      'errorCode': errorCode,
      'errorMessage': errorMessage,
      'extraData': extraData,
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }

  /// Check if printer is ready to print
  bool get isReady => status == TBPPrinterStatus.idle && 
                      !isPaperOut && 
                      !isHeadUp && 
                      !isRibbonOut;

  /// Check if there are any errors
  bool get hasError => status == TBPPrinterStatus.error || 
                       isPaperOut || 
                       isHeadUp || 
                       isRibbonOut;

  /// Get a human-readable status description
  String get statusDescription {
    if (hasError) {
      if (isPaperOut) return 'Paper out';
      if (isHeadUp) return 'Head up';
      if (isRibbonOut) return 'Ribbon out';
      if (errorMessage != null) return errorMessage!;
      return 'Error occurred';
    }
    
    switch (status) {
      case TBPPrinterStatus.idle:
        return 'Ready to print';
      case TBPPrinterStatus.printing:
        return 'Printing...';
      case TBPPrinterStatus.disconnected:
        return 'Disconnected';
      default:
        return 'Unknown status';
    }
  }

  @override
  String toString() {
    return 'TBPPrinterStatus(status: $status, isPaperOut: $isPaperOut, isHeadUp: $isHeadUp, isRibbonOut: $isRibbonOut, errorCode: $errorCode, errorMessage: $errorMessage)';
  }
} 