import 'dart:io';

import 'package:flutter/material.dart';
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

  Future<File?> _pickerImage({required ImageSource source}) async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      return File(pickedFile.path);
    }
    return null;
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
                  onTap: () {},
                ),
                const SizedBox(width: 10.0),
                PickerOptionWidget(
                  color: Colors.orangeAccent,
                  label: "From Camera",
                  icon: Icons.camera_alt_outlined,
                  onTap: () {},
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
