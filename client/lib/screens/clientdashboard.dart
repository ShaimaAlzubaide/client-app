import 'package:client/screens/Clientaccount.dart';
import 'package:client/screens/agents_list.dart';
import 'package:client/screens/booking_agent.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';


class ClientDashboard extends StatefulWidget {
  @override
  _ClientDashboardState createState() => _ClientDashboardState();
}

class _ClientDashboardState extends State<ClientDashboard> {
  int _currentIndex = 0;
  late String clientId;

  @override
  void initState() {
    super.initState();
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      clientId = currentUser.uid;
    } else {
      // إذا لم يكن هناك مستخدم مسجل دخول، العودة إلى صفحة تسجيل الدخول
      Future.microtask(() {
        Navigator.of(context).pushReplacementNamed('/login'); // تأكد أن صفحة تسجيل الدخول مسجلة في routes
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (FirebaseAuth.instance.currentUser == null) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final List<Widget> _pages = [
      ClientProfilePage(),
      AgentsListPage(clientId: clientId),
      BookedAgentsPage(clientId: clientId),
    ];

    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: BottomNavigationBar(
          backgroundColor: Colors.blue[700],
          selectedItemColor: Colors.black,
          unselectedItemColor: Colors.white70,
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.account_circle),
              label: 'الحساب',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people),
              label: 'المناديب',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bookmark_added),
              label: 'الحجوزات',
            ),
          ],
        ),
      ),
    );
  }
}



