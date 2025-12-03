import 'package:bestmlawi/func/function.dart';
import 'package:bestmlawi/pages/my_orders_page.dart';
import 'package:bestmlawi/pages/order_history_page.dart';
import 'package:bestmlawi/pages/sign_in_page.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide User;
import '../models/user_model.dart';
import '../pages/cart_page.dart';
import '../pages/change_password_page.dart';
import '../pages/contact_us_page.dart';
import '../pages/delivery_address_page.dart';
import '../pages/favorites_page.dart';
import '../pages/profile_page.dart';


class AppDrawer extends StatefulWidget {
  @override
  _AppDrawerState createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  User? _currentUser;

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    try {
      final authUser = _auth.currentUser;
      print("AUTH USER: $authUser");

      if (authUser == null) {
        // User not logged in → redirect
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => SignInPage()),
        );
        return;
      }

      final userDoc = await _firestore
          .collection('users')
          .doc(authUser.uid)
          .get();

      print("User doc exists: ${userDoc.exists}");
      print("User data: ${userDoc.data()}");

      if (!userDoc.exists) {
        // Firestore user not created → force logout or redirect
        await _auth.signOut();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => SignInPage()),
        );
        return;
      }

      setState(() {
        _currentUser = User.fromFirestore(userDoc);
      });
    } catch (e) {
      print('Error loading user data: $e');
    }
  }


  Future<void> _logout() async {
    try {
      await _auth.signOut();
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => SignInPage()),
            (route) => false,
      );
    } catch (e) {
      print('Error during logout: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Color(0xFFB61300),
      child: _currentUser == null
          ? Center(child: CircularProgressIndicator())
          : Container(
        width: 240,
        child: _buildDrawerContent(),
      ),
    );
  }


  Widget _buildDrawerContent() {
    return ClipRRect(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 40),
          _buildUserHeader(),
          SizedBox(height: 24),
          _buildMenuOptions(),
        ],
      ),
    );
  }

  Widget _buildUserHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Color(0xFFB61300),
      ),
      child: Row(
        children: [
          // User Avatar
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.grey[700],
              shape: BoxShape.circle,
            ),
            child: _currentUser!.photoUrl != null
                ? _currentUser!.photoUrl!.startsWith("http") ?
            ClipRRect(
              borderRadius: BorderRadius.circular(50),
              child: Image.network(
                _currentUser!.photoUrl!,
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
                  _currentUser!.photoUrl!,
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
          SizedBox(width: 16),

          // User Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _currentUser!.name,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  _currentUser!.email,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuOptions() {
    return Container(
      decoration: BoxDecoration(
        color: Color(0xFFB61300),
      ),
      child: Column(
        children: [
          // Profile Option
          _buildMenuOption(
            icon: Icons.person_outline,
            title: 'Profile',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProfilePage(),
                ),
              ).then((_) => _loadCurrentUser());
            },
          ),

          // My Favorite
          _buildMenuOption(
            icon: Icons.favorite_outline,
            title: 'My Favorite',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => FavoritesPage()),
              );
            },
          ),

          // My Orders
          _buildMenuOption(
            icon: Icons.shopping_bag_outlined,
            title: 'My Orders',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => OrderHistoryPage()),
              );
            },
          ),

          // Delivery Address
          _buildMenuOption(
            icon: Icons.location_on_outlined,
            title: 'Delivery Address',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => DeliveryAddressPage()),
              );
            },
          ),

          // Change Password
          _buildMenuOption(
            icon: Icons.lock_outline,
            title: 'Change Password',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ChangePasswordPage()),
              );
            },
          ),

          // Contact Us
          _buildMenuOption(
            icon: Icons.help_outline,
            title: 'Contact Us',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ContactUsPage()),
              );
            },
          ),

          // Helps & FAQs
          _buildMenuOption(
            icon: Icons.help_center_outlined,
            title: 'Helps & FAQs',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Help & FAQs page coming soon!')),
              );
            },
          ),

          // Log Out
          Padding(
            padding: EdgeInsets.all(24),
            child: _buildLogoutButton(),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton() {
    return ElevatedButton(
      onPressed: _showLogoutConfirmation,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFFB61300), // Red text color
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        minimumSize: Size(double.infinity, 48),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.logout, size: 20),
          SizedBox(width: 8),
          Text(
            'Log Out',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildMenuOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: Colors.white,
        size: 24,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: Colors.grey[400],
      ),
      onTap: onTap,
      //dense: true,
      //visualDensity: VisualDensity.compact,
    );
  }


  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Log Out'),
        content: Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: Colors.grey[600])),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              _logout(); // Perform logout
            },
            child: Text(
              'Log Out',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}