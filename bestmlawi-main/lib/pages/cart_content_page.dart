import 'package:bestmlawi/global_var.dart';
import 'package:bestmlawi/models/cart_line_item_model.dart';
import 'package:bestmlawi/models/menu_item.dart';
import 'package:bestmlawi/models/order_model.dart';
import 'package:bestmlawi/models/user_model.dart' as UserModel;
import 'package:bestmlawi/pages/empty_food_cart.dart';
import 'package:bestmlawi/pages/qr_scanner_screen.dart';
import 'package:bestmlawi/utils/card_menu_item_card.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';



class CartContentPage extends StatefulWidget {
  const CartContentPage({super.key});

  @override
  State<CartContentPage> createState() => _CartContentPageState();
}

class _CartContentPageState extends State<CartContentPage> {
  TextEditingController searchController = TextEditingController();

  FirebaseFirestore? db;

  User? user;

  List<CartLineItem> cartItems = [];

  bool _isLoading = true;

  final Map<String, double> _subtotals = {};

  double cartTotal = 0;



  @override
  void initState() {
    super.initState();
    db = FirebaseFirestore.instance;
    user = FirebaseAuth.instance.currentUser;

    loadCartItems();


  }



  void _placeOrder() async{
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Order placed successfully!')),
    );
    DocumentSnapshot<Map<String, dynamic>>? documentSnapshot = await db?.collection("users").doc(user!.uid).get();
    UserModel.User userFireStore = UserModel.User.fromFirestore(documentSnapshot!);


    Order order = Order(
      userId: user!.uid,
      status: "En cours",
      address: "${userFireStore.city}, ${userFireStore.address}",
      orderDate: DateTime.now(),
    );
    db?.collection("orders").add(order.toMap()).then(
      (value) {
        order.id = value.id;
        for (var cartItem in cartItems) {
          OrderItem orderLineItem = OrderItem(
            orderId: order.id,
            menuItemId: cartItem.menuItemId,
            quantity: cartItem.quantity,
          );
        db?.collection("order_line_items").add(orderLineItem.toMap());
        db?.collection("cart_line_items").doc(cartItem.id).delete();
        }

      });


    Navigator.pop(context);
    Navigator.pushNamed(context, '/home');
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

    loadCartItems();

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
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (cartItems.isEmpty) {
      return const EmptyFoodCart();
    }


    return LayoutBuilder(
      builder: (context, constraints) {
        return ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 50, left: 32),
                  child: Row(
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
                ),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: cartItems.isEmpty
                        ? const Center(child: Text("Your cart is empty"))
                        : ListView.builder(
                      itemCount: cartItems.length,
                      itemBuilder: (context, index) {
                        return CartMenuItemCard(
                          cartLineItem: cartItems[index],
                          increaseCartItemQuantity: () async {
                            await db?.collection("cart_line_items")
                                .doc(cartItems[index].id)
                                .update({"quantity": cartItems[index].quantity + 1});
                            setState(() {
                              cartItems[index].increaseQuantity();
                            });
                          },
                          decreaseCartItemQuantity: () async {
                            if (cartItems[index].quantity == 1) {
                              await db?.collection("cart_line_items")
                                  .doc(cartItems[index].id)
                                  .delete();
                              setState(() {
                                cartItems.removeAt(index);
                              });
                            } else {
                              await db?.collection("cart_line_items")
                                  .doc(cartItems[index].id)
                                  .update({"quantity": cartItems[index].quantity - 1});
                              setState(() {
                                cartItems[index].decreaseQuantity();
                              });
                            }
                          },
                          onSubtotalChanged: (subtotal) {
                            setState(() {
                              _subtotals[cartItems[index].id!] = subtotal;
                              cartTotal = _subtotals.values.reduce((a, b) => a + b);
                            });

                          },
                        );
                      },
                    ),
                  ),
                ),

                Card(
                  elevation: 0,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Total", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            Text(
                              "${cartTotal.toStringAsFixed(3)} DT",
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: brandColor),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _placeOrder,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: brandColor,
                              foregroundColor: textInverseColor,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text("Place Order", style: TextStyle(fontSize: 16)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> loadCartItems() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection("cart_line_items")
          .where("userId", isEqualTo: user.uid)
          .get();

      final List<CartLineItem> items = [];
      for (final doc in querySnapshot.docs) {
        items.add(CartLineItem.fromFirestore(doc));
      }

      setState(() {
        cartItems = items;
        _isLoading = false;
      });

    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print("Error loading cart: $e");
    }
  }

}
