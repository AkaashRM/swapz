import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'categories_data.dart';

const Color _purple = Color(0xFF5B0EA6);
const Color _darkPurple = Color(0xFF4F0099);
const Color _dark = Color(0xFF16121F);
const Color _grey = Color(0xFF6B6B7B);

class SellPage extends StatefulWidget {
  const SellPage({super.key, this.onBack, this.showBottomNavigation = false});

  final VoidCallback? onBack;
  final bool showBottomNavigation;

  @override
  State<SellPage> createState() => _SellPageState();
}

class _SellPageState extends State<SellPage> {
  static const int maxPhotos = 5;

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _locationController = TextEditingController(
    text: 'Chennai, Tamil Nadu',
  );

  final ImagePicker _picker = ImagePicker();
  final List<Uint8List> _photos = [];

  CategoryItem? _category;
  String? _subcategory;
  String _condition = 'Good';
  bool _posting = false;
  DateTime? _validUntil;

  final List<String> _conditions = ['New', 'Like new', 'Good', 'Fair'];

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickPhotos() async {
    if (_photos.length >= maxPhotos) {
      _showMessage('You can add up to $maxPhotos photos');
      return;
    }
    final files = await _picker.pickMultiImage(
      maxWidth: 600,
      maxHeight: 600,
      imageQuality: 55,
    );
    if (files.isEmpty) return;

    final remaining = maxPhotos - _photos.length;
    for (final file in files.take(remaining)) {
      final bytes = await file.readAsBytes();
      _photos.add(bytes);
    }
    if (mounted) setState(() {});
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickValidUntil() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _validUntil ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 18, minute: 0),
    );
    if (time == null) return;

    setState(() {
      _validUntil = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  String _validUntilText() {
    final d = _validUntil!;
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hour12 = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final minute = d.minute.toString().padLeft(2, '0');
    final ampm = d.hour >= 12 ? 'PM' : 'AM';
    return '${d.day} ${months[d.month - 1]} ${d.year}, $hour12:$minute $ampm';
  }

  Widget _validityPicker() {
    final hasValue = _validUntil != null;
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: _pickValidUntil,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                color: hasValue ? const Color(0xFFF1E9FB) : Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: hasValue ? _purple : const Color(0xFFDAD6E6),
                  width: hasValue ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.timer_outlined, color: _purple),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      hasValue
                          ? _validUntilText()
                          : 'Set validity date and time',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: hasValue
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: hasValue ? _purple : _grey,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (hasValue)
          IconButton(
            onPressed: () => setState(() => _validUntil = null),
            icon: const Icon(Icons.close, color: _grey),
          ),
      ],
    );
  }

  Future<void> _postAd() async {
    if (_posting) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showMessage('Please sign in to post an ad');
      return;
    }
    if (_photos.isEmpty) {
      _showMessage('Please add at least one photo');
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    if (_category?.name == 'Tickets' && _validUntil == null) {
      _showMessage('Please set the validity date and time for tickets');
      return;
    }
    if (_validUntil != null && !_validUntil!.isAfter(DateTime.now())) {
      _showMessage('The validity time must be in the future');
      return;
    }

    // Photos are saved inside the database as text, so keep them small
    final encoded = _photos.map((bytes) => base64Encode(bytes)).toList();
    final totalSize = encoded.fold<int>(0, (sum, p) => sum + p.length);
    if (totalSize > 850000) {
      _showMessage('Photos are too large. Remove one or two photos.');
      return;
    }

    setState(() => _posting = true);

    try {
      await FirebaseFirestore.instance.collection('listings').add({
        'title': _titleController.text.trim(),
        'description': _descController.text.trim(),
        'price': double.parse(_priceController.text.trim()),
        'category': _category?.name ?? '',
        'subcategory': _subcategory ?? '',
        'condition': _condition,
        'location': _locationController.text.trim(),
        'photos': encoded,
        'sellerId': user.uid,
        'sellerName': (user.displayName ?? '').trim().isEmpty
            ? 'Swapz user'
            : user.displayName!.trim(),
        if (_validUntil != null) 'expiresAt': Timestamp.fromDate(_validUntil!),
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text('Ad posted!'),
          content: const Text('Your item is now live on Swapz.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      if (mounted) Navigator.pop(context);
    } on FirebaseException catch (e) {
      if (mounted) {
        _showMessage(
          e.code == 'permission-denied'
              ? 'Not allowed. Please check the Firestore rules.'
              : 'Could not post the ad (${e.code}).',
        );
      }
    } catch (e) {
      if (mounted) _showMessage('Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _posting = false);
    }
  }

  InputDecoration _decoration(
    String label, {
    IconData? icon,
    String? prefixText,
    String? hint,
  }) {
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(22),
      borderSide: BorderSide(color: c, width: w),
    );
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixText: prefixText,
      prefixIcon: icon == null ? null : Icon(icon, color: _purple),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      border: border(const Color(0xFFDAD6E6)),
      enabledBorder: border(const Color(0xFFDAD6E6)),
      focusedBorder: border(_purple, 2),
      errorBorder: border(Colors.red),
      focusedErrorBorder: border(Colors.red, 2),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: _dark,
        ),
      ),
    );
  }

  // ---------- Photos ----------
  Widget _addPhotoTile() {
    return GestureDetector(
      onTap: _pickPhotos,
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _purple, width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add_a_photo_outlined, color: _purple, size: 30),
            const SizedBox(height: 6),
            Text(
              '${_photos.length}/$maxPhotos',
              style: const TextStyle(
                color: _purple,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _photoTile(int index) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.memory(
            _photos[index],
            width: 100,
            height: 100,
            fit: BoxFit.cover,
          ),
        ),
        if (index == 0)
          Positioned(
            left: 6,
            bottom: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xAA000000),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Cover',
                style: TextStyle(color: Colors.white, fontSize: 11),
              ),
            ),
          ),
        Positioned(
          right: 4,
          top: 4,
          child: GestureDetector(
            onTap: () => setState(() => _photos.removeAt(index)),
            child: Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: Color(0xCC000000),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _photoSection() {
    return SizedBox(
      height: 100,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _addPhotoTile(),
          for (int i = 0; i < _photos.length; i++) ...[
            const SizedBox(width: 10),
            _photoTile(i),
          ],
        ],
      ),
    );
  }

  // ---------- Build ----------
  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context).size;
    final double width = media.width > 430 ? 430 : media.width;
    final subs = _category?.subcategories ?? [];

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SizedBox(
          width: width,
          height: media.height,
          child: Container(
            color: Colors.white,
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 20, 8),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed:
                              widget.onBack ?? () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back, color: _dark),
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          'Sell an item',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: _dark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        8,
                        20,
                        widget.showBottomNavigation ? 128 : 30,
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _sectionTitle('Add photos'),
                            _photoSection(),
                            const SizedBox(height: 4),
                            const Text(
                              'The first photo is the cover. Up to 5 photos.',
                              style: TextStyle(fontSize: 13, color: _grey),
                            ),
                            const SizedBox(height: 20),

                            _sectionTitle('Item details'),
                            TextFormField(
                              controller: _titleController,
                              textCapitalization: TextCapitalization.sentences,
                              decoration: _decoration(
                                'Title',
                                hint: 'e.g. iPhone 13, 128 GB',
                              ),
                              validator: (v) {
                                if (v == null || v.trim().length < 4) {
                                  return 'Enter a title (at least 4 letters)';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _descController,
                              maxLines: 4,
                              maxLength: 500,
                              textCapitalization: TextCapitalization.sentences,
                              decoration: _decoration(
                                'Description',
                                hint: 'Age, condition, reason for selling...',
                              ),
                              validator: (v) {
                                if (v == null || v.trim().length < 10) {
                                  return 'Describe your item (at least 10 letters)';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _priceController,
                              keyboardType: TextInputType.number,
                              decoration: _decoration(
                                'Price',
                                prefixText: '₹ ',
                              ),
                              validator: (v) {
                                final value = double.tryParse((v ?? '').trim());
                                if (value == null || value <= 0) {
                                  return 'Enter a valid price';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),

                            _sectionTitle('Category'),
                            DropdownButtonFormField<CategoryItem>(
                              value: _category,
                              isExpanded: true,
                              decoration: _decoration(
                                'Select category',
                                icon: Icons.category_outlined,
                              ),
                              items: kCategories
                                  .map(
                                    (c) => DropdownMenuItem(
                                      value: c,
                                      child: Text(c.name),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (c) => setState(() {
                                _category = c;
                                _subcategory = null;
                              }),
                              validator: (v) =>
                                  v == null ? 'Please select a category' : null,
                            ),
                            if (subs.isNotEmpty) ...[
                              const SizedBox(height: 14),
                              DropdownButtonFormField<String>(
                                key: ValueKey(_category?.name),
                                value: _subcategory,
                                isExpanded: true,
                                decoration: _decoration(
                                  'Select sub-category',
                                  icon: Icons.list_alt,
                                ),
                                items: subs
                                    .map(
                                      (s) => DropdownMenuItem(
                                        value: s,
                                        child: Text(s),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (s) =>
                                    setState(() => _subcategory = s),
                                validator: (v) => v == null
                                    ? 'Please select a sub-category'
                                    : null,
                              ),
                            ],
                            const SizedBox(height: 20),

                            _sectionTitle('Condition'),
                            Wrap(
                              spacing: 10,
                              runSpacing: 8,
                              children: _conditions.map((c) {
                                final selected = _condition == c;
                                return ChoiceChip(
                                  label: Text(c),
                                  selected: selected,
                                  showCheckmark: false,
                                  selectedColor: _purple,
                                  backgroundColor: Colors.white,
                                  labelStyle: TextStyle(
                                    color: selected ? Colors.white : _dark,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                    side: BorderSide.none,
                                  ),
                                  onSelected: (_) =>
                                      setState(() => _condition = c),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 20),

                            _sectionTitle('Valid until (optional)'),
                            const Text(
                              'For tickets, food, offers or anything that expires. Items with a validity also show in the Instant tab. Required for Tickets.',
                              style: TextStyle(
                                fontSize: 13,
                                color: _grey,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 10),
                            _validityPicker(),
                            const SizedBox(height: 20),

                            _sectionTitle('Location'),
                            TextFormField(
                              controller: _locationController,
                              decoration: _decoration(
                                'Location',
                                icon: Icons.location_on_outlined,
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Enter your location';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 28),

                            GestureDetector(
                              onTap: _postAd,
                              child: Container(
                                width: double.infinity,
                                height: 56,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [_purple, _darkPurple],
                                  ),
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: _posting
                                    ? const Center(
                                        child: SizedBox(
                                          width: 26,
                                          height: 26,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 3,
                                          ),
                                        ),
                                      )
                                    : const Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.check_circle_outline,
                                            color: Colors.white,
                                          ),
                                          SizedBox(width: 10),
                                          Text(
                                            'Post Ad',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 20,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
