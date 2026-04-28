import 'dart:convert';
import 'package:client/screens/servicerequst.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// صفحة قائمة المناديب مع مربع بحث فوري
class AgentsListPage extends StatefulWidget {
  final String clientId;

  const AgentsListPage({Key? key, required this.clientId}) : super(key: key);

  @override
  State<AgentsListPage> createState() => _AgentsListPageState();
}

class _AgentsListPageState extends State<AgentsListPage> {
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     /* appBar: AppBar(
        backgroundColor: Colors.blue[700],
        title: const Text(
          'قائمة المناديب',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Fustat',
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),*/
      body: Column(
        children: [
          // مربع البحث
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
              decoration: InputDecoration(
                labelText: 'ابحث باسم المندوب...',
                labelStyle: const TextStyle(fontFamily: 'Amiri'),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            searchQuery = '';
                          });
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.blue[50],
              ),
            ),
          ),

          // قائمة المناديب
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('agents').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      'لا يوجد مناديب حاليًا',
                      style: TextStyle(fontFamily: 'Amiri', fontSize: 18),
                    ),
                  );
                }

                var agents = snapshot.data!.docs;

                // تصفية حسب الاسم العام عند الكتابة
                var filteredAgents = agents.where((doc) {
                  var data = doc.data() as Map<String, dynamic>;
                  var name = data['public_name']?.toString().toLowerCase() ?? '';
                  return name.contains(searchQuery.toLowerCase());
                }).toList();

                if (filteredAgents.isEmpty) {
                  return const Center(
                    child: Text(
                      'لا يوجد نتائج مطابقة',
                      style: TextStyle(fontFamily: 'Amiri', fontSize: 18),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: filteredAgents.length,
                  itemBuilder: (context, index) {
                    var doc = filteredAgents[index];
                    var agent = doc.data() as Map<String, dynamic>;
                    agent['id'] = doc.id;

                    var imageBytes = base64Decode(agent['image'] ?? '');

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage: MemoryImage(imageBytes),
                      ),
                      title: Text(agent['public_name'] ?? '',
                          style: const TextStyle(fontFamily: 'Amiri')),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AgentDetailPage(
                              agentData: agent,
                              clientId: widget.clientId,
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}



/// صفحة تفاصيل المندوب


class AgentDetailPage extends StatelessWidget {
  final Map<String, dynamic> agentData;
  final String clientId;

  const AgentDetailPage({required this.agentData, required this.clientId});

  @override
  Widget build(BuildContext context) {
    var imageBytes = base64Decode(agentData['image'] ?? '');

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 205, 237, 252),
      appBar: AppBar(
        title: Text(
          agentData['public_name'] ?? '',
          style: TextStyle(color: Colors.white, fontFamily: 'Fustat'),
        ),
        backgroundColor: Colors.blue[700],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 70,
                backgroundImage: MemoryImage(imageBytes),
              ),
              const SizedBox(height: 10),
              const Divider(
                color: Colors.blueGrey,
                thickness: 2,
                indent: 50,
                endIndent: 50,
              ),
              const SizedBox(height: 30),
              Text(
                "الاسم الكامل: ${agentData['full_name'] ?? ''}",
                style: TextStyle(fontSize: 20, fontFamily: 'Amiri', fontWeight: FontWeight.bold),
              ),
              Text(
                ":الوصف ${agentData['description'] ?? ''}",
                style: TextStyle(fontSize: 20, fontFamily: 'Amiri', fontWeight: FontWeight.bold),
              ),
              Text(
                "المحافظة: ${agentData['address']['المحافظة'] ?? ''}",
                style: TextStyle(fontSize: 20, fontFamily: 'Amiri', fontWeight: FontWeight.bold),
              ),
              Text(
                "المديرية: ${agentData['address']['المديرية'] ?? ''}",
                style: TextStyle(fontSize: 20, fontFamily: 'Amiri', fontWeight: FontWeight.bold),
              ),
              Text(
                "الحي: ${agentData['address']['الحي'] ?? ''}",
                style: TextStyle(fontSize: 20, fontFamily: 'Amiri', fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
               const Divider(
                color: Colors.blueGrey,
                thickness: 2,
                indent: 50,
                endIndent: 50,
              ),
              ElevatedButton(
                onPressed: () async {
                  final agentId = agentData['id'];
                  try {
                    await FirebaseFirestore.instance
                        .collection('clients')
                        .doc(clientId)
                        .update({
                      'booked_agents': FieldValue.arrayUnion([agentId])
                    });

                    await FirebaseFirestore.instance
                        .collection('clients')
                        .doc(clientId)
                        .collection('booked_agents')
                        .doc(agentId)
                        .set(agentData);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => RequestServicePage(
                          agentId: agentId,
                          clientId: clientId,
                        ),
                      ),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('حدث خطأ أثناء الحجز: $e')),
                    );
                  }
                },
                child: const Text(
                  'طلب خدمة',
                  style: TextStyle(fontSize: 30, fontFamily: 'Amiri', color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[700]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
