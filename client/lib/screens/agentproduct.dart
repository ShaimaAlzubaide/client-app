import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
// تبويب المنتجات
class ProductsTab extends StatelessWidget {
  final String agentId;
  final String clientId;

  const ProductsTab({required this.agentId, required this.clientId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      
      stream: FirebaseFirestore.instance
          .collection('products')
          .where('agent_id', isEqualTo: agentId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('حدث خطأ في تحميل المنتجات'));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final products = snapshot.data!.docs;

        if (products.isEmpty) {
          return const Center(child: Text('لا توجد منتجات حالياً'));
        }

        return Container(


          child: GridView.builder(
            
            padding: const EdgeInsets.all(8.0),
            itemCount: products.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.8,
            ),
            itemBuilder: (context, index) {
              
              final data = products[index].data() as Map<String, dynamic>;
              final image = base64Decode(data['image'] ?? '');
              final priceYER = data['price_yer'] ?? 0;
          
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailPage(
                        productData: data,
                        clientId: clientId,
                      ),
                    ),
                  );
                },
                child: Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                          child: Image.memory(image, fit: BoxFit.cover),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          "${priceYER.toStringAsFixed(0)} ريال يمني",
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

// صفحة تفاصيل المنتج
class ProductDetailPage extends StatelessWidget {
  final Map<String, dynamic> productData;
  final String clientId;

  const ProductDetailPage({required this.productData, required this.clientId});

  @override
  Widget build(BuildContext context) {
    final imageBytes = base64Decode(productData['image'] ?? '');

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 205, 237, 252),
      appBar: AppBar(title: const Text("تفاصيل المنتج",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold,fontSize: 20,fontFamily: 'Fustat'),),backgroundColor: Colors.blue[700],),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Image.memory(imageBytes, height: 200, fit: BoxFit.cover),
          const SizedBox(height: 16),
          Text("الوصف: ${productData['description'] ?? ''}",style: TextStyle(fontSize: 20,fontFamily: 'Amiri',fontWeight: FontWeight.bold),),
          Text("السعر بالدولار: ${productData['price_usd']}",style: TextStyle(fontSize: 20,fontFamily: 'Amiri',fontWeight: FontWeight.bold)),
          Text("السعر بالريال السعودي: ${productData['price_sar']}",style: TextStyle(fontSize: 20,fontFamily: 'Amiri',fontWeight: FontWeight.bold)),
          Text("السعر بالريال اليمني: ${productData['price_yer']}",style: TextStyle(fontSize: 20,fontFamily: 'Amiri',fontWeight: FontWeight.bold,color: Colors.red)),
          Text("المتجر: ${productData['store'] ?? ''}",style: TextStyle(fontSize: 20,fontFamily: 'Amiri',fontWeight: FontWeight.bold)),
          Text("النوع: ${productData['type'] ?? ''}",style: TextStyle(fontSize: 20,fontFamily: 'Amiri',fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[700]),
            onPressed: () async {
              try {
                await FirebaseFirestore.instance.collection('orders').add({
                  'client_id': clientId,
                  'product': productData,
                  'created_at': Timestamp.now(),
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم إضافة المنتج إلى قائمة الطلب')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('حدث خطأ: $e')),
                );
              }
            },
            icon: const Icon(Icons.add_shopping_cart,color: Colors.white,size: 30,),
            label: const Text("إضافة إلى قائمة الطلب",style: TextStyle(color: Colors.white,fontSize: 20,fontFamily: 'Amiri',fontWeight: FontWeight.bold),),
          )
        ],
      ),
    );
  }
}