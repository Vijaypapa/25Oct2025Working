import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../core/models/verification.dart';
import '../../core/providers.dart';

class PhotoVerificationPage extends ConsumerStatefulWidget {
  const PhotoVerificationPage({super.key});

  @override
  ConsumerState<PhotoVerificationPage> createState() => _PhotoVerificationPageState();
}

class _PhotoVerificationPageState extends ConsumerState<PhotoVerificationPage> {
  File? _verificationPhoto;
  bool _isProcessing = false;
  String _statusMessage = 'Take a clear selfie for verification';
  int _currentStep = 0;
  final List<String> _steps = [
    'Take a clear selfie',
    'Review your photo',
    'Verification in progress',
    'Verification complete'
  ];

  Future<void> _takeVerificationPhoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.front,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 90,
    );

    if (image != null) {
      setState(() {
        _verificationPhoto = File(image.path);
        _currentStep = 1;
        _statusMessage = 'Review your photo. Make sure your face is clearly visible.';
      });
    }
  }

  Future<void> _submitVerification() async {
    if (_verificationPhoto == null) return;

    setState(() {
      _isProcessing = true;
      _currentStep = 2;
      _statusMessage = 'Verifying your identity...';
    });

    // Simulate verification process
    await Future.delayed(const Duration(seconds: 3));

    // 80% chance of success for demo
    final random = DateTime.now().millisecond % 10;
    final bool isSuccess = random < 8;

    if (isSuccess) {
      // Update verification status
      ref.read(verificationProvider.notifier).state = VerificationStatus.approved;
      setState(() {
        _currentStep = 3;
        _statusMessage = 'Verification successful!';
      });

      await Future.delayed(const Duration(seconds: 1));

      _showSuccessDialog(context);
    } else {
      setState(() {
        _isProcessing = false;
        _currentStep = 1;
        _statusMessage = 'Verification failed. Please try again with a clearer photo.';
      });

      _showFailureDialog(context);
    }
  }

  void _retakePhoto() {
    setState(() {
      _verificationPhoto = null;
      _currentStep = 0;
      _statusMessage = 'Take a clear selfie for verification';
    });
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.verified, color: Colors.green),
              SizedBox(width: 8),
              Text('Verification Successful!'),
            ],
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 48),
              SizedBox(height: 16),
              Text(
                'Your identity has been verified successfully!',
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8),
              Text(
                'You now have a verified badge on your profile.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context); // Go back to profile
              },
              child: const Text('Great!'),
            ),
          ],
        );
      },
    );
  }

  void _showFailureDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.error, color: Colors.orange),
              SizedBox(width: 8),
              Text('Verification Failed'),
            ],
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.warning, color: Colors.orange, size: 48),
              SizedBox(height: 16),
              Text(
                'We couldn\'t verify your identity with this photo.',
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8),
              Text(
                'Please try again with a clearer, well-lit photo where your face is clearly visible.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Try Again'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Photo Verification'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress Steps
            _buildProgressSteps(),
            const SizedBox(height: 30),

            // Instructions
            _buildInstructions(),
            const SizedBox(height: 30),

            // Photo Preview
            _buildPhotoPreview(),
            const SizedBox(height: 20),

            // Status Message
            _buildStatusMessage(),
            const SizedBox(height: 30),

            // Action Buttons
            _buildActionButtons(),

            const Spacer(),

            // Tips
            _buildTipsSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressSteps() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Verification Steps',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: _steps.asMap().entries.map((entry) {
            final index = entry.key;
            final step = entry.value;
            return Expanded(
              child: Column(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: _currentStep >= index ? Colors.purple : Colors.grey[300],
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          color: _currentStep >= index ? Colors.white : Colors.grey[600],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    step,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10,
                      color: _currentStep >= index ? Colors.purple : Colors.grey,
                      fontWeight: _currentStep >= index ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildInstructions() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Icon(Icons.face_retouching_natural, size: 40, color: Colors.blue),
          const SizedBox(height: 10),
          const Text(
            'Take a Clear Selfie',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _currentStep == 0
                ? 'Make sure your face is clearly visible and matches your profile photos'
                : 'Review your photo and continue with verification',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoPreview() {
    return Center(
      child: Container(
        width: 200,
        height: 200,
        decoration: BoxDecoration(
          border: Border.all(
            color: _verificationPhoto != null ? Colors.green : Colors.grey,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: _verificationPhoto != null
            ? ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.file(_verificationPhoto!, fit: BoxFit.cover),
        )
            : const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.camera_alt, size: 50, color: Colors.grey),
            SizedBox(height: 10),
            Text('No photo taken'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusMessage() {
    return Text(
      _statusMessage,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 16,
        color: _isProcessing ? Colors.blue : Colors.grey[700],
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildActionButtons() {
    if (_currentStep == 0) {
      return Center(
        child: ElevatedButton.icon(
          onPressed: _takeVerificationPhoto,
          icon: const Icon(Icons.camera_alt),
          label: const Text('Take Verification Photo'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.purple,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
        ),
      );
    } else if (_currentStep == 1) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          OutlinedButton.icon(
            onPressed: _retakePhoto,
            icon: const Icon(Icons.refresh),
            label: const Text('Retake Photo'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
          const SizedBox(width: 16),
          ElevatedButton.icon(
            onPressed: _submitVerification,
            icon: const Icon(Icons.verified),
            label: const Text('Submit for Verification'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      );
    } else if (_currentStep == 2) {
      return const Center(
        child: Column(
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Verifying your photo...'),
          ],
        ),
      );
    } else {
      return Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Back to Profile'),
        ),
      );
    }
  }

  Widget _buildTipsSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tips for better verification:',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text('• Make sure your face is clearly visible'),
          Text('• Use good lighting'),
          Text('• Remove sunglasses or hats'),
          Text('• Use the same appearance as your profile photos'),
        ],
      ),
    );
  }
}