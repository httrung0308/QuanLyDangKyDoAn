import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

// StudentCardCameraScreen: camera preview toàn màn hình với overlay khung thẻ SV (8:5)
// Trả về String? (đường dẫn ảnh đã chụp) khi pop, null nếu hủy
class StudentCardCameraScreen extends StatefulWidget {
  const StudentCardCameraScreen({super.key});

  @override
  State<StudentCardCameraScreen> createState() =>
      _StudentCardCameraScreenState();
}

class _StudentCardCameraScreenState extends State<StudentCardCameraScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  bool _initialized = false;
  bool _capturing = false;
  bool _flashOn = false;
  String? _initError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      c.dispose();
      _controller = null;
      if (mounted) setState(() => _initialized = false);
    } else if (state == AppLifecycleState.resumed) {
      _initCamera();
    }
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() => _initError = 'Không tìm thấy camera');
        return;
      }
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        back,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await controller.initialize();
      if (!mounted) return;
      setState(() {
        _controller = controller;
        _initialized = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _initError = 'Không thể mở camera: $e');
    }
  }

  Future<void> _capture() async {
    final c = _controller;
    if (c == null || !c.value.isInitialized || _capturing) return;
    setState(() => _capturing = true);
    try {
      final file = await c.takePicture();
      if (mounted) Navigator.of(context).pop(file.path);
    } catch (e) {
      if (!mounted) return;
      setState(() => _capturing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Chụp thất bại: $e'),
            backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_initError != null) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          title: const Text('Chụp thẻ sinh viên'),
        ),
        body: Center(
          child: Text(_initError!,
              style: const TextStyle(color: Colors.white),
              textAlign: TextAlign.center),
        ),
      );
    }
    if (!_initialized) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: const Text('Chụp thẻ sinh viên'),
        actions: [
          IconButton(
            icon: Icon(_flashOn ? Icons.flash_on : Icons.flash_off),
            tooltip: _flashOn ? 'Tắt đèn' : 'Bật đèn',
            onPressed: () async {
              await _controller?.setFlashMode(
                  _flashOn ? FlashMode.off : FlashMode.torch);
              setState(() => _flashOn = !_flashOn);
            },
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          CameraPreview(_controller!),
          const _CardFrameOverlay(),
          // Hướng dẫn
          Positioned(
            bottom: 136,
            left: 0,
            right: 0,
            child: const Text(
              'Đặt thẻ sinh viên khớp với khung',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                shadows: [Shadow(color: Colors.black54, blurRadius: 6)],
              ),
            ),
          ),
          // Nút chụp
          Positioned(
            bottom: 44,
            left: 0,
            right: 0,
            child: Center(
              child: _capturing
                  ? const CircularProgressIndicator(color: Colors.white)
                  : GestureDetector(
                      onTap: _capture,
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 4),
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                        child: const Icon(Icons.camera_alt,
                            color: Colors.white, size: 34),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// _CardFrameOverlay: vùng tối với lỗ hình thẻ (8:5) và viền xanh lá + góc L
class _CardFrameOverlay extends StatelessWidget {
  const _CardFrameOverlay();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (_, constraints) {
      final w = constraints.maxWidth;
      final h = constraints.maxHeight;
      final cardW = w * 0.88;
      final cardH = cardW * 5 / 8;
      final rect = Rect.fromLTWH(
          (w - cardW) / 2, (h - cardH) / 2, cardW, cardH);
      return CustomPaint(
        painter: _OverlayPainter(rect),
        child: const SizedBox.expand(),
      );
    });
  }
}

class _OverlayPainter extends CustomPainter {
  final Rect rect;
  const _OverlayPainter(this.rect);

  @override
  void paint(Canvas canvas, Size size) {
    // Vùng tối với lỗ hình thẻ
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height)),
        Path()
          ..addRRect(
              RRect.fromRectAndRadius(rect, const Radius.circular(8))),
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.55),
    );
    // Viền khung thẻ
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(8)),
      Paint()
        ..color = Colors.greenAccent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    // Các góc L trang trí
    _drawCorners(canvas);
  }

  void _drawCorners(Canvas canvas) {
    const len = 22.0;
    final p = Paint()
      ..color = Colors.greenAccent
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    void line(Offset a, Offset b) => canvas.drawLine(a, b, p);
    line(rect.topLeft, rect.topLeft.translate(len, 0));
    line(rect.topLeft, rect.topLeft.translate(0, len));
    line(rect.topRight, rect.topRight.translate(-len, 0));
    line(rect.topRight, rect.topRight.translate(0, len));
    line(rect.bottomLeft, rect.bottomLeft.translate(len, 0));
    line(rect.bottomLeft, rect.bottomLeft.translate(0, -len));
    line(rect.bottomRight, rect.bottomRight.translate(-len, 0));
    line(rect.bottomRight, rect.bottomRight.translate(0, -len));
  }

  @override
  bool shouldRepaint(_OverlayPainter old) => rect != old.rect;
}
