import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';
import '../../../core/providers.dart';
import '../../../core/models/social_post.dart';
import 'image_picker_bottom_sheet.dart';
import 'color_picker_modal.dart';

class CreatePostButton extends StatelessWidget {
  const CreatePostButton({super.key});

  void _showCreatePostModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const CreatePostModal(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => _showCreatePostModal(context),
      backgroundColor: Colors.orange,
      child: const Icon(Icons.add, color: Colors.white, size: 28),
    );
  }
}

class CreatePostModal extends ConsumerStatefulWidget {
  const CreatePostModal({super.key});

  @override
  ConsumerState<CreatePostModal> createState() => _CreatePostModalState();
}

class _CreatePostModalState extends ConsumerState<CreatePostModal> {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _textFocusNode = FocusNode();

  String _selectedColor = 'orange';
  String _selectedTextColor = 'white';
  bool _isPosting = false;
  File? _selectedImage;

  // Constant images for testing
  final List<String> _testImages = [
    'https://images.unsplash.com/photo-1579546929518-9e396f3cc809?w=400',
    'https://images.unsplash.com/photo-1453728013993-6d66e9c9123a?w=400',
    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
    'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=400',
  ];

  final List<Map<String, dynamic>> _colorOptions = [
    {
      'name': 'orange',
      'gradient': [const Color(0xFFFF6B35), const Color(0xFFFF8E53)],
      'icon': Icons.wb_sunny_outlined
    },
    {
      'name': 'blue',
      'gradient': [const Color(0xFF4F6BED), const Color(0xFF6F8EFA)],
      'icon': Icons.water_drop_outlined
    },
    {
      'name': 'purple',
      'gradient': [const Color(0xFF9D50BB), const Color(0xFF6E48AA)],
      'icon': Icons.nightlight_outlined
    },
    {
      'name': 'green',
      'gradient': [const Color(0xFF56AB2F), const Color(0xFFA8E6CF)],
      'icon': Icons.eco_outlined
    },
    {
      'name': 'pink',
      'gradient': [const Color(0xFFFF6B9D), const Color(0xFFFF8E53)],
      'icon': Icons.favorite_outline
    },
    {
      'name': 'teal',
      'gradient': [const Color(0xFF00D2FF), const Color(0xFF3A7BD5)],
      'icon': Icons.waves_outlined
    },
  ];

  final List<Map<String, dynamic>> _textColorOptions = [
    {'name': 'white', 'color': Colors.white, 'icon': Icons.format_color_text},
    {'name': 'black', 'color': Colors.black, 'icon': Icons.format_color_text},
  ];

  @override
  void initState() {
    super.initState();
    _textFocusNode.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _textFocusNode.dispose();
    super.dispose();
  }

  void _showImagePicker() {
    showModalBottomSheet(
      context: context,
      builder: (context) => ImagePickerBottomSheet(
        onImageSelected: (file) {
          setState(() {
            _selectedImage = file;
          });
        },
        onRemoveImage: () {
          setState(() {
            _selectedImage = null;
          });
        },
      ),
    );
  }

  void _showColorPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ColorPickerModal(
        currentColor: _selectedColor,
        colorOptions: _colorOptions,
        onColorSelected: (color) {
          setState(() {
            _selectedColor = color;
          });
        },
      ),
    );
  }

  bool _canPost() {
    return _textController.text.trim().isNotEmpty || _selectedImage != null;
  }

  void _createPost() async {
    if (!_canPost()) return;

    setState(() {
      _isPosting = true;
    });

    // Simulate API call delay
    await Future.delayed(const Duration(seconds: 1));

    // Get current user from provider
    final currentUser = ref.read(currentUserProvider);

    // Use constant test image when posting image
    String? imageUrl;
    if (_selectedImage != null) {
      // Use a random test image from our constants
      imageUrl = _testImages[DateTime.now().millisecondsSinceEpoch % _testImages.length];
    }

    // Create the new post
    final newPost = SocialPost(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: currentUser.id,
      user: currentUser,
      type: _selectedImage != null ? PostType.image : PostType.text,
      content: _textController.text.trim(),
      imageUrls: _selectedImage != null ? [imageUrl!] : null,
      poll: null,
      createdAt: DateTime.now(),
      expiresAt: DateTime.now().add(const Duration(hours: 24)),
      likeCount: 0,
      replyCount: 0,
      viewCount: 0,
      isExpired: false,
      backgroundColor: _selectedColor,
      textColor: _selectedTextColor,
    );

    // Add post to provider
    ref.read(socialFeedPostsProvider.notifier).addPost(newPost);

    setState(() {
      _isPosting = false;
    });

    if (mounted) {
      Navigator.of(context).pop();
      _resetForm();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Post created! It will expire in 24 hours.'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  void _resetForm() {
    _textController.clear();
    _selectedImage = null;
    _selectedColor = 'orange';
    _selectedTextColor = 'white';
  }

  Widget _buildEnhancedPreview() {
    final hasImage = _selectedImage != null;
    final hasText = _textController.text.trim().isNotEmpty;

    return Container(
      width: double.infinity,
      height: 300,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.grey[50],
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Stack(
        children: [
          // Background gradient for text posts
          if (!hasImage && hasText)
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: _getSelectedGradient(),
              ),
            ),

          // Image content
          if (hasImage)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(
                _selectedImage!,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
              ),
            ),

          // Text overlay for image posts - FIXED: Position at bottom
          if (hasText && hasImage)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withOpacity(0.8),
                      Colors.black.withOpacity(0.4),
                      Colors.transparent,
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                ),
                child: Text(
                  _textController.text,
                  style: TextStyle(
                    color: _getSelectedTextColor(),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),

          // Standalone text (no image)
          if (hasText && !hasImage)
            Container(
              padding: const EdgeInsets.all(24),
              alignment: Alignment.center,
              child: Text(
                _textController.text,
                style: TextStyle(
                  color: _getSelectedTextColor(),
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
                maxLines: 6,
                overflow: TextOverflow.ellipsis,
              ),
            ),

          // Empty state
          if (!hasImage && !hasText)
            const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.photo_library_rounded, size: 50, color: Colors.grey),
                  SizedBox(height: 12),
                  Text(
                    'Add photos or text',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Preview will appear here',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = _selectedImage != null;
    final hasText = _textController.text.trim().isNotEmpty;

    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Colors.grey[200]!,
                  width: 1,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _resetForm();
                  },
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 16,
                    ),
                  ),
                ),
                const Text(
                  'Create Post',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: _isPosting || !_canPost() ? null : _createPost,
                  child: _isPosting
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : Text(
                    'Post',
                    style: TextStyle(
                      color: _canPost() ? Colors.orange : Colors.grey,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Content Preview
                  _buildEnhancedPreview(),
                  const SizedBox(height: 20),

                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _showImagePicker,
                          icon: Icon(
                            hasImage ? Icons.photo_library : Icons.add_photo_alternate_outlined,
                            color: Colors.orange,
                            size: 20,
                          ),
                          label: Text(
                            hasImage ? 'Change Photo' : 'Add Photo',
                            style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.w500),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.orange,
                            side: const BorderSide(color: Colors.orange),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      // Color Picker Button (only show if there's text)
                      if (hasText)
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.orange),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: IconButton(
                            onPressed: _showColorPicker,
                            icon: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                gradient: _getSelectedGradient(),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.palette, size: 18, color: Colors.white),
                            ),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Text input - FIXED: Made it scrollable and visible
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          TextField(
                            controller: _textController,
                            focusNode: _textFocusNode,
                            maxLines: 4,
                            maxLength: 280,
                            decoration: InputDecoration(
                              hintText: "What's on your mind?",
                              hintStyle: const TextStyle(color: Colors.grey),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.grey[300]!),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Colors.orange),
                              ),
                              contentPadding: const EdgeInsets.all(16),
                              suffixIcon: _textFocusNode.hasFocus
                                  ? IconButton(
                                onPressed: () {
                                  _textController.clear();
                                  setState(() {});
                                },
                                icon: const Icon(Icons.clear, color: Colors.grey),
                              )
                                  : null,
                            ),
                            onChanged: (value) => setState(() {}),
                          ),

                          // Character count
                          if (_textController.text.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                '${_textController.text.length}/280',
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  color: _textController.text.length > 280 ? Colors.red : Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ),

                          const SizedBox(height: 20),

                          // Info text
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.orange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.orange.withOpacity(0.3)),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.info_outline, color: Colors.orange[700], size: 20),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Post Expiry',
                                        style: TextStyle(
                                          color: Colors.orange[700],
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'This post will be visible to your matches for 24 hours. Make it count!',
                                        style: TextStyle(
                                          color: Colors.orange[700],
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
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
        ],
      ),
    );
  }

  LinearGradient _getSelectedGradient() {
    final option = _colorOptions.firstWhere(
          (opt) => opt['name'] == _selectedColor,
      orElse: () => _colorOptions.first,
    );
    return LinearGradient(
      colors: option['gradient'] as List<Color>,
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  Color _getSelectedTextColor() {
    final option = _textColorOptions.firstWhere(
          (opt) => opt['name'] == _selectedTextColor,
      orElse: () => _textColorOptions.first,
    );
    return option['color'] as Color;
  }
}