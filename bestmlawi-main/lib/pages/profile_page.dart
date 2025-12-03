import 'dart:io';

import 'package:bestmlawi/func/function.dart';
import 'package:bestmlawi/global_var.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as FirebaseAuth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image_picker/image_picker.dart';
import '../models/user_model.dart'; // Make sure this path is correct!

class ProfilePage extends StatefulWidget {
  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _dateOfBirthController = TextEditingController();
  final TextEditingController _jobController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _postalCodeController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  String _selectedGender = 'Male';
  final List<String> _genders = ['Male', 'Female', 'Other'];

  User? _currentUser;
  String? profileImageUrl;
  bool _isLoading = true;

  final FirebaseAuth.FirebaseAuth _auth = FirebaseAuth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    try {
      final FirebaseAuth.User? firebaseUser = _auth.currentUser;
      if (firebaseUser == null) {
        Navigator.pop(context);
        return;
      }

      final DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .get();

      if (userDoc.exists) {
        final User user = User.fromFirestore(userDoc);

        String dobStr = '';
        if (user.dateOfBirth != null) {
          final d = user.dateOfBirth!;
          dobStr = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
        }

        setState(() {
          _currentUser = user;
          _isLoading = false;

          _nameController.text = user.name;
          _emailController.text = user.email;
          _phoneController.text = user.phoneNumber ?? '';
          _jobController.text = user.job ?? '';
          _dateOfBirthController.text = dobStr;
          _selectedGender = user.gender ?? 'Male';
          _countryController.text = user.country ?? '';
          _cityController.text = user.city ?? '';
          _postalCodeController.text = user.postalCode ?? '';
          _addressController.text = user.address ?? '';
          profileImageUrl = user.photoUrl;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('User profile not found.')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      print('Error loading profile: $e');
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load profile.')),
      );
      Navigator.pop(context);
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _dateOfBirthController.text =
        "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }

  void _changeProfilePicture() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Profile Picture'),
        content: const Text('Select image source'),
        actions: [
          TextButton(
            onPressed: () => _pickImage(ImageSource.camera),
            child: const Text('Camera'),
          ),
          TextButton(
            onPressed: () => _pickImage(ImageSource.gallery),
            child: const Text('Gallery'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    Navigator.pop(context);

    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: source, imageQuality: 70);



    if (image != null) {
      final inputImage = InputImage.fromFilePath(image.path);
      String? res = await CustomFunction.fileToBase64WithErrorHandling(File(image.path));

      final options = FaceDetectorOptions();
      final faceDetector = FaceDetector(options: options);

      final List<Face> faces = await faceDetector.processImage(inputImage);

      if (faces.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No face detected in the image')),
        );
        return;
      }


      if (res != null){
        setState(() {
          profileImageUrl = res;
        });
        await FirebaseFirestore.instance.collection('users').doc(_auth.currentUser!.uid).update({'photoUrl': res});
      }
    }
  }



  Future<void> _saveProfile() async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();
    final job = _jobController.text.trim();
    final dateOfBirthStr = _dateOfBirthController.text.trim();

    if (name.isEmpty || phone.isEmpty || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please fill in all required fields'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    DateTime? dob;
    if (dateOfBirthStr.isNotEmpty) {
      try {
        final parts = dateOfBirthStr.split('-');
        if (parts.length == 3) {
          dob = DateTime(
            int.parse(parts[0]),
            int.parse(parts[1]),
            int.parse(parts[2]),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Invalid date format')),
        );
        return;
      }
    }

    try {
      final updatedUser = _currentUser!.copyWith(
        name: name,
        phoneNumber: phone,
        job: job,
        gender: _selectedGender,
        dateOfBirth: dob,
        updatedAt: DateTime.now(),
        country: _countryController.text.trim(),
        city: _cityController.text.trim(),
        postalCode: _postalCodeController.text.trim(),
        address: _addressController.text.trim(),
      );

      final FirebaseAuth.User? currentUser = _auth.currentUser;
      if (currentUser == null) return;

      await _firestore
          .collection('users')
          .doc(currentUser.uid)
          .update(updatedUser.toMap());

      setState(() {
        _currentUser = updatedUser;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Profile updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      Future.delayed(Duration(milliseconds: 1500), () {
        Navigator.pop(context);
      });
    } catch (e) {
      print('Save error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save profile'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildProfilePicture() {
    return Center(
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  shape: BoxShape.circle,
                ),
                child: profileImageUrl != null
                    ? profileImageUrl!.startsWith("http") ?
                ClipRRect(
                  borderRadius: BorderRadius.circular(50),
                  child: Image.network(
                    profileImageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 50,
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                            : null,
                      );
                    },
                  ),
                ) :
                ClipRRect(
                  borderRadius: BorderRadius.circular(50),
                  child: CustomFunction.base64ToImageMemory(
                    profileImageUrl!,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                  ),
                ) : Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 50,
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.red[700],
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.camera_alt,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          TextButton(
            onPressed: _changeProfilePicture,
            child: Text(
              'Change Photo',
              style: TextStyle(
                color: Colors.red[700],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 8),
        Container(
          height: 50,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[400]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            readOnly: readOnly,
            onTap: onTap,
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 12),
              hintText: 'Enter your $label',
              hintStyle: TextStyle(color: Colors.grey[500]),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGenderSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Gender',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 8),
        Container(
          height: 50,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _genders.map((gender) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _selectedGender == gender ? Colors.red[700] : Colors.grey[700],
                      side: BorderSide(
                        color: _selectedGender == gender ? Colors.red[700]! : Colors.grey[400]!,
                      ),
                      backgroundColor: _selectedGender == gender ? Colors.red[50] : Colors.transparent,
                    ),
                    onPressed: () {
                      setState(() {
                        _selectedGender = gender;
                      });
                    },
                    child: Text(gender),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Edit Profile', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w500), ),
        backgroundColor: Colors.red[700],
        elevation: 0,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfilePicture(),
            SizedBox(height: 30),
            _buildFormField(label: 'Name', controller: _nameController),
            SizedBox(height: 20),
            _buildFormField(
              label: 'Phone Number',
              controller: _phoneController,
              keyboardType: TextInputType.phone,
            ),
            SizedBox(height: 20),
            _buildFormField(
              label: 'Email',
              controller: _emailController,
              readOnly: true,
            ),
            SizedBox(height: 20),
            _buildGenderSection(),
            SizedBox(height: 20),
            _buildFormField(
              label: 'Date Of Birth',
              controller: _dateOfBirthController,
              onTap: _selectDate,
              readOnly: true,
            ),
            SizedBox(height: 20),
            _buildFormField(label: 'Job', controller: _jobController),
            SizedBox(height: 20),
            _buildFormField(
              label: 'Country',
              controller: _countryController,
            ),
            SizedBox(height: 20),
            _buildFormField(
              label: 'City',
              controller: _cityController,
            ),
            SizedBox(height: 20),
            _buildFormField(
              label: 'Postal Code',
              controller: _postalCodeController,
            ),
            SizedBox(height: 20),
            _buildAddressField(label: 'Address', controller: _addressController),
            SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[700],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: _saveProfile,
                child: Text(
                  'Save',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: textInverseColor,
                  ),
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }
  Widget _buildAddressField({
    required String label,
    required TextEditingController controller,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 8),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12),
          height: 80, // taller for multi-line
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[400]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextField(
            controller: controller,
            maxLines: 3, // allows multiple lines
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: 'Enter your $label',
              hintStyle: TextStyle(color: Colors.grey[500]),
            ),
          ),
        ),
      ],
    );
  }
  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _dateOfBirthController.dispose();
    _jobController.dispose();
    _countryController.dispose();
    _cityController.dispose();
    _postalCodeController.dispose();
    _addressController.dispose();
    super.dispose();
  }
}