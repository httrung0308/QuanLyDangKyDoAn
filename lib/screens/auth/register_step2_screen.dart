import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../../models/student_card_data.dart';
import '../../services/student_card_parser.dart';
import '../../utils/app_constants.dart';
import 'student_card_camera_screen.dart';

// RegisterStep2Screen: bước 2 — chụp thẻ SV trong camera (overlay guide) hoặc chọn từ
// thư viện → OCR → tự động chuyển sang bước 3 (không hiện tóm tắt ở bước này)
class RegisterStep2Screen extends StatefulWidget {
  final Map<String, String> registrationData;

  const RegisterStep2Screen({
    super.key,
    this.registrationData = const {},
  });

  @override
  State<RegisterStep2Screen> createState() => _RegisterStep2ScreenState();
}

class _RegisterStep2ScreenState extends State<RegisterStep2Screen> {
  final _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
  bool _isProcessing = false;
  String? _error;

  @override
  void dispose() {
    _textRecognizer.close();
    super.dispose();
  }

  // _openCamera: mở màn hình camera có overlay khung thẻ, nhận đường dẫn ảnh → OCR
  Future<void> _openCamera() async {
    final path = await Navigator.push<String>(
      context,
      MaterialPageRoute(
          builder: (_) => const StudentCardCameraScreen()),
    );
    if (path != null && mounted) await _runOcrAndProceed(path);
  }

  // _pickFromGallery: chọn ảnh từ thư viện → crop về tỉ lệ thẻ → OCR
  Future<void> _pickFromGallery() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
      maxWidth: 1920,
    );
    if (picked == null || !mounted) return;

    final cropped = await ImageCropper().cropImage(
      sourcePath: picked.path,
      aspectRatio: const CropAspectRatio(ratioX: 8, ratioY: 5),
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Cắt ảnh thẻ sinh viên',
          toolbarColor: Colors.blue,
          toolbarWidgetColor: Colors.white,
          lockAspectRatio: true,
        ),
        IOSUiSettings(
          title: 'Cắt ảnh thẻ sinh viên',
          aspectRatioLockEnabled: true,
          resetAspectRatioEnabled: false,
        ),
      ],
    );
    if (cropped == null || !mounted) return;
    await _runOcrAndProceed(cropped.path);
  }

  // _runOcrAndProceed: chạy OCR trên ảnh rồi tự động chuyển sang bước 3
  Future<void> _runOcrAndProceed(String imagePath) async {
    setState(() {
      _isProcessing = true;
      _error = null;
    });
    try {
      final recognized = await _textRecognizer
          .processImage(InputImage.fromFilePath(imagePath));
      if (!mounted) return;
      _navigateToStep3(StudentCardParser.parse(recognized.text), imagePath);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _error = 'Xử lý ảnh thất bại: $e';
      });
    }
  }

  void _navigateToStep3(StudentCardData cardData, String imagePath) {
    final data = cardData.copyWith(
        imagePath: imagePath.isNotEmpty ? imagePath : null);
    Navigator.pushNamed(
      context,
      AppConstants.routeRegisterStep3,
      arguments: {
        ...widget.registrationData,
        ...data.toArgumentMap(),
      },
    );
    if (mounted) setState(() => _isProcessing = false);
  }

  // _proceedManual: bỏ qua quét thẻ, nhập thủ công ở bước 3
  void _proceedManual() =>
      _navigateToStep3(StudentCardData.empty(), '');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quét thẻ sinh viên'),
        actions: [
          Padding(
            padding:
                const EdgeInsets.only(right: AppConstants.paddingStandard),
            child: Center(
              child: Text('Bước 2/3',
                  style: TextStyle(color: Colors.grey[600], fontSize: 14)),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          const LinearProgressIndicator(value: 0.66),
          Expanded(child: _buildContent()),
          _buildBottomActions(),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_isProcessing) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: AppConstants.paddingStandard),
            Text('Đang nhận diện văn bản...'),
          ],
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingStandard),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Minh hoạ khung thẻ (8:5)
            Container(
              width: 300,
              height: 190,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                border: Border.all(color: Colors.grey[400]!, width: 2),
                borderRadius:
                    BorderRadius.circular(AppConstants.borderRadiusSmall),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.credit_card_outlined,
                      color: Colors.grey[500],
                      size: AppConstants.iconSizeXLarge),
                  const SizedBox(height: AppConstants.paddingMedium),
                  Text(
                    'Đưa thẻ sinh viên vào khung camera\nhoặc chọn ảnh từ thư viện',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppConstants.paddingStandard),
              Text(_error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red, fontSize: 13)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.paddingStandard,
        AppConstants.paddingMedium,
        AppConstants.paddingStandard,
        AppConstants.paddingLarge,
      ),
      color: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isProcessing ? null : _openCamera,
                  icon: const Icon(Icons.camera_alt, size: 18),
                  label: const Text('Chụp ảnh'),
                ),
              ),
              const SizedBox(width: AppConstants.paddingMedium),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isProcessing ? null : _pickFromGallery,
                  icon: const Icon(Icons.photo_library, size: 18),
                  label: const Text('Thư viện'),
                ),
              ),
            ],
          ),
          TextButton(
            onPressed: _isProcessing ? null : _proceedManual,
            child: const Text('Nhập thông tin thủ công'),
          ),
        ],
      ),
    );
  }
}

// Extension copyWith imagePath cho StudentCardData
extension _StudentCardDataCopyWith on StudentCardData {
  StudentCardData copyWith({String? imagePath}) => StudentCardData(
        name: name,
        mssv: mssv,
        dateOfBirth: dateOfBirth,
        faculty: faculty,
        academicYear: academicYear,
        imagePath: imagePath ?? this.imagePath,
      );
}
