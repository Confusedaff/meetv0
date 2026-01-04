import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class WaitingApprovalScreen extends StatelessWidget {
  final String roomId;
  final Color appBarColor;

  const WaitingApprovalScreen({
    super.key,
    required this.roomId,
    this.appBarColor = Colors.blue,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection("rooms")
          .doc(roomId)
          .collection("waitingList")
          .where("status", isEqualTo: "waiting")
          .snapshots(),
      builder: (context, snapshot) {
        /// Loading state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        /// Error state
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text("Error: ${snapshot.error}"),
            ),
          );
        }

        /// No data state
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: Text("No data available")),
          );
        }

        final waitingUsers = snapshot.data!.docs;

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: appBarColor,
            title: const Text(
              "List of User Waiting for Approval",
              style: TextStyle(fontSize: 18),
            ),
          ),

          /// Body
          body: waitingUsers.isEmpty
              ? const Center(
                  child: Text("No user is waiting for approval"),
                )
              : ListView(
                  children: waitingUsers.map((doc) {
                    final data = doc.data();

                    return ListTile(
                      title: Text(data['name'] ?? 'Unknown User'),

                      /// Action buttons
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          /// Approve button
                          IconButton(
                            onPressed: () async {
                              await doc.reference.update({
                                "status": "approved",
                              });
                            },
                            icon: const Icon(
                              Icons.check,
                              color: Colors.green,
                            ),
                          ),

                          /// Reject button
                          IconButton(
                            onPressed: () async {
                              await doc.reference.update({
                                "status": "rejected",
                              });
                            },
                            icon: const Icon(
                              Icons.close,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
        );
      },
    );
  }
}