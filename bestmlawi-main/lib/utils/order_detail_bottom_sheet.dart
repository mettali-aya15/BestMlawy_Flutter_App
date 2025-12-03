import 'package:bestmlawi/func/function.dart';
import 'package:bestmlawi/global_var.dart';
import 'package:bestmlawi/models/order_model.dart';
import 'package:flutter/material.dart';
import 'package:bestmlawi/models/menu_item.dart';
import 'package:qr_flutter/qr_flutter.dart';

class OrderDetailBottomSheet extends StatelessWidget {
  final Order order;
  final List<OrderItem> orderItems;
  final Map<String, MenuItem> menuItems;

  const OrderDetailBottomSheet({
    super.key,
    required this.order,
    required this.orderItems,
    required this.menuItems,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header: Order ID + Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "#${order.id}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.red[800],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: brandColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      order.getStatus(),
                      style: TextStyle(color: textInverseColor, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // QR Code Placeholder
              Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  color: Colors.grey[100],
                ),
                child: Center(
                  child: QrImageView(
                    data: order.id ?? "",
                    version: QrVersions.auto,
                    size: 150,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Address & Date
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Address: ${order.address}", style: TextStyle(fontSize: 14)),
                  Text(
                    "Date: ${order.orderDate.toLocal().toString().split(' ')[0]}",
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ],
              ),
              const Divider(height: 32, thickness: 1),

              // Order Items List
              ...orderItems.map((item) {
                final menuItem = menuItems[item.menuItemId];
                if (menuItem == null) return const SizedBox.shrink();


                final subtotal = menuItem.price * item.quantity;

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        // Image Placeholder
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: menuItem.imageUrl != null ?
                          ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: CustomFunction.base64ToImageMemory(menuItem.imageUrl!, width: double.infinity,
                                  height: 120,
                                  fit: BoxFit.cover
                              )) :
                          Icon(Icons.fastfood, color: Colors.grey[400], size: 40),
                        ),
                        const SizedBox(width: 12),
                        // Dish Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(menuItem.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text("Quantity: ${item.quantity}"),
                            ],
                          ),
                        ),
                        // Subtotal
                        Text(
                          "${subtotal.toStringAsFixed(3)}DT",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),

              const Divider(height: 32, thickness: 1),

              // Total
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Total", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text(
                    "${_calculateTotal(orderItems, menuItems).toStringAsFixed(3)}DT",
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red),
                  ),
                ],
              ),
              const SizedBox(height: 24),


            ],
          ),
        ),
      ],
    );
  }

  double _calculateTotal(List<OrderItem> items, Map<String, MenuItem> menuItems) {
    double total = 0;
    for (final item in items) {
      final menuItem = menuItems[item.menuItemId];
      if (menuItem != null) {
        total += menuItem.price * item.quantity;
      }
    }
    return total;
  }
}