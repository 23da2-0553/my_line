import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../utils/app_theme.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/user_model.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AppAuthProvider>(context, listen: false);
    final profile = authProvider.userProfile;
    
    _nameController = TextEditingController(text: profile?.displayName ?? "");
    _emailController = TextEditingController(text: profile?.email ?? authProvider.user?.email ?? "");
    _phoneController = TextEditingController(text: profile?.phoneNumber ?? "");
  }
  
  Uint8List? _imageData;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1000,
        maxHeight: 1000,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _imageData = bytes;
        });
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  Future<String?> _uploadImage(String uid) async {
    if (_imageData == null) return null;
    try {
      final fileName = 'user_profiles/${uid}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final storageRef = FirebaseStorage.instance.ref().child(fileName);
      
      final uploadTask = storageRef.putData(
        _imageData!,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      
      // Add a timeout to prevent hanging on Web if CORS is not configured
      final snapshot = await uploadTask.timeout(const Duration(seconds: 15), onTimeout: () {
        throw Exception("Upload timed out. This usually means Firebase Storage is not enabled in your console, or CORS settings are blocking the request.");
      });
      
      return await snapshot.ref.getDownloadURL();
    } on FirebaseException catch (e) {
      debugPrint("Firebase Storage Exception: ${e.code} - ${e.message}");
      if (e.code == 'unknown' || e.message?.contains('bucket') == true || e.message?.contains('not found') == true || e.code == 'retry-limit-exceeded') {
        throw Exception("Firebase Storage has not been enabled yet! Please open your Firebase Console, click 'Storage' in the left menu, and click 'Get Started' to activate it.");
      }
      rethrow;
    } catch (e) {
      debugPrint("Error uploading image: $e");
      rethrow;
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Profile Photo",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildPickerOption(
                  Icons.photo_library_outlined,
                  "Gallery",
                  () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.gallery);
                  },
                ),
                _buildPickerOption(
                  Icons.camera_alt_outlined,
                  "Camera",
                  () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildPickerOption(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              shape: BoxShape.circle,
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Icon(icon, color: Theme.of(context).iconTheme.color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: Theme.of(context).iconTheme.color, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Edit Profile",
          style: TextStyle(color: Theme.of(context).textTheme.headlineSmall?.color, fontWeight: FontWeight.bold, fontSize: 20),
        ),
        centerTitle: true,
      ),
      body: Consumer<AppAuthProvider>(
        builder: (context, auth, _) => SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Profile Picture Section
              GestureDetector(
                onTap: _showImagePickerOptions,
                child: Center(
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 60,
                        backgroundColor: AppColors.lightGrey,
                        backgroundImage: _imageData != null
                            ? MemoryImage(_imageData!)
                            : (auth.userProfile?.photoUrl.isNotEmpty == true)
                                ? (auth.userProfile!.photoUrl.startsWith('data:image')
                                    ? MemoryImage(base64Decode(auth.userProfile!.photoUrl.split(',').last))
                                    : NetworkImage(auth.userProfile!.photoUrl) as ImageProvider)
                                : const NetworkImage("https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=1974&auto=format&fit=crop") as ImageProvider,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt_outlined,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // Form Fields
              _buildTextField("Full Name", _nameController, Icons.person_outline_rounded),
              const SizedBox(height: 20),
              _buildTextField("Email Address", _emailController, Icons.email_outlined),
              const SizedBox(height: 20),
              _buildTextField("Phone Number", _phoneController, Icons.phone_outlined),
              
              const SizedBox(height: 60),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: (_isSaving || auth.isLoading) ? null : () async {
                    setState(() { _isSaving = true; });
                    try {
                      if (auth.user == null) {
                        throw Exception("User session not found. Please log in again.");
                      }

                      String photoUrl = auth.userProfile?.photoUrl ?? '';
                      
                      if (_imageData != null) {
                        try {
                          final uploadedUrl = await _uploadImage(auth.user!.uid);
                          if (uploadedUrl != null) {
                            photoUrl = uploadedUrl;
                          } else {
                            throw Exception("Image upload failed. Please try again.");
                          }
                        } catch (storageError) {
                          debugPrint("Firebase Storage failed, falling back to local base64 storage: $storageError");
                          photoUrl = 'data:image/jpeg;base64,${base64Encode(_imageData!)}';
                        }
                      }
                      
                      final updatedUser = UserModel(
                        uid: auth.user!.uid,
                        email: _emailController.text.trim(),
                        displayName: _nameController.text.trim(),
                        phoneNumber: _phoneController.text.trim(),
                        photoUrl: photoUrl,
                        address: auth.userProfile?.address ?? '',
                      );
                      
                      final success = await auth.updateProfile(updatedUser);
                      
                      if (context.mounted) {
                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text("Profile saved successfully!"),
                              backgroundColor: Theme.of(context).primaryColor,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          Navigator.pop(context);
                        } else {
                          throw Exception(auth.errorMessage.isNotEmpty ? auth.errorMessage : "Failed to update profile.");
                        }
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Error: ${e.toString().replaceAll("Exception: ", "")}"),
                            backgroundColor: Colors.red,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    } finally {
                      if (mounted) {
                        setState(() { _isSaving = false; });
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: (_isSaving || auth.isLoading)
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text(
                        "Save Changes",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: Theme.of(context).iconTheme.color, size: 20),
            filled: true,
            fillColor: Theme.of(context).cardColor,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Theme.of(context).dividerColor, width: 1.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Theme.of(context).dividerColor, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
