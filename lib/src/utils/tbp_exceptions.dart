/// Exception class for TBP package operations
class TBPException implements Exception {
  final String message;
  
  const TBPException(this.message);
  
  @override
  String toString() => 'TBPException: $message';
} 