import 'package:bestmlawi/global_var.dart';
import 'package:bestmlawi/models/menu_item.dart';
import 'package:bestmlawi/utils/food_details_sheet.dart';
import 'package:bestmlawi/utils/food_item_card.dart';
import 'package:bestmlawi/utils/input.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ExploreContentPage extends StatefulWidget {
  const ExploreContentPage({super.key});

  @override
  State<ExploreContentPage> createState() => _ExploreContentPageState();
}

class _ExploreContentPageState extends State<ExploreContentPage> {
  TextEditingController searchController = TextEditingController();

  FirebaseFirestore? db;
  late List<MenuItem> items = [];
  late List<MenuItem> filteredItems = [];

  @override
  void initState() {
    super.initState();
    db = FirebaseFirestore.instance;
    fetchMenuItems();

  }

  @override
  Widget build(BuildContext context) {
    return (items.isEmpty)? Center(child: CircularProgressIndicator(),): SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: 50, left: 32, bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Explore",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: brandColor,
                    ),
                  ),

                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
              child: Row(
                children: [
                  Flexible(child: Input(controller: searchController, label: "Search" , hasIcon: true, icon: Icons.search)),
                  SizedBox(width: 8.0),
                  IconButton(
                      onPressed: filter,
                      style: IconButton.styleFrom(
                          padding: EdgeInsets.all(10.0),
                          backgroundColor: brandColor,

                          shape: ContinuousRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          )
                      ),
                      icon: Icon(
                          Icons.search_rounded,
                          color: textInverseColor,
                          size: 24
                      )
                  )
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: GridView.builder(
                padding: EdgeInsets.symmetric(vertical: 12.0),
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 4,
                  childAspectRatio: 0.8,
                ),
                itemCount: filteredItems.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () => openFoodDetailsSheet(filteredItems[index]),
                    child: FoodItemCardUpdated(
                      rating: filteredItems[index].rating,
                      name: filteredItems[index].name,
                      price: filteredItems[index].price,
                      image: filteredItems[index].imageUrl,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );
  }



  void filter() {
    setState(() {
      filteredItems.clear();
      filteredItems.addAll(items.where((item) => item.name.toLowerCase().contains(searchController.text.toLowerCase())));
    });
  }


  void fetchMenuItems() async {
    if (db != null){
      List <MenuItem> menuItems = [];
      List <MenuItem> filteredMenuItems = [];
      await db?.collection("menu_items").get().then((event) {
        for (var doc in event.docs) {
          MenuItem item = MenuItem.fromFirestore(doc);
            menuItems.add(item);
            filteredMenuItems.add(item);
        }
      });
      setState(() {
        items = menuItems;
        filteredItems = filteredMenuItems;
      });



    }
  }

  void openFoodDetailsSheet(MenuItem item) {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
          minHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        showDragHandle: true,
        backgroundColor: Colors.white,
        builder: (context) {
          return FoodDetailsSheet(item: item);
        });
  }
}
