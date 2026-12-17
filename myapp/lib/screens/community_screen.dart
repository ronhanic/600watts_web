import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ask the Coach'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 1000,
          ),
          child: Column(
            children: [
              const SizedBox(height: 24),

              const Text(
                'ProTrainR Community',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Ask questions about running, cycling, '
                'fitness and structured training.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),

              const SizedBox(height: 24),

              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('questions')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),

                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Error: ${snapshot.error}',
                        ),
                      );
                    }

                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    final questions = snapshot.data?.docs ?? [];

                    if (questions.isEmpty) {
                      return const Center(
                        child: Text('No questions yet.'),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: questions.length,
                      itemBuilder: (context, index) {
                        final question = questions[index].data()
                            as Map<String, dynamic>;

                        final answered =
                            question['answered'] == true;

                        return Card(
                          margin: const EdgeInsets.only(
                            bottom: 16,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  question['title'] ?? '',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 10),

                                Text(
                                  question['description'] ?? '',
                                  style: const TextStyle(
                                    fontSize: 16,
                                  ),
                                ),

                                const SizedBox(height: 16),

                                Wrap(
                                  spacing: 12,
                                  runSpacing: 8,
                                  crossAxisAlignment:
                                      WrapCrossAlignment.center,
                                  children: [
                                    Chip(
                                      label: Text(
                                        question['category'] ??
                                            'General',
                                      ),
                                    ),

                                    Text(
                                      question['displayName'] ??
                                          'Unknown',
                                    ),

                                    const Icon(
                                      Icons.chat_bubble_outline,
                                      size: 18,
                                    ),

                                    Text(
                                      '${question['replyCount'] ?? 0} replies',
                                    ),

                                    Icon(
                                      answered
                                          ? Icons.check_circle
                                          : Icons.schedule,
                                      color: answered
                                          ? Colors.green
                                          : Colors.orange,
                                    ),

                                    Text(
                                      answered
                                          ? 'Coach Answered'
                                          : 'Awaiting Answer',
                                      style: TextStyle(
                                        color: answered
                                            ? Colors.green
                                            : Colors.orange,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}