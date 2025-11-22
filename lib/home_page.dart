import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:passport_ocr/utils/services/passport_service.dart';
import 'package:passport_ocr/widgets/picker_option_widget.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Store extracted text here
  String _extractedText = "";
  Map<String, String> _passportInfo = <String, String>{};
  String _passportNumber = "";

  Future<File?> _pickerImage({required ImageSource source}) async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      return File(pickedFile.path);
    }
    return null;
  }

  Future<CroppedFile?> _cropImage({required File imageFile}) async {
    CroppedFile? croppedFile = await ImageCropper().cropImage(
      sourcePath: imageFile.path,
      uiSettings: [
        AndroidUiSettings(
          aspectRatioPresets: [
            CropAspectRatioPreset.ratio4x3,
            CropAspectRatioPreset.ratio16x9,
          ],
          toolbarTitle: 'Crop Image',
          toolbarColor: Colors.deepPurple,
          toolbarWidgetColor: Colors.white,
          initAspectRatio: CropAspectRatioPreset.original,
          lockAspectRatio: false,
        ),
        IOSUiSettings(title: 'Crop Image', minimumAspectRatio: 1.0),
      ],
    );
    if (croppedFile != null) {
      return croppedFile;
    }
    return null;
  }

  Future<String> _performTextRecognition({required File imageFile}) async {
    final inputImage = InputImage.fromFile(imageFile);
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    final RecognizedText recognizedText = await textRecognizer.processImage(
      inputImage,
    );
    await textRecognizer.close();

    String extractedText = recognizedText.text;
    return extractedText;
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: _extractedText));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Text copied to clipboard')));
  }

  Future<void> _processImageExtractText({required ImageSource source}) async {
    File? imageFile = await _pickerImage(source: source);

    if (imageFile == null) return;

    final croppedFile = await _cropImage(imageFile: imageFile);

    if (croppedFile == null) return;

    String extractedText = await _performTextRecognition(
      imageFile: File(croppedFile.path),
    );
    String passportNumber = PassportService.extractPassportNumber(
      extractedText,
    );
    Map<String, String> passportInfo = PassportService.extractAllInfo(
      extractedText,
    );

    setState(() {
      _extractedText = extractedText;
      _passportNumber = passportNumber;
      _passportInfo = passportInfo;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Passport OCR Home Page')),
      body: Column(
        children: [
          Text('Select an options', style: TextStyle(fontSize: 24)),
          const SizedBox(height: 20.0),
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 10.0,
              horizontal: 20.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                PickerOptionWidget(
                  color: Colors.blueAccent,
                  label: "From Gallery",
                  icon: Icons.image_outlined,
                  onTap: () {
                    _processImageExtractText(source: ImageSource.gallery);
                  },
                ),
                const SizedBox(width: 10.0),
                PickerOptionWidget(
                  color: Colors.orangeAccent,
                  label: "From Camera",
                  icon: Icons.camera_alt_outlined,
                  onTap: () {
                    _processImageExtractText(source: ImageSource.camera);
                  },
                ),
                // Add your PickerOptionWidget instances here
              ],
            ),
          ),
          if (_extractedText.isNotEmpty) ...[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 15.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Previously Read',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  IconButton(onPressed: () {}, icon: Icon(Icons.copy)),
                ],
              ),
            ),
            const SizedBox(height: 10.0),
            const SizedBox(height: 10.0),
            for (var entry in _passportInfo.entries) ...[
              Text(
                '${entry.key.replaceAll(RegExp(r'_'), ' ').toUpperCase()}: ${entry.value}',
                style: TextStyle(fontSize: 16),
              ),
            ],
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 15.0),
                width: double.infinity,
                decoration: BoxDecoration(color: Colors.grey.shade100),
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10.0, bottom: 20.0),
                    child: Text(_extractedText),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
