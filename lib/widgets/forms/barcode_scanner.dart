// lib/widgets/forms/barcode_scanner.dart
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class BarcodeScanner extends StatefulWidget {
  final Function(String) onScan;
  final VoidCallback onClose;

  const BarcodeScanner({
    super.key,
    required this.onScan,
    required this.onClose,
  });

  @override
  State<BarcodeScanner> createState() => _BarcodeScannerState();
}

class _BarcodeScannerState extends State<BarcodeScanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  // MobileScannerController? _scannerController;
  late final MobileScannerController _scannerController;
  bool _isScanning = true;
  String? _lastScanned;

  // @override
  // void initState() {
  //   super.initState();
  //   _animationController = AnimationController(
  //     vsync: this,
  //     duration: const Duration(milliseconds: 1500),
  //   )..repeat(reverse: true);
  //   _initializeScanner();
  // }
  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
      torchEnabled: false,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    // _scannerController?.dispose();
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _initializeScanner() async {
    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
      torchEnabled: false,
    );
  }

  void _onDetect(BarcodeCapture capture) {
    if (!_isScanning) return;

    final barcodes = capture.barcodes;

    for (final barcode in barcodes) {
      if (barcode.rawValue != null && barcode.rawValue != _lastScanned) {
        setState(() {
          _lastScanned = barcode.rawValue;
          _isScanning = false;
        });

        widget.onScan(barcode.rawValue!);

        // Reset after delay
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            setState(() {
              _isScanning = true;
              _lastScanned = null;
            });
          }
        });

        break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Scan Barcode'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: widget.onClose,
        ),
        // actions: [
        //   if (_scannerController != null)
        //     // ValueListenableBuilder(
        //     //   valueListenable: _scannerController!.torchState,
        //     //   builder: (context, state, _) {
        //     //     return IconButton(
        //     //       icon: Icon(
        //     //         state == TorchState.on
        //     //             ? Icons.flash_on
        //     //             : Icons.flash_off,
        //     //         color: Colors.white,
        //     //       ),
        //     //       onPressed: () => _scannerController!.toggleTorch(),
        //     //     );
        //     //   },
        //     // ),
        //     // StreamBuilder<TorchState>(
        //     //   stream: _scannerController!.torchStateStream,
        //     //   initialData: TorchState.off,
        //     //   builder: (context, snapshot) {
        //     //     final isTorchOn = snapshot.data == TorchState.on;
        //     //     return IconButton(
        //     //       icon: Icon(
        //     //         isTorchOn ? Icons.flash_on : Icons.flash_off,
        //     //         color: Colors.white,
        //     //       ),
        //     //       onPressed: () => _scannerController!.toggleTorch(),
        //     //     );
        //     //   },
        //     // ),
        //     ValueListenableBuilder<MobileScannerController>(
        //       valueListenable: _scannerController,
        //       builder: (context, controller, child) {
        //         final isTorchOn = controller.torchEnabled;
        //
        //         return IconButton(
        //           icon: Icon(
        //             _scannerController.torchEnabled
        //                 ? Icons.flash_on
        //                 : Icons.flash_off,
        //             color: Colors.white,
        //           ),
        //           onPressed: () async {
        //             await _scannerController.toggleTorch();
        //             setState(() {}); // refresh UI
        //           },
        //         );
        //       },
        //     ),
        //
        //
        //   IconButton(
        //     icon: const Icon(Icons.cameraswitch, color: Colors.white),
        //     onPressed: () => _scannerController.switchCamera,
        //   ),
        // ],
        actions: [
          IconButton(
            icon: Icon(
              _scannerController.torchEnabled
                  ? Icons.flash_on
                  : Icons.flash_off,
              color: Colors.white,
            ),
            onPressed: () async {
              await _scannerController.toggleTorch();
              setState(() {});
            },
          ),

          IconButton(
            icon: const Icon(Icons.cameraswitch, color: Colors.white),
            onPressed: _scannerController.switchCamera,
          ),
        ],
      ),
      body: _scannerController == null
          ? const Center(
        child: CircularProgressIndicator(color: Colors.white),
      )
          : Stack(
        children: [
          MobileScanner(
            controller: _scannerController,
            onDetect: _onDetect,
            errorBuilder: (context, error, child) {
              return ScannerErrorWidget(error: error);
            },
          ),
          _buildScannerOverlay(),
          if (_lastScanned != null)
            Positioned(
              bottom: 100,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.white),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Scanned: $_lastScanned',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildScannerOverlay() {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return CustomPaint(
          painter: ScannerOverlayPainter(
            animationValue: _animationController.value,
          ),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

class ScannerOverlayPainter extends CustomPainter {
  final double animationValue;

  ScannerOverlayPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.5)
      ..style = PaintingStyle.fill;

    final scanAreaSize = size.width * 0.7;
    final scanAreaLeft = (size.width - scanAreaSize) / 2;
    final scanAreaTop = (size.height - scanAreaSize) / 2;

    // Draw dark overlay with cutout
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height)),
        Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(scanAreaLeft, scanAreaTop, scanAreaSize, scanAreaSize),
              const Radius.circular(16),
            ),
          ),
      ),
      paint,
    );

    // Draw corners
    final cornerPaint = Paint()
      ..color = Colors.green
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    const cornerLength = 30.0;

    // Top-left corner
    canvas.drawLine(
      Offset(scanAreaLeft, scanAreaTop + cornerLength),
      Offset(scanAreaLeft, scanAreaTop),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(scanAreaLeft, scanAreaTop),
      Offset(scanAreaLeft + cornerLength, scanAreaTop),
      cornerPaint,
    );

    // Top-right corner
    canvas.drawLine(
      Offset(scanAreaLeft + scanAreaSize - cornerLength, scanAreaTop),
      Offset(scanAreaLeft + scanAreaSize, scanAreaTop),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(scanAreaLeft + scanAreaSize, scanAreaTop),
      Offset(scanAreaLeft + scanAreaSize, scanAreaTop + cornerLength),
      cornerPaint,
    );

    // Bottom-left corner
    canvas.drawLine(
      Offset(scanAreaLeft, scanAreaTop + scanAreaSize - cornerLength),
      Offset(scanAreaLeft, scanAreaTop + scanAreaSize),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(scanAreaLeft, scanAreaTop + scanAreaSize),
      Offset(scanAreaLeft + cornerLength, scanAreaTop + scanAreaSize),
      cornerPaint,
    );

    // Bottom-right corner
    canvas.drawLine(
      Offset(scanAreaLeft + scanAreaSize - cornerLength, scanAreaTop + scanAreaSize),
      Offset(scanAreaLeft + scanAreaSize, scanAreaTop + scanAreaSize),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(scanAreaLeft + scanAreaSize, scanAreaTop + scanAreaSize - cornerLength),
      Offset(scanAreaLeft + scanAreaSize, scanAreaTop + scanAreaSize),
      cornerPaint,
    );

    // Draw scanning line
    final linePaint = Paint()
      ..color = Colors.green
      ..style = PaintingStyle.fill;

    final lineY = scanAreaTop + (scanAreaSize * animationValue);
    canvas.drawRect(
      Rect.fromLTWH(scanAreaLeft, lineY, scanAreaSize, 2),
      linePaint,
    );

    // Draw text
    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'Align QR code within the frame',
        style: TextStyle(color: Colors.white, fontSize: 14),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset((size.width - textPainter.width) / 2, scanAreaTop + scanAreaSize + 20),
    );
  }

  @override
  bool shouldRepaint(covariant ScannerOverlayPainter oldDelegate) {
    return animationValue != oldDelegate.animationValue;
  }
}

class ScannerErrorWidget extends StatelessWidget {
  final MobileScannerException error;

  const ScannerErrorWidget({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    String errorMessage;

    switch (error.errorCode) {
      case MobileScannerErrorCode.permissionDenied:
        errorMessage = 'Camera permission denied';
        break;
      case MobileScannerErrorCode.unsupported:
        errorMessage = 'Scanning is not supported on this device';
        break;
      default:
        errorMessage = 'Unable to start camera: ${error.errorDetails?.message}';
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error, color: Colors.white, size: 48),
          const SizedBox(height: 16),
          Text(
            errorMessage,
            style: const TextStyle(color: Colors.white),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Go Back'),
          ),
        ],
      ),
    );
  }
}