
import 'package:bestmlawi/func/function.dart';
import 'package:bestmlawi/global_var.dart';
import 'package:flutter/material.dart';

class FoodItemCardUpdated extends StatelessWidget {
  final double rating;
  final String name;
  final double price;
  final String? image;
   FoodItemCardUpdated({super.key, required this.rating, required this.name, required this.price, this.image});


  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 120,

            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
            ),
            child: Stack(
              children: [
                Center(
                  child:
                  image != null ?
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: CustomFunction.base64ToImageMemory(image!, width: double.infinity,
                    height: 120,
                    fit: BoxFit.cover
                  )) :
                  Icon(Icons.fastfood, color: Colors.grey[400], size: 40),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: brandColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.star, color: Colors.white, size: 12),
                        SizedBox(width: 2),
                        Text(
                          rating.toString(),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Food Details
          Padding(
            padding: EdgeInsets.all(8),
            child: Column(

              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),
                Text(
                  '$price DT',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: brandColor,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
