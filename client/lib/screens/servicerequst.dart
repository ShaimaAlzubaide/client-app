import 'package:client/screens/agentproduct.dart';
import 'package:client/screens/agentsoffers.dart';
import 'package:client/screens/orders.dart';
import 'package:flutter/material.dart';

class RequestServicePage extends StatelessWidget {
  final String agentId;
  final String clientId;

  const RequestServicePage({required this.agentId, required this.clientId});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.blue[700],
          bottom: const TabBar(
            labelColor: Colors.black,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            labelStyle: TextStyle(
              fontSize: 20,
              fontFamily: 'Amiri',
              fontWeight: FontWeight.bold,
            ),
            unselectedLabelStyle: TextStyle(
              fontSize: 20,
              fontFamily: 'Amiri',
            ),
            tabs: [
              Tab(
                icon: Icon(Icons.shopping_bag, color: Colors.white, size: 30),
                text: 'المنتجات',
              ),
              Tab(
                icon: Icon(Icons.discount, color: Colors.white, size: 30),
                text: 'التخفيضات',
              ),
              Tab(
                icon: Icon(Icons.list_alt, color: Colors.white, size: 30),
                text: 'الطلبات',
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ProductsTab(agentId: agentId, clientId: clientId),
            OffersPage(agentId: agentId, clientId: clientId),
            OrdersPage(agentId: agentId, clientId: clientId),
          ],
        ),
      ),
    );
  }
}
