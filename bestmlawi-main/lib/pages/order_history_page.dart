import 'package:bestmlawi/global_var.dart';
import 'package:bestmlawi/models/menu_item.dart';
import 'package:bestmlawi/models/order_model.dart';
import 'package:bestmlawi/utils/order_detail_bottom_sheet.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class OrderHistoryPage extends StatefulWidget {
  const OrderHistoryPage({super.key});

  @override
  State<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage> {
  List<Order> orders = [];
  Map<String, List<OrderItem>> orderItemsMap = {}; // orderId → list of items
  bool _isLoading = true;
  Map<String, MenuItem> menuItems = {}; // menuItemId → MenuItem

  @override
  void initState() {
    super.initState();
    loadOrders();
    loadMenuItems();
  }

  Future<void> loadOrders() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    try {
      // Load orders
      print(user.uid);
      final ordersSnapshot = await FirebaseFirestore.instance
          .collection("orders")
          .where("user_id", isEqualTo: user.uid)
          .orderBy("orderDate", descending: true)
          .get();

      final List<Order> loadedOrders = [];
      for (final doc in ordersSnapshot.docs) {
        loadedOrders.add(Order.fromFirestore(doc));
      }

      // Load order items
      final Map<String, List<OrderItem>> itemsMap = {};
      for (final order in loadedOrders) {
        final itemsSnapshot = await FirebaseFirestore.instance
            .collection("order_line_items")
            .where("orderId", isEqualTo: order.id)
            .get();

        final List<OrderItem> items = [];
        for (final itemDoc in itemsSnapshot.docs) {
          items.add(OrderItem.fromFirestore(itemDoc));
        }
        itemsMap[order?.id ?? ""] = items;
      }
      print(orders);
      setState(() {
        orders = loadedOrders;
        orderItemsMap = itemsMap;
        _isLoading = false;
      });

    } catch (e) {
      print("Error loading orders: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> loadMenuItems() async {
    try {
      final itemsSnapshot = await FirebaseFirestore.instance
          .collection("menu_items")
          .get();

      final Map<String, MenuItem> loadedItems = {};
      for (final doc in itemsSnapshot.docs) {
        loadedItems[doc.id] = MenuItem.fromFirestore(doc);
      }
      setState(() {
        menuItems = loadedItems;

      });

    } catch (e) {
      print("Error loading menu items: $e");
    }

  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (orders.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            "Order History",
            style: TextStyle(
              color: textInverseColor,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
          backgroundColor: brandColor,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.history, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              const Text("No orders yet", style: TextStyle(fontSize: 18)),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Order History",
          style: TextStyle(
            color: textInverseColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: brandColor,
      ),
      body: ListView.builder(
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final order = orders[index];
          final items = orderItemsMap[order.id] ?? [];

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8 , vertical: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.8,
                          minHeight: MediaQuery.of(context).size.height * 0.8,
                        ),
                        showDragHandle: true,
                        backgroundColor: Colors.white,
                        builder: (context) => OrderDetailBottomSheet(
                          order: order,
                          orderItems: items,
                          menuItems: menuItems,
                        ),
                      );
                    },
                    child: Container(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(

                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Address: \n${order.address}",
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "Date: ${order.orderDate.toLocal().toString().split(' ')[0]}",
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                "Order Code: \n#${order.id}",
                                style: const TextStyle(color: Colors.red),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Total: \$${_calculateTotal(items).toStringAsFixed(2)}",
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 1, thickness: 1),
                  ...items.map((item) {
                    return ListTile(
                      title: Text(menuItems[item.menuItemId]?.name ?? "loading..."),
                      subtitle: Text("Quantity: ${item.quantity}"),
                      trailing: Text("SubTotal: \$${_calculateSubtotal(item).toStringAsFixed(2)}"),
                    );
                  }).toList(),
                  const SizedBox(height: 4),
                  ?order.status != "Annulé" ? Row(
                    children: [
                      ?order.status == "En cours" ? Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            cancelOrder(order.id!);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Order canceled")),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey[300],
                            foregroundColor: Colors.black,
                          ),
                          child: const Text("Cancel"),
                        ),
                      ): null ,
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            reorder(orderItemsMap[order.id] ?? []);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: brandColor,
                            foregroundColor: textInverseColor,
                          ),
                          child: const Text("Reorder"),
                        ),
                      ),
                    ],
                  ) : null,
                  const SizedBox(height: 4),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  double _calculateTotal(List<OrderItem> items) {
    return items.fold(0.0, (sum, item) => sum + (item.quantity * 10.0));
  }

  double _calculateSubtotal(OrderItem item) {
    return item.quantity * 10.0;
  }

  void cancelOrder(String id) {
    FirebaseFirestore.instance.collection("orders").doc(id).update({
      "status": "Annulé",
    });
  }

  void reorder(List<OrderItem> orderItems) {
    for (var orderItem in orderItems) {
      FirebaseFirestore.instance.collection("cart_line_items").add({
        "menuItemId": orderItem.menuItemId,
        "quantity": orderItem.quantity,
        "userId" : FirebaseAuth.instance.currentUser!.uid,
      }).then((value) {
        Navigator.pop(context);
        Navigator.pushNamed(context, "/cart");
      });
    }
  }
}