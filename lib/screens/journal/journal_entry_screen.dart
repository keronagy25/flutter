import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:intl/intl.dart';
import '../../providers/trip_provider.dart';
import '../../widgets/custom/gradient_button.dart';

class JournalEntryScreen extends StatefulWidget {
  final String? tripId;

  const JournalEntryScreen({super.key, this.tripId});

  @override
  State<JournalEntryScreen> createState() => _JournalEntryScreenState();
}

class _JournalEntryScreenState extends State<JournalEntryScreen> {
  // Controllers
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _locationController = TextEditingController();

  // State
  final List<File> _selectedImages = [];
  double _moodRating = 3.0;
  DateTime _entryDate = DateTime.now();
  bool _isSaving = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────
  // PICK IMAGE FROM CAMERA
  // ─────────────────────────────────────────
  Future<void> _pickFromCamera() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1080,
      );
      if (photo != null) {
        setState(() {
          _selectedImages.add(File(photo.path));
        });
      }
    } catch (e) {
      _showError('Camera access denied. Please enable in settings.');
    }
  }

  // ─────────────────────────────────────────
  // PICK IMAGE FROM GALLERY
  // ─────────────────────────────────────────
  Future<void> _pickFromGallery() async {
    try {
      final List<XFile> photos = await _picker.pickMultiImage(
        imageQuality: 85,
        maxWidth: 1080,
      );
      if (photos.isNotEmpty) {
        setState(() {
          _selectedImages.addAll(
            photos.map((p) => File(p.path)).toList(),
          );
        });
      }
    } catch (e) {
      _showError('Gallery access denied. Please enable in settings.');
    }
  }

  void _removeImage(int index) {
    setState(() => _selectedImages.removeAt(index));
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Add Photo',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),

            // Camera Option
            ListTile(
              leading: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFF2196F3).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  color: Color(0xFF2196F3),
                ),
              ),
              title: const Text('Take a Photo'),
              subtitle: const Text('Open camera'),
              onTap: () {
                Navigator.pop(ctx);
                _pickFromCamera();
              },
            ),

            // Gallery Option
            ListTile(
              leading: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFF9C27B0).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.photo_library_rounded,
                  color: Color(0xFF9C27B0),
                ),
              ),
              title: const Text('Choose from Gallery'),
              subtitle: const Text('Select multiple photos'),
              onTap: () {
                Navigator.pop(ctx);
                _pickFromGallery();
              },
            ),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _saveEntry() async {
    if (_titleController.text.trim().isEmpty) {
      _showError('Please add a title for your journal entry');
      return;
    }

    if (_contentController.text.trim().isEmpty) {
      _showError('Please write something about your experience');
      return;
    }

    setState(() => _isSaving = true);

    // Simulate saving
    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white),
            SizedBox(width: 8),
            Text('Journal entry saved! 📖'),
          ],
        ),
        backgroundColor: Color(0xFF4CAF50),
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.pop(context);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red[700],
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _entryDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _entryDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('New Journal Entry'),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _saveEntry,
            child: const Text(
              'Save',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date Selector
            _buildDateSelector(),

            const SizedBox(height: 20),

            // Title Field
            _buildTitleField(),

            const SizedBox(height: 16),

            // Location Field
            _buildLocationField(),

            const SizedBox(height: 16),

            // Mood Rating
            _buildMoodSection(),

            const SizedBox(height: 20),

            // Content Field
            _buildContentField(),

            const SizedBox(height: 20),

            // Photos Section
            _buildPhotosSection(),

            const SizedBox(height: 30),

            // Save Button
            GradientButton(
              text: 'Save Journal Entry',
              icon: Icons.save_rounded,
              onPressed: _isSaving ? null : _saveEntry,
              isLoading: _isSaving,
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────
  // DATE SELECTOR WIDGET
  // ─────────────────────────────────────────
  Widget _buildDateSelector() {
    return GestureDetector(
      onTap: _pickDate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF2196F3).withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFF2196F3).withOpacity(0.3),
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_today_rounded,
              color: Color(0xFF2196F3),
              size: 20,
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Entry Date',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF2196F3),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  DateFormat('EEEE, MMMM dd, yyyy').format(_entryDate),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3142),
                  ),
                ),
              ],
            ),
            const Spacer(),
            const Icon(
              Icons.edit_calendar_rounded,
              color: Color(0xFF2196F3),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────
  // TITLE FIELD
  // ─────────────────────────────────────────
  Widget _buildTitleField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
          ),
        ],
      ),
      child: TextField(
        controller: _titleController,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Color(0xFF2D3142),
        ),
        decoration: const InputDecoration(
          hintText: 'Entry Title...',
          hintStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFFCCCCCC),
          ),
          prefixIcon: Icon(
            Icons.title_rounded,
            color: Color(0xFF2196F3),
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(16),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────
  // LOCATION FIELD
  // ─────────────────────────────────────────
  Widget _buildLocationField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
          ),
        ],
      ),
      child: TextField(
        controller: _locationController,
        decoration: const InputDecoration(
          hintText: 'Where were you?',
          hintStyle: TextStyle(color: Color(0xFFCCCCCC)),
          prefixIcon: Icon(
            Icons.location_on_rounded,
            color: Color(0xFFFF6B35),
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(16),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────
  // MOOD RATING SECTION
  // ─────────────────────────────────────────
  Widget _buildMoodSection() {
    final moodEmojis = ['😞', '😕', '😐', '😊', '🤩'];
    final moodLabels = ['Terrible', 'Bad', 'Okay', 'Good', 'Amazing'];
    final moodIndex = (_moodRating - 1).round().clamp(0, 4);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'How was your mood? 😊',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2D3142),
            ),
          ),

          const SizedBox(height: 12),

          // Mood Display
          Center(
            child: Column(
              children: [
                Text(
                  moodEmojis[moodIndex],
                  style: const TextStyle(fontSize: 40),
                ),
                const SizedBox(height: 4),
                Text(
                  moodLabels[moodIndex],
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF2196F3),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Rating Bar - FROM INTERNET (flutter_rating_bar package)
          Center(
            child: RatingBar.builder(
              initialRating: _moodRating,
              minRating: 1,
              maxRating: 5,
              direction: Axis.horizontal,
              allowHalfRating: false,
              itemCount: 5,
              itemSize: 36,
              itemPadding: const EdgeInsets.symmetric(horizontal: 4),
              itemBuilder: (context, index) {
                return const Icon(
                  Icons.star_rounded,
                  color: Color(0xFFFFD700),
                );
              },
              onRatingUpdate: (rating) {
                setState(() => _moodRating = rating);
              },
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────
  // CONTENT FIELD
  // ─────────────────────────────────────────
  Widget _buildContentField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
          ),
        ],
      ),
      child: TextField(
        controller: _contentController,
        maxLines: 10,
        style: const TextStyle(
          fontSize: 15,
          color: Color(0xFF2D3142),
          height: 1.6,
        ),
        decoration: const InputDecoration(
          hintText: 'Write about your experience today...\n\n'
              'What did you see? How did you feel?\n'
              'What was the highlight of the day?',
          hintStyle: TextStyle(
            color: Color(0xFFCCCCCC),
            fontSize: 14,
            height: 1.6,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(16),
          alignLabelWithHint: true,
        ),
      ),
    );
  }

  // ─────────────────────────────────────────
  // PHOTOS SECTION
  // ─────────────────────────────────────────
  Widget _buildPhotosSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Photos 📸',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3142),
              ),
            ),
            TextButton.icon(
              onPressed: _showImageSourceDialog,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Photos'),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Photos Grid
        _selectedImages.isEmpty
            ? GestureDetector(
                onTap: _showImageSourceDialog,
                child: Container(
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.grey[300]!,
                      style: BorderStyle.solid,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_rounded,
                        size: 36,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tap to add photos',
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        'Camera or Gallery',
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: _selectedImages.length + 1,
                itemBuilder: (context, index) {
                  // Last item = Add button
                  if (index == _selectedImages.length) {
                    return GestureDetector(
                      onTap: _showImageSourceDialog,
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF2196F3).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF2196F3).withOpacity(0.3),
                          ),
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_rounded,
                              color: Color(0xFF2196F3),
                              size: 28,
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Add',
                              style: TextStyle(
                                color: Color(0xFF2196F3),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // Photo Item
                  return Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          _selectedImages[index],
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        ),
                      ),

                      // Delete Button
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => _removeImage(index),
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
      ],
    );
  }
}