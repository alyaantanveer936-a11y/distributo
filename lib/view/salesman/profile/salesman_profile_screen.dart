import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/theme/app_background.dart';
import '../../../../customWidgets/profile_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../viewmodel/distribution_viewmodel.dart';
import '../../../../model/distribution_model.dart';

class SalesmanProfileScreen extends ConsumerStatefulWidget {
  const SalesmanProfileScreen({super.key});

  @override
  ConsumerState<SalesmanProfileScreen> createState() => _SalesmanProfileScreenState();
}

class _SalesmanProfileScreenState extends ConsumerState<SalesmanProfileScreen> {
  Map<String, dynamic>? userData;
  String? documentId;
  bool isLoading = true;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && user.email != null) {
      final query = await FirebaseFirestore.instance
          .collection('salesmen')
          .where('email', isEqualTo: user.email)
          .get();
          
      if (query.docs.isNotEmpty && mounted) {
        setState(() {
          userData = query.docs.first.data();
          documentId = query.docs.first.id;
          isLoading = false;
        });
      } else if (mounted) {
        setState(() => isLoading = false);
      }
    } else if (mounted) {
      setState(() => isLoading = false);
    }
  }

  Future<void> _pickAndUploadImage(ImageSource source) async {
    final primaryColor = Theme.of(context).colorScheme.primary;
    try {
      if (documentId == null) return;
      
      final XFile? image = await _picker.pickImage(
        source: source, 
        imageQuality: 30,
        maxWidth: 400,
        maxHeight: 400,
      );
      if (image == null) return;

      if (!mounted) return;

      final CroppedFile? croppedFile = await ImageCropper().cropImage(
        sourcePath: image.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Profile Picture',
            toolbarColor: primaryColor,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.square,
            lockAspectRatio: true,
          ),
          IOSUiSettings(
            title: 'Crop Profile Picture',
            aspectRatioLockEnabled: true,
          ),
        ],
      );

      if (croppedFile == null) return;

      setState(() => isLoading = true);

      final bytes = await File(croppedFile.path).readAsBytes();
      final base64Image = base64Encode(bytes);

      // Update Firestore directly with base64 string
      await FirebaseFirestore.instance.collection('salesmen').doc(documentId).update({
        'profileImage': base64Image,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile picture updated successfully!')));
        _loadUserData();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error uploading image: $e')));
        setState(() => isLoading = false);
      }
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickAndUploadImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Camera'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickAndUploadImage(ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text("Profile"),
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.all(15.0),
                child: Column(
                  children: [
                    FutureBuilder<DocumentSnapshot>(
                      future: userData?['adminId'] != null ? FirebaseFirestore.instance.collection('users').doc(userData!['adminId']).get() : null,
                      builder: (context, adminSnapshot) {
                        String companyName = "Company";
                        if (adminSnapshot.hasData && adminSnapshot.data!.exists) {
                          companyName = adminSnapshot.data!.get('companyName') ?? "Company";
                        }
                        
                        final distributions = ref.watch(distributionProvider);
                        final distributionId = userData?['distributionId'];
                        final distributionName = distributions.firstWhere((d) => d.id == distributionId, orElse: () => const Distribution(id: '', city: 'Region', adminId: '')).city;

                        return ProfileCard(
                          name: userData?['name'] ?? "Salesman",
                          companyName: companyName,
                          role: "Salesman",
                          place: distributionName,
                          profileImageUrl: userData?['profileImage'],
                          onImageTap: _showImagePickerOptions,
                        );
                      }
                    ),
                    const SizedBox(height: 20),
                    ListTile(
                      leading: const Icon(Icons.email),
                      title: const Text("Email"),
                      subtitle: Text(userData?['email'] ?? "No email"),
                    ),
                    ListTile(
                      leading: const Icon(Icons.phone),
                      title: const Text("Phone"),
                      subtitle: Text(userData?['phone'] ?? "No phone"),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
