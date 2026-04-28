import 'dart:convert';
import 'package:client/screens/agents_list.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// صفحة قائمة المناديب المحجوزين مع مربع بحث فوري
class BookedAgentsPage extends StatefulWidget {
  final String clientId;

  const BookedAgentsPage({Key? key, required this.clientId}) : super(key: key);

  @override
  State<BookedAgentsPage> createState() => _BookedAgentsPageState();
}

class _BookedAgentsPageState extends State<BookedAgentsPage> {
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "المناديب المحجوزين",
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Amiri',
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.blue[700],
      ),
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

          // قائمة المناديب المحجوزين
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('clients')
                  .doc(widget.clientId)
                  .collection('booked_agents')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                var agents = snapshot.data?.docs ?? [];

                // تصفية حسب الاسم العام عند الكتابة
                var filteredAgents = agents.where((doc) {
                  var data = doc.data() as Map<String, dynamic>;
                  var name = data['public_name']?.toString().toLowerCase() ?? '';
                  return name.contains(searchQuery.toLowerCase());
                }).toList();

                if (filteredAgents.isEmpty) {
                  return const Center(
                    child: Text(
                      'لم يتم حجز اي مندوب',
                      style: TextStyle(fontFamily: 'Amiri', fontSize: 18),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: filteredAgents.length,
                  itemBuilder: (context, index) {
                    var agent = filteredAgents[index].data() as Map<String, dynamic>;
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
