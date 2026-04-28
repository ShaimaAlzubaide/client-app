import 'package:client/screens/client_login.dart';
import 'package:client/screens/clientdashboard.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Firstpages extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Welcome App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: OnboardingPage(),
      routes: {
        '/loginpage': (context) => LoginPage(),
        '/dashboard': (context) => ClientDashboard()
      },
    );
  }
}

class OnboardingPage extends StatefulWidget {
  @override
  _OnboardingPageState createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final locationController = TextEditingController();

  void _goToNextPage() {
    _pageController.animateToPage(1, duration: Duration(milliseconds: 500), curve: Curves.easeInOut);
  }

  void gotoclientlogin() {
    Navigator.pushNamed(context, '/loginpage');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.center),
        backgroundColor: Colors.red,
      ),
    );
  }

  bool _validateFields() {
    if (nameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty ||
        locationController.text.trim().isEmpty) {
      _showMessage("يرجى تعبئة جميع الحقول");
      return false;
    }

    final email = emailController.text.trim();
    final emailRegex = RegExp(r"^[\w\.-]+@[\w\.-]+\.\w+$");
    if (!emailRegex.hasMatch(email)) {
      _showMessage("صيغة البريد الإلكتروني غير صحيحة");
      return false;
    }

    if (passwordController.text.length < 6) {
      _showMessage("كلمة السر يجب أن تكون 6 أحرف على الأقل");
      return false;
    }

    return true;
  }

  Future<void> registerClient() async {
    if (!_validateFields()) return;

    try {
      final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      final uid = credential.user!.uid;

      await FirebaseFirestore.instance.collection('clients').doc(uid).set({
        'name': nameController.text.trim(),
        'email': emailController.text.trim(),
        'phone': phoneController.text.trim(),
        'location': locationController.text.trim(),
        'uid': uid,
      });

      Navigator.pushReplacementNamed(context,'/dashboard');
    } catch (e) {
      _showMessage("حدث خطأ أثناء التسجيل: ${e.toString()}");
    }
  }

  List<Widget> _buildPageIndicator(int pageCount) {
    return List<Widget>.generate(pageCount, (index) {
      return AnimatedContainer(
        duration: Duration(milliseconds: 300),
        margin: EdgeInsets.symmetric(horizontal: 5),
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: _currentPage == index ? Colors.black : Colors.white,
          shape: BoxShape.circle,
        ),
      );
    });
  }

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      int next = _pageController.page!.round();
      if (_currentPage != next) {
        setState(() {
          _currentPage = next;
        });
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[700],
      body: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: NeverScrollableScrollPhysics(),
              children: [
                // الصفحة الأولى
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Container(
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset('assets/images/client2.png'),
                          Text('تطبيق خدمة العملاء', style: TextStyle(fontSize: 30,fontFamily: 'Fustat')),
                          Text('للتواصل مع العملاء بشكل أسرع وبسيط', style: TextStyle(fontSize: 15,fontFamily: 'Amiri')),
                          SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: _goToNextPage,
                            child: Text('انشاء حساب', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold,fontFamily: 'Amiri')),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[700]),
                          ),
                          ElevatedButton(
                            onPressed: gotoclientlogin,
                            child: Text('تسجيل دخول', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold,fontFamily: 'Amiri')),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[700]),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // الصفحة الثانية - انشاء حساب
                Center(
                  child: SingleChildScrollView(
                    child: Container(
                      margin: EdgeInsets.all(16),
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                      child: Column(
                        children: [
                          Image.asset('assets/images/client regi.webp', height: 150),
                          SizedBox(height: 8),
                          Text("تسجيل العميل", style: TextStyle(fontSize: 24,fontFamily: 'Fustat')),
                          SizedBox(height: 8),
                          TextField(
                            controller: nameController,
                            decoration: InputDecoration(
                              labelText: "اسم العميل",
                              prefixIcon: Icon(Icons.person),
                              border: OutlineInputBorder(),
                            ),
                          ),
                          SizedBox(height: 8),
                          TextField(
                            controller: emailController,
                            decoration: InputDecoration(
                              labelText: "البريد الإلكتروني",
                              prefixIcon: Icon(Icons.email),
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.emailAddress,
                          ),
                          SizedBox(height: 8),
                          TextField(
                            controller: phoneController,
                            decoration: InputDecoration(
                              labelText: "رقم الهاتف",
                              prefixIcon: Icon(Icons.phone),
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.phone,
                          ),
                          SizedBox(height: 8),
                          TextField(
                            controller: passwordController,
                            decoration: InputDecoration(
                              labelText: "كلمة السر",
                              prefixIcon: Icon(Icons.lock),
                              border: OutlineInputBorder(),
                            ),
                            obscureText: true,
                          ),
                          SizedBox(height: 8),
                          TextField(
                            controller: locationController,
                            decoration: InputDecoration(
                              labelText: "الموقع (المحافظة، المدينة، الحي)",
                              prefixIcon: Icon(Icons.location_on),
                              border: OutlineInputBorder(),
                            ),
                          ),
                          SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: registerClient,
                            child: Text("تسجيل",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold,fontSize: 20,fontFamily: 'Fustat'),),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[700]),  ),
                          TextButton(
                            onPressed: gotoclientlogin,
                            child: Text("لدي حساب؟ تسجيل دخول", style: TextStyle(color: Colors.blue,fontFamily: 'Fustat')),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: _buildPageIndicator(2),
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }
}
