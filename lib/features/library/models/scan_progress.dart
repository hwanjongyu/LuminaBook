class ScanProgress {
  final int totalFiles;
  final int processedFiles;
  final String currentFileName;
  final bool isScanning;

  const ScanProgress({
    this.totalFiles = 0,
    this.processedFiles = 0,
    this.currentFileName = '',
    this.isScanning = false,
  });

  ScanProgress copyWith({
    int? totalFiles,
    int? processedFiles,
    String? currentFileName,
    bool? isScanning,
  }) {
    return ScanProgress(
      totalFiles: totalFiles ?? this.totalFiles,
      processedFiles: processedFiles ?? this.processedFiles,
      currentFileName: currentFileName ?? this.currentFileName,
      isScanning: isScanning ?? this.isScanning,
    );
  }
}
