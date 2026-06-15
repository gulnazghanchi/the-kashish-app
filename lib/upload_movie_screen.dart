import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UploadMovieScreen extends StatefulWidget {
  const UploadMovieScreen({super.key});

  @override
  State<UploadMovieScreen> createState() => _UploadMovieScreenState();
}

class _UploadMovieScreenState extends State<UploadMovieScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _directorController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _languageController = TextEditingController();
  final TextEditingController _synopsisController = TextEditingController();
  final TextEditingController _screeningController = TextEditingController();

  File? _posterImage;
  File? _bannerImage;
  bool _isLoading = false;

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(bool isPoster) async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      setState(() {
        if (isPoster) {
          _posterImage = File(pickedFile.path);
        } else {
          _bannerImage = File(pickedFile.path);
        }
      });
    }
  }

  Future<void> _uploadMovie() async {
    final title = _titleController.text.trim().toLowerCase();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a movie title')),
      );
      return;
    }
    if (_posterImage == null || _bannerImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select both a poster and a banner'),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // 1. Upload Images to Firebase Storage
      final posterRef = FirebaseStorage.instance.ref().child(
        'movies/$title/poster.jpg',
      );
      final bannerRef = FirebaseStorage.instance.ref().child(
        'movies/$title/banner.jpg',
      );

      await posterRef.putFile(_posterImage!);
      await bannerRef.putFile(_bannerImage!);

      final posterUrl = await posterRef.getDownloadURL();
      final bannerUrl = await bannerRef.getDownloadURL();

      // 2. Save Metadata to Firestore
      await FirebaseFirestore.instance.collection('movies').add({
        'title': title,
        'director': _directorController.text.trim(),
        'duration': _durationController.text.trim(),
        'year': _yearController.text.trim(),
        'country': _countryController.text.trim(),
        'language': _languageController.text.trim(),
        'synopsis': _synopsisController.text.trim(),
        'screeningDetails': _screeningController.text.trim(),
        'posterUrl': posterUrl,
        'bannerUrl': bannerUrl,
        'createdAt': FieldValue.serverTimestamp(),
      });

      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Movie uploaded successfully!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to upload: $e')));
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _directorController.dispose();
    _durationController.dispose();
    _yearController.dispose();
    _countryController.dispose();
    _languageController.dispose();
    _synopsisController.dispose();
    _screeningController.dispose();
    super.dispose();
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: TextField(
              controller: controller,
              maxLines: maxLines,
              keyboardType: keyboardType,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              decoration: InputDecoration(
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                hintText: 'Enter $label',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePicker(bool isPoster) {
    final imageFile = isPoster ? _posterImage : _bannerImage;
    final label = isPoster ? 'Movie Poster' : 'Movie Banner';
    final aspectRatio = isPoster ? 2 / 3 : 16 / 9;

    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => _pickImage(isPoster),
            child: AspectRatio(
              aspectRatio: aspectRatio,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.3),
                    width: 1.5,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: imageFile != null
                    ? Image.file(imageFile, fit: BoxFit.cover)
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_photo_alternate_outlined,
                            size: 48,
                            color: Colors.white.withOpacity(0.5),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tap to upload $label',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.5),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Upload Movie',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3B1541), Color(0xFF8A1154), Color(0xFF3B1541)],
            stops: [0.0, 0.4, 1.0],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTextField(_titleController, 'Title (e.g. AMANTES)'),
                _buildTextField(
                  _directorController,
                  'Director (e.g. Dir: Caroline Fournier)',
                ),

                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        _durationController,
                        'Duration (e.g. 106 MIN)',
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildTextField(
                        _yearController,
                        'Year (e.g. 2025)',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),

                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        _countryController,
                        'Country (e.g. France)',
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildTextField(
                        _languageController,
                        'Language (e.g. French)',
                      ),
                    ),
                  ],
                ),

                _buildTextField(_synopsisController, 'Synopsis', maxLines: 5),
                _buildTextField(
                  _screeningController,
                  'Screening Details (e.g. June 6, 11.45 AM | Alliance Francaise)',
                  maxLines: 2,
                ),

                const SizedBox(height: 16),
                _buildImagePicker(true), // Poster
                _buildImagePicker(false), // Banner

                const SizedBox(height: 16),

                // Upload Button
                Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF0419D), Color(0xFF4C75F2)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFF0419D).withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _uploadMovie,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'Upload Movie',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
