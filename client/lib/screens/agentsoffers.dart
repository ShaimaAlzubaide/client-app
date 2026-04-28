import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OffersPage extends StatelessWidget {
  final String agentId;
  final String clientId;

  const OffersPage({super.key, required this.agentId, required this.clientId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 205, 237, 252),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('aggentoffers')
            .where('agent_id', isEqualTo: agentId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text('حدث خطأ'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final offers = snapshot.data!.docs;

          return GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 1,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 0.8,
            ),
            itemCount: offers.length,
            itemBuilder: (context, index) {
              final offer = offers[index];
              final imageBase64 = offer['image'];
              final imageBytes = base64Decode(imageBase64);

              return Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: Column(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                        child: Image.memory(
                          imageBytes,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          height: 30,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: [
                          Text('النوع: ${offer['type']}'),
                          Text('المتجر: ${offer['store']}'),
                          Text('السعر: ${offer['price']}'),
                          Text('🔥نسبة الخصم: ${offer['discount_percent']}%', style: TextStyle(color: Colors.red)),
                          Text('متوفر: ${offer['available_qty']}'),
                          Text('المتبقي: ${offer['remaining_qty']}'),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[700]),
                            onPressed: () async {
                              try {
                                await FirebaseFirestore.instance.collection('orders').add({
                                  'image': imageBase64,
                                  'store': offer['store'],
                                  'client_id': clientId,
                                  'agent_id': agentId,
                                  'timestamp': FieldValue.serverTimestamp(),
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('تمت إضافة العرض إلى قائمة الطلب بنجاح')),
                                );
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('فشل في الإضافة: $e')),
                                );
                              }
                            },
                            icon: const Icon(Icons.add_shopping_cart, color: Colors.white),
                            label: const Text("إضافة إلى قائمة الطلب", style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}


