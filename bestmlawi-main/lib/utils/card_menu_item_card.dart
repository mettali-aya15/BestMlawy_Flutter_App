import 'package:bestmlawi/func/function.dart';
import 'package:bestmlawi/global_var.dart';
import 'package:bestmlawi/models/cart_line_item_model.dart';
import 'package:bestmlawi/models/menu_item.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';


class CartMenuItemCard extends StatefulWidget {
  final CartLineItem cartLineItem;
  VoidCallback increaseCartItemQuantity;
  VoidCallback decreaseCartItemQuantity;
  final void Function(double subtotal) onSubtotalChanged;

  CartMenuItemCard({
    super.key,
    required this.cartLineItem,
    required this.increaseCartItemQuantity,
    required this.decreaseCartItemQuantity,
    required this.onSubtotalChanged,

  });

  @override
  State<CartMenuItemCard> createState() => _CartMenuItemCardState();
}

class _CartMenuItemCardState extends State<CartMenuItemCard> {
  FirebaseFirestore? db;
  MenuItem? menuItem;

  bool _isLoading = true;





  @override
  void initState() {
    super.initState();
    db = FirebaseFirestore.instance;
    loadMenuItem();

  }

  @override
  Widget build(BuildContext context) {

    if (_isLoading) {
      return Card(
        child: SizedBox(
          height: 120,
          child: Center(child: CircularProgressIndicator(color: brandColor)),
        ),
      );
    }
    return Card(
      child: Row(
        children: [
          SizedBox(
            width: 120,
            height: 120,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
              ),
              child:  Stack(
                children: [
                  Center(
                    child: menuItem?.imageUrl != null ?
                    ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: CustomFunction.base64ToImageMemory(menuItem!.imageUrl!,
                            width: 110,
                            height: 110,
                            fit: BoxFit.cover
                        )) :
                    Icon(Icons.fastfood, color: Colors.grey[400], size: 40),
                  ),
                ],
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  menuItem!.name,
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: textPrimeryColor
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  spacing: 16,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      spacing: 1,
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              widget.decreaseCartItemQuantity();
                              final newSubtotal = menuItem!.price * (widget.cartLineItem.quantity - 1);
                              print("newSubtotal: $newSubtotal");
                              widget.onSubtotalChanged(newSubtotal);
                            });
                          },
                          child: Container(
                            height: 30,
                            width: 30,
                            decoration: BoxDecoration(
                              color: brandColor,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.remove,
                              size: 16,
                              color: textInverseColor,
                            ),
                          ),
                        ),
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: borderColor),
                          ),
                          child: Center(
                            child: Text(
                              widget.cartLineItem.quantity.toString(),
                              style: TextStyle(
                                fontWeight: FontWeight.w400,
                                color: textPrimeryColor,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              widget.increaseCartItemQuantity();
                              final newSubtotal = menuItem!.price * (widget.cartLineItem.quantity + 1);
                              print("newSubtotal: $newSubtotal");
                              widget.onSubtotalChanged(newSubtotal);
                            });
                          },
                          child: Container(
                            height: 30,
                            width: 30,
                            decoration: BoxDecoration(
                              color: brandColor,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.add,
                              size: 16,
                              color: textInverseColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Text(
                          "${menuItem!.price.toStringAsFixed(3)}DT",
                          style: TextStyle(
                              color: textSecondaryColor,
                              fontSize: 15
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              )
            ],
          )
        ],
      ),
    );
  }

  void loadMenuItem() {
    db?.collection("menu_items").doc(widget.cartLineItem.menuItemId)
      .get()
      .then(
        (DocumentSnapshot doc) {
          menuItem = MenuItem.fromFirestore(doc);
          final subtotal = menuItem!.price * widget.cartLineItem.quantity;
          widget.onSubtotalChanged(subtotal);
          setState(() {
            _isLoading = false;
          });
      }
    );
  }
}
