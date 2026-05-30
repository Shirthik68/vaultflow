import 'package:flutter/material.dart';
import 'package:vaultflow/core/theme/app_theme.dart';
import 'package:vaultflow/core/services/ocr_service.dart';

class OCRScannerOverlay extends StatefulWidget {
  final bool isScanning;
  final List<OCRTextBox> detectedBoxes;

  const OCRScannerOverlay({
    super.key,
    required this.isScanning,
    required this.detectedBoxes,
  });

  @override
  State<OCRScannerOverlay> createState() => _OCRScannerOverlayState();
}

class _OCRScannerOverlayState extends State<OCRScannerOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _laserController;

  @override
  void initState() {
    super.initState();
    _laserController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    if (widget.isScanning) {
      _laserController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant OCRScannerOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isScanning && !_laserController.isAnimating) {
      _laserController.repeat(reverse: true);
    } else if (!widget.isScanning) {
      _laserController.stop();
    }
  }

  @override
  void dispose() {
    _laserController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        return Stack(
          children: [
            // Dark vignette mask surrounding scanning box
            ColorFiltered(
              colorFilter: ColorFilter.mode(
                Colors.black.withOpacity(0.4),
                BlendMode.srcOut,
              ),
              child: Stack(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.transparent,
                    ),
                  ),
                  Align(
                    alignment: Alignment.center,
                    child: Container(
                      width: width * 0.8,
                      height: height * 0.7,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Holographic border targets
            Center(
              child: Container(
                width: width * 0.8,
                height: height * 0.7,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white10, width: 1),
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),

            // Glowing corner brackets
            Center(
              child: SizedBox(
                width: width * 0.8,
                height: height * 0.7,
                child: CustomPaint(
                  painter: _CornerBracketPainter(AppTheme.accentCyan),
                ),
              ),
            ),

            // Sweeping laser beam
            if (widget.isScanning)
              AnimatedBuilder(
                animation: _laserController,
                builder: (context, child) {
                  final laserY = height * 0.15 + (height * 0.7 * _laserController.value);
                  return Positioned(
                    top: laserY,
                    left: width * 0.1,
                    right: width * 0.1,
                    child: Container(
                      height: 3,
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.accentCyan.withOpacity(0.8),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            AppTheme.accentCyan,
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),

            // Render floating OCR detected bounding boxes
            if (widget.detectedBoxes.isNotEmpty)
              ...widget.detectedBoxes.map((box) {
                final left = width * 0.1 + (width * 0.8 * box.x);
                final top = height * 0.15 + (height * 0.7 * box.y);

                return Positioned(
                  left: left,
                  top: top,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.accentCyan.withOpacity(0.12),
                      border: Border.all(color: AppTheme.accentCyan.withOpacity(0.5), width: 0.8),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      box.text,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                );
              }),
          ],
        );
      },
    );
  }
}

class _CornerBracketPainter extends CustomPainter {
  final Color color;

  _CornerBracketPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    const length = 24.0;
    final path = Path();

    // Top-Left corner
    path.moveTo(0, length);
    path.lineTo(0, 0);
    path.lineTo(length, 0);

    // Top-Right corner
    path.moveTo(size.width - length, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, length);

    // Bottom-Left corner
    path.moveTo(0, size.height - length);
    path.lineTo(0, size.height);
    path.lineTo(length, size.height);

    // Bottom-Right corner
    path.moveTo(size.width - length, size.height);
    path.lineTo(size.width, size.height);
    path.lineTo(size.width, size.height - length);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
