import 'package:bestmlawi/global_var.dart';
import 'package:bestmlawi/models/cart_line_item_model.dart';
import 'package:bestmlawi/models/menu_item.dart';
import 'package:bestmlawi/pages/qr_scanner_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';


class EmptyFoodCart extends StatefulWidget {
  const EmptyFoodCart({super.key});

  @override
  State<EmptyFoodCart> createState() => _EmptyFoodCartState();
}

class _EmptyFoodCartState extends State<EmptyFoodCart> {
  FirebaseFirestore? db;

  @override
  void initState() {
    super.initState();
    db = FirebaseFirestore.instance;
  }


  void scanQrCode() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const QrScannerPage()),
    );
    if (result != null && result is String) {
      String code = result;
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        return;
      }

      code = cleanCode(code);

      final menuDoc = await db!.collection("menu_items").doc(code).get();

      if (!menuDoc.exists) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Invalid QR code")),
        );
        return;
      }

      final menuItem = MenuItem.fromFirestore(menuDoc);

      final cartQuery = await db!
          .collection("cart_line_items")
          .where("menuItemId", isEqualTo: menuItem.id)
          .where("userId", isEqualTo: user.uid)
          .get();

      if (cartQuery.docs.isEmpty) {
        final newCartItem = CartLineItem(
          id: '',
          userId: user.uid,
          menuItemId: menuItem.id,
          quantity: 1,
        );
        await db!.collection("cart_line_items").add(newCartItem.toMap());
      } else {
        final existingDoc = cartQuery.docs.first;
        final existingQty = (existingDoc.get('quantity') as num?)?.toInt() ?? 0;
        final newQty = existingQty + 1;

        await db!
            .collection("cart_line_items")
            .doc(existingDoc.id)
            .update({'quantity': newQty});
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Item added to cart!")),
      );
    }

    Navigator.pop(context);
    Navigator.pushNamed(context, '/cart');

  }


  String cleanCode(String code) {
    return code
        .trim()
        .replaceAll("\n", "")
        .replaceAll("\r", "")
        .replaceAll(" ", "")
        .replaceAll("\uFEFF", "");
  }


  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 50, left: 32, bottom: 8),
                child: Column(

                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "My Cart",
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: brandColor,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: IconButton(onPressed: scanQrCode, icon: Icon(Icons.add, color: brandColor,)),
                        )
                      ],
                    ),

                  ],
                ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: constraints.maxWidth,
                  minHeight: constraints.maxHeight - 150,
                ),
                child: Center(
                    child: Column(

                      spacing: 12,
                      children: [
                        Icon(
                          Icons.shopping_cart,
                          color: brandColor,
                          size: 200,
                        ),
                        Text(
                          "Cart is empty",
                          style: TextStyle(
                              color: textSecondaryColor,
                              fontSize: 26,
                              fontWeight: FontWeight.bold
                          ),
                        ),
                        SizedBox(
                          width: 270,
                          child: Text(
                            "Good food is always cooking! Go ahead order some yummy items from the menu.",
                            style: TextStyle(
                              color: textSecondaryColor,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        )
                      ],
                    )
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
