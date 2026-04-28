import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OrdersPage extends StatefulWidget {
  final String clientId;
  final String agentId;

  const OrdersPage({
    required this.clientId,
    required this.agentId,
  });

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  Map<String, int> quantities = {};
  String? selectedStore;
  List<String> agentStores = [];

  double calculateTotal(List<QueryDocumentSnapshot> orders) {
    double total = 0.0;
    for (var order in orders) {
      final orderId = order.id;
      final product = order.data() is Map<String, dynamic> && (order.data() as Map<String, dynamic>).containsKey('product')
          ? Map<String, dynamic>.from(order['product'])
          : {};
      final priceYER = (product['price_yer'] ?? 0).toDouble();
      final quantity = quantities[orderId] ?? 1;
      total += priceYER * quantity;
    }
    return total;
  }

  Future<void> deleteOrder(String orderId) async {
    try {
      await FirebaseFirestore.instance.collection('orders').doc(orderId).delete();
      setState(() {
        quantities.remove(orderId);
      });
      _showMessage('تم حذف الطلب بنجاح', success: true);
    } catch (e) {
      _showMessage('حدث خطأ أثناء حذف الطلب: $e');
    }
  }

  Future<List<String>> getAgentStores() async {
    final doc = await FirebaseFirestore.instance.collection('agents').doc(widget.agentId).get();
    if (doc.exists && doc.data()!.containsKey('stores')) {
      List<dynamic> stores = doc['stores'];
      return List<String>.from(stores);
    }
    return [];
  }

  void _showStoreSelectionDialog(List<QueryDocumentSnapshot> orders) async {
    agentStores = await getAgentStores();

    if (agentStores.isEmpty) {
      _showMessage('لا توجد متاجر مسجلة لهذا المندوب');
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('اختر المتجر'),
          content: DropdownButtonFormField<String>(
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'اسم المتجر'),
            items: agentStores
                .map((store) => DropdownMenuItem(value: store, child: Text(store)))
                .toList(),
            onChanged: (value) => selectedStore = value,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                if (selectedStore == null || selectedStore!.isEmpty) {
                  _showMessage('يرجى اختيار المتجر');
                  return;
                }
                Navigator.pop(context);
                submitOrders(orders, selectedStore!);
              },
              child: const Text('إرسال'),
            ),
          ],
        );
      },
    );
  }

  Future<void> submitOrders(List<QueryDocumentSnapshot> orders, String storeName) async {
    if (orders.isEmpty) {
      _showMessage('لا توجد طلبات لإرسالها');
      return;
    }

    try {
      final clientSnapshot = await FirebaseFirestore.instance
          .collection('clients')
          .doc(widget.clientId)
          .get();

      if (!clientSnapshot.exists) {
        _showMessage('العميل غير موجود');
        return;
      }

      final clientData = clientSnapshot.data()!;
      double total = 0.0;

      final orderClientRef = await FirebaseFirestore.instance.collection('order_clients').add({
        'client_id': widget.clientId,
        'agent_id': widget.agentId,
        'client_name': clientData['name'],
        'client_email': clientData['email'],
        'client_phone': clientData['phone'],
        'client_location': clientData['location'],
        'store_name': storeName,
        'status': 'في الانتظار',
        'timestamp': FieldValue.serverTimestamp(),
      });

      for (var order in orders) {
        final orderId = order.id;
        final product = order.data() is Map<String, dynamic> && (order.data() as Map<String, dynamic>).containsKey('product')
            ? Map<String, dynamic>.from(order['product'])
            : {};
        final priceYER = (product['price_yer'] ?? 0).toDouble();
        final quantity = quantities[orderId] ?? 1;

        total += priceYER * quantity;

        await orderClientRef.collection('orders').add({
          'product': product,
          'quantity': quantity,
          'price_yer_total': priceYER * quantity,
        });
      }

      await orderClientRef.update({
        'total_price_yer': total,
      });

      setState(() {
        quantities.clear();
      });

      _showMessage('تم إرسال الطلبات بنجاح', success: true);
    } catch (e) {
      _showMessage('حدث خطأ أثناء الإرسال: $e');
    }
  }

  void _showMessage(String message, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text(
            'يجب تسجيل الدخول للوصول إلى هذه الصفحة',
            style: TextStyle(fontSize: 16, fontFamily: 'Amiri'),
          ),
        ),
      );
    }

    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('client_id', isEqualTo: widget.clientId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('حدث خطأ في تحميل الطلبات'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final orders = snapshot.data!.docs;
          final total = calculateTotal(orders);

          if (orders.isEmpty) {
            return const Center(child: Text('لا توجد طلبات حالياً'));
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    final product = order.data() is Map<String, dynamic> && (order.data() as Map<String, dynamic>).containsKey('product')
                        ? Map<String, dynamic>.from(order['product'])
                        : {};
                    final imageBytes = product['image'] != null ? base64Decode(product['image']) : null;
                    final priceYER = (product['price_yer'] ?? 0).toDouble();
                    final orderId = order.id;
                    final quantity = quantities[orderId] ?? 1;

                    return Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(8),
                        leading: imageBytes != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.memory(imageBytes, width: 60, height: 60, fit: BoxFit.cover),
                              )
                            : const Icon(Icons.image_not_supported),
                        title: Text('${priceYER.toStringAsFixed(0)} ريال يمني'),
                        subtitle: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () {
                                if (quantity > 1) {
                                  setState(() => quantities[orderId] = quantity - 1);
                                }
                              },
                            ),
                            SizedBox(
                              width: 30,
                              child: Text(
                                quantity.toString(),
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () {
                                setState(() => quantities[orderId] = quantity + 1);
                              },
                            ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => deleteOrder(orderId),
                            ),
                            IconButton(
                              icon: const Icon(Icons.info_outline),
                              onPressed: () => showDialog(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: const Text('تفاصيل الطلب'),
                                  content: SingleChildScrollView(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        if (imageBytes != null)
                                          Center(
                                            child: Image.memory(
                                              imageBytes,
                                              width: 100,
                                              height: 100,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        const SizedBox(height: 10),
                                        Text('الوصف: ${product['description'] ?? 'غير متوفر'}'),
                                        Text('المتجر: ${product['store'] ?? 'غير متوفر'}'),
                                        Text('النوع: ${product['type'] ?? 'غير متوفر'}'),
                                        Text('السعر بالدولار: ${product['price_usd']?.toStringAsFixed(2) ?? '0'}'),
                                        Text('السعر بالريال السعودي: ${product['price_sar']?.toStringAsFixed(2) ?? '0'}'),
                                        Text('السعر بالريال اليمني: ${product['price_yer']?.toStringAsFixed(0) ?? '0'}'),
                                      ],
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      child: const Text('إغلاق'),
                                      onPressed: () => Navigator.pop(context),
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
                ),
              ),
              Container(
                color: Colors.blue[700],
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'الإجمالي: ${total.toStringAsFixed(0)} ريال يمني',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Amiri',
                        color: Colors.white,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _showStoreSelectionDialog(orders),
                      icon: const Icon(Icons.send, color: Colors.black),
                      label: const Text(
                        'إرسال',
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 15,
                          color: Colors.black,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[100],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
