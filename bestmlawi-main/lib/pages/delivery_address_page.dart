import 'package:bestmlawi/global_var.dart';
import 'package:bestmlawi/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as FirebaseAuth;
import 'package:flutter/material.dart';

class DeliveryAddressPage extends StatefulWidget {
  const DeliveryAddressPage({super.key});

  @override
  _DeliveryAddressPageState createState() => _DeliveryAddressPageState();
}

class _DeliveryAddressPageState extends State<DeliveryAddressPage> {
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _postalCodeController = TextEditingController();
  final FirebaseAuth.FirebaseAuth _auth = FirebaseAuth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;


  @override
  void initState() {
    super.initState();
    _loadAddress();
  }

  Future<void> _loadAddress() async {
    try {
      final FirebaseAuth.User? currentUser = _auth.currentUser;
      if (currentUser == null) return;

      final DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(currentUser.uid)
          .get();

      if (userDoc.exists) {
        final User user = User.fromFirestore(userDoc);
        setState(() {
          _countryController.text = user.country ?? '';
          _cityController.text = user.city ?? '';
          _addressController.text = user.address ?? '';
          _postalCodeController.text = user.postalCode ?? '';
        });
      }
    } catch (e) {
      print('Error loading address: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Delivery Address',
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: textInverseColor,
            fontSize: 20,
          ),
        ),
        backgroundColor: brandColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page Description
            Text(
              'Enter your delivery address details',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[700],
              ),
            ),
            SizedBox(height: 30),

            // Country Field
            _buildAddressField(
              label: 'Country',
              hintText: 'Enter your Country',
              controller: _countryController,
              icon: Icons.flag_outlined,
            ),
            SizedBox(height: 20),

            // City Field
            _buildAddressField(
              label: 'City',
              hintText: 'Enter your City',
              controller: _cityController,
              icon: Icons.location_city_outlined,
            ),
            SizedBox(height: 20),

            // Address Field
            _buildAddressField(
              label: 'Address',
              hintText: 'Enter your Address',
              controller: _addressController,
              icon: Icons.home_outlined,
            ),
            SizedBox(height: 20),

            // Postal Code Field
            _buildAddressField(
              label: 'Postal Code',
              hintText: 'Enter your Postal Code',
              controller: _postalCodeController,
              icon: Icons.local_post_office_outlined,
              keyboardType: TextInputType.number,
            ),

            SizedBox(height: 50),

            // Confirm Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: brandColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: _saveAddress,
                child: Text(
                  'Confirm',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: textInverseColor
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
    required String hintText,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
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
          child: Row(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Icon(icon, color: Colors.grey[600], size: 20),
              ),
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: hintText,
                    hintStyle: TextStyle(color: Colors.grey[500]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _saveAddress() async {
    final country = _countryController.text;
    final city = _cityController.text;
    final address = _addressController.text;
    final postalCode = _postalCodeController.text;

    if (country.isEmpty || city.isEmpty || address.isEmpty || postalCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please fill in all address fields'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }


    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Delivery address saved successfully!'),
      ),
    );

    await _firestore.collection('users').doc(_auth.currentUser!.uid).update({
      'country': country,
      'city': city,
      'address': address,
      'postalCode': postalCode,
    });
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _countryController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    _postalCodeController.dispose();
    super.dispose();
  }
}