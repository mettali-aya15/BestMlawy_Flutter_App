import 'package:bestmlawi/func/function.dart';
import 'package:bestmlawi/global_var.dart';
import 'package:bestmlawi/models/cart_line_item_model.dart';
import 'package:bestmlawi/models/menu_item.dart';
import 'package:bestmlawi/utils/button.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';


class FoodDetailsSheet extends StatefulWidget {
  final MenuItem item;

  const FoodDetailsSheet({super.key, required this.item});

  @override
  State<FoodDetailsSheet> createState() => _FoodDetailsSheetState();
}

class _FoodDetailsSheetState extends State<FoodDetailsSheet> {
  int quantity = 1;
  late final FirebaseFirestore db;

  @override
  void initState() {
    super.initState();
    db = FirebaseFirestore.instance;
  }

  @override
  Widget build(BuildContext context) {

    return ListView(
      shrinkWrap: true,


      children: [
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[

              //image
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 50.0),
                child: AspectRatio(
                  aspectRatio: 1.2,
                  child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                      child: Stack(
                        children: [
                          Center(
                            child: widget.item.imageUrl != null ?
                            ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: CustomFunction.base64ToImageMemory(widget.item.imageUrl!,
                                    width: double.infinity,
                                    height: double.infinity,
                                    fit: BoxFit.cover
                                )) :
                            Icon(Icons.fastfood, color: Colors.grey[400], size: 40),
                          ),

                        ],
                      )
                  ),
                ),
              ),
              //simple detail
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.item.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: textPrimeryColor,
                        fontSize: 20,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${widget.item.price} DT',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: textSecondaryColor,
                            fontSize: 16,
                          ),
                        ),
                        Row(
                          children: [
                            Icon(Icons.star, color: Colors.yellow[600], size: 20),
                            Text(
                              widget.item.rating.toString(),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: textSecondaryColor,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 4.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.item.description,
                      style: TextStyle(
                        fontWeight: FontWeight.w300,
                        color: textSecondaryColor,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text("Ingredients", style:
                      TextStyle(
                        fontWeight: FontWeight.bold,
                        color: textPrimeryColor,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(widget.item.ingredients,
                      style:
                      TextStyle(
                        fontWeight: FontWeight.w500,
                        color: textSecondaryColor,
                        fontSize: 14,
                      ),
                    )
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Row(
                  children: [
                    IconButton(
                      style: IconButton.styleFrom(
                        backgroundColor: quantity == 1 ? Colors.grey[300] : brandColor,
                      ),
                      icon:Icon(
                        Icons.remove,
                        color: quantity == 1 ? textSecondaryColor : textInverseColor,
                      ),
                      onPressed: () {
                        setState(() {
                          if (quantity > 1){
                            quantity--;
                          }
                        });
                      },
                    ),
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: borderColor)
                      ),
                      child: Center(
                        child: Text(
                          quantity.toString(),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: textPrimeryColor,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      style: IconButton.styleFrom(
                        backgroundColor: brandColor,
                      ),
                      icon:Icon(
                        Icons.add,
                        color: textInverseColor,
                      ),
                      onPressed: () {
                        setState(() {
                          quantity++;
                        });
                      },
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Expanded(child: Button(label: "Add to Cart", onPressed: () => addToCart()))
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void addToCart() async{
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null){
      return;
    }

    db.collection("cart_line_items").where("userId", isEqualTo: user?.uid).where("menuItemId", isEqualTo: widget.item.id).get().then((value) {
      if (value.docs.isNotEmpty){
        CartLineItem data = CartLineItem.fromFirestore(value.docs.first);
        data.quantity += quantity;
        db.collection("cart_line_items").doc(value.docs.first.id).update(data.toMap());
        return;
      }
      else{
        CartLineItem data = CartLineItem(
          id: "",
          menuItemId: widget.item.id,
          quantity: quantity,
          userId: user?.uid ?? "",
        );

        db.collection("cart_line_items").add(data.toMap());
      }
    });





    Navigator.pop(context);
  }
}


