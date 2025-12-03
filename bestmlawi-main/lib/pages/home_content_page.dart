import 'package:bestmlawi/global_var.dart';
import 'package:bestmlawi/models/menu_item.dart';
import 'package:bestmlawi/utils/food_details_sheet.dart';
import 'package:bestmlawi/utils/food_item_card.dart';
import 'package:bestmlawi/utils/home_slider_item.dart';
import 'package:bestmlawi/widgets/promo_banner.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';


class HomeContentPage extends StatefulWidget {
  const HomeContentPage({super.key});

  @override
  State<HomeContentPage> createState() => _HomeContentPageState();
}

class _HomeContentPageState extends State<HomeContentPage> {
  FirebaseFirestore? db;

  @override
  void initState() {
    super.initState();
    db = FirebaseFirestore.instance;
    fetchMenuItems();

  }

  final List<MenuItem> items = [];

  final List<MenuItem> recommendedItems = [

  ];

  final List<MenuItem> popularItems = [

  ];

  @override
  Widget build(BuildContext context) {
    return  (items.isEmpty)? Center(child: CircularProgressIndicator(),):
      SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: 50.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(left: 32.0),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'BestMlawi',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: brandColor,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Order your favorite food!',
                            style: TextStyle(
                              fontSize: 16,
                              color: textSecondaryColor,
                            ),
                          ),
                        ]
                    ),
                  ),
                  PromoBanner(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recommended',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () => onViewAllClicked(),
                          child: Text(
                            'View All',
                            style: TextStyle(
                              color: brandColor,
                            ),
                          ),

                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 200,
                    child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        shrinkWrap: true,
                        itemCount: recommendedItems.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: EdgeInsets.all(8.0),
                            child: GestureDetector(
                                onTap: () => openFoodDetailsSheet(recommendedItems[index]),
                                child: HomeSliderItem(
                                    label: recommendedItems[index].name,
                                    price: recommendedItems[index].price,
                                    rating: recommendedItems[index].rating,
                                    image: recommendedItems[index].imageUrl
                                )
                            ),
                          );
                        }
                    ),
                  )
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal:16.0),
              child: Column(

                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      'Popular Now',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  GridView.builder(
                    padding: EdgeInsets.symmetric(vertical: 12.0),
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 4,
                      childAspectRatio: 0.8,
                    ),
                    itemCount: popularItems.length,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () => openFoodDetailsSheet(popularItems[index]),
                        child: FoodItemCardUpdated(
                          rating: popularItems[index].rating,
                          name: popularItems[index].name,
                          price: popularItems[index].price,
                          image: popularItems[index].imageUrl,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      );
  }

  void onViewAllClicked() {
    Navigator.pop(context);
    Navigator.pushNamed(context, "/explore");

  }

  void fetchMenuItems() async {
    if (db != null){
      await db?.collection("menu_items").get().then((event) {
        for (var doc in event.docs) {
          MenuItem item = MenuItem.fromFirestore(doc);
          items.add(item);

        }
      });

      setState(() {
        recommendedItems.addAll(items.getRange(0, 3));
        popularItems.addAll(items.getRange(2, 6));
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
