import 'package:bestmlawi/global_var.dart';
import 'package:bestmlawi/pages/cart_content_page.dart';
import 'package:bestmlawi/pages/explore_content_page.dart';
import 'package:bestmlawi/pages/home_content_page.dart';
import 'package:bestmlawi/pages/profile_page.dart';
import 'package:bestmlawi/pages/test_page.dart';
import 'package:bestmlawi/widgets/app_drawer.dart';
import 'package:flutter/material.dart';
import '../widgets/bottom_navigation.dart';


class HomePage extends StatefulWidget {
  final int page;

  const HomePage({super.key, this.page = 0});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late int _currentIndex = widget.page;



  List<Widget> pages = [
    HomeContentPage(),
    ExploreContentPage(),
    CartContentPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      endDrawer: AppDrawer(),
      drawerEnableOpenDragGesture: true,
      drawerEdgeDragWidth: 48.0,
      backgroundColor: Colors.white,
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigation(
        currentIndex: _currentIndex,
        onTabChange: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
      floatingActionButton: _currentIndex < 2 ? FloatingActionButton(
        backgroundColor:brandColor ,
        elevation: 0,
        foregroundColor: textInverseColor,

        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => ChatPage(title: "Chat")));
        },
        child: const Icon(Icons.psychology),
      ) : null,
    );
  }
}

