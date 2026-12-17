import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_screen.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  static const String coachUid =
      'QPKLuHM2PPceqcSPfTPIXer70WX2';

  // -------------------------------------------
  // AUTHENTICATION
  // -------------------------------------------

  bool _isMfaAuthenticated(IdTokenResult? token) {
    final firebase = token?.claims?['firebase'];

    return token?.claims?['email_verified'] == true &&
        firebase is Map &&
        firebase['sign_in_provider'] == 'google.com' &&
        firebase['sign_in_second_factor'] == 'totp';
  }

  // -------------------------------------------
  // COACH AUTHORIZATION
  // -------------------------------------------

  bool _isCoach(User? user, IdTokenResult? token) {
    return user != null &&
        user.uid == coachUid &&
        _isMfaAuthenticated(token);
  }

  // -------------------------------------------
  // ANSWER QUESTION DIALOG
  // -------------------------------------------

  Future<void> _answerQuestion(
    BuildContext context,
    DocumentReference<Map<String, dynamic>> questionRef,
    String questionTitle,
    String existingAnswer,
  ) async {
    try {
      String answerText = existingAnswer;

      final answer = await showDialog<String>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text(
              existingAnswer.isEmpty
                  ? 'Answer Question'
                  : 'Edit Answer',
            ),
            content: SizedBox(
              width: 600,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      questionTitle,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    TextFormField(
                      initialValue: existingAnswer,
                      autofocus: true,
                      minLines: 6,
                      maxLines: 15,
                      maxLength: 10000,
                      keyboardType: TextInputType.multiline,
                      onChanged: (value) {
                        answerText = value;
                      },
                      decoration: const InputDecoration(
                        labelText: 'Coach Answer',
                        hintText: 'Enter your answer here...',
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text('Cancel'),
              ),

              FilledButton.icon(
                icon: const Icon(Icons.send),
                label: const Text('Submit Answer'),
                onPressed: () {
                  final text = answerText.trim();

                  if (text.isEmpty) {
                    return;
                  }

                  Navigator.pop(dialogContext, text);
                },
              ),
            ],
          );
        },
      );

      if (answer == null || answer.isEmpty) {
        return;
      }

      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception('You must sign in first.');
      }

      final token = await user.getIdTokenResult();

      if (!_isCoach(user, token)) {
        throw Exception('Coach authorization required.');
      }

      // -------------------------------------------
      // SAVE ANSWER TO FIRESTORE
      // -------------------------------------------

      await questionRef.update({
        'coachAnswer': answer,
        'coachUid': user.uid,
        'answered': true,
        'answeredAt': FieldValue.serverTimestamp(),
      });

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Coach answer saved successfully.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to save answer: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // -------------------------------------------
  // COMMUNITY SCREEN
  // -------------------------------------------

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.idTokenChanges(),
      builder: (context, authSnapshot) {
        final user = authSnapshot.data;

        return FutureBuilder<IdTokenResult>(
          future: user?.getIdTokenResult(),
          builder: (context, tokenSnapshot) {
            final token = tokenSnapshot.data;

            final isMfaAuthenticated =
                user != null &&
                _isMfaAuthenticated(token);

            final isCoach = _isCoach(user, token);

            return Scaffold(
              appBar: AppBar(
                title: const Text('Ask the Coach'),

                actions: [
                  if (!isMfaAuthenticated)
                    TextButton.icon(
                      icon: const Icon(Icons.login),
                      label: const Text('Sign In'),
                      onPressed: () async {
                        await Navigator.push<bool>(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const LoginScreen(),
                          ),
                        );
                      },
                    )
                  else
                    Row(
                      children: [
                        const Icon(
                          Icons.verified_user,
                          color: Colors.green,
                        ),

                        const SizedBox(width: 8),

                        Text(user?.email ?? 'Signed In'),

                        // --------------------------------
                        // COACH BADGE
                        // --------------------------------

                        if (isCoach) ...[
                          const SizedBox(width: 12),

                          const Chip(
                            avatar: Icon(
                              Icons.verified,
                              color: Colors.green,
                            ),
                            label: Text('Coach'),
                          ),
                        ],

                        const SizedBox(width: 16),

                        TextButton.icon(
                          icon: const Icon(Icons.logout),
                          label: const Text('Sign Out'),
                          onPressed: () async {
                            await FirebaseAuth.instance
                                .signOut();
                          },
                        ),
                      ],
                    ),

                  const SizedBox(width: 16),
                ],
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

                      // --------------------------------
                      // FIRESTORE QUESTIONS
                      // --------------------------------

                      Expanded(
                        child: StreamBuilder<
                            QuerySnapshot<
                                Map<String, dynamic>>>(
                          stream: FirebaseFirestore.instance
                              .collection('questions')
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
                                child:
                                    CircularProgressIndicator(),
                              );
                            }

                            final questions =
                                snapshot.data?.docs ?? [];

                            if (questions.isEmpty) {
                              return const Center(
                                child: Text(
                                  'No questions yet.',
                                ),
                              );
                            }

                            return ListView.builder(
                              padding:
                                  const EdgeInsets.all(16),

                              itemCount: questions.length,

                              itemBuilder: (context, index) {
                                final document =
                                    questions[index];

                                final question =
                                    document.data();

                                final answered =
                                    question['answered'] ==
                                        true;

                                final coachAnswer =
                                    question['coachAnswer']
                                            ?.toString() ??
                                        '';

                                return Card(
                                  margin:
                                      const EdgeInsets.only(
                                    bottom: 16,
                                  ),

                                  child: Padding(
                                    padding:
                                        const EdgeInsets.all(
                                      20,
                                    ),

                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment
                                              .start,

                                      children: [
                                        // ----------------
                                        // QUESTION TITLE
                                        // ----------------

                                        Text(
                                          question['title'] ??
                                              '',
                                          style:
                                              const TextStyle(
                                            fontSize: 22,
                                            fontWeight:
                                                FontWeight.bold,
                                          ),
                                        ),

                                        const SizedBox(
                                          height: 10,
                                        ),

                                        // ----------------
                                        // DESCRIPTION
                                        // ----------------

                                        Text(
                                          question[
                                                  'description'] ??
                                              '',
                                          style:
                                              const TextStyle(
                                            fontSize: 16,
                                          ),
                                        ),

                                        const SizedBox(
                                          height: 16,
                                        ),

                                        // ----------------
                                        // QUESTION DETAILS
                                        // ----------------

                                        Wrap(
                                          spacing: 12,
                                          runSpacing: 8,

                                          crossAxisAlignment:
                                              WrapCrossAlignment
                                                  .center,

                                          children: [
                                            Chip(
                                              label: Text(
                                                question[
                                                        'category'] ??
                                                    'General',
                                              ),
                                            ),

                                            Text(
                                              question[
                                                      'displayName'] ??
                                                  'Unknown',
                                            ),

                                            const Icon(
                                              Icons
                                                  .chat_bubble_outline,
                                              size: 18,
                                            ),

                                            Text(
                                              '${question['replyCount'] ?? 0} replies',
                                            ),

                                            Icon(
                                              answered
                                                  ? Icons
                                                      .check_circle
                                                  : Icons
                                                      .schedule,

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

                                        // ----------------
                                        // COACH ANSWER
                                        // ----------------

                                        if (coachAnswer
                                            .isNotEmpty) ...[
                                          const SizedBox(
                                            height: 20,
                                          ),

                                          Container(
                                            width:
                                                double.infinity,

                                            padding:
                                                const EdgeInsets
                                                    .all(20),

                                            decoration:
                                                BoxDecoration(
                                              color: const Color(
                                                0xFFE8F5E9,
                                              ),

                                              border: Border.all(
                                                color: Colors.green,
                                              ),

                                              borderRadius:
                                                  BorderRadius
                                                      .circular(
                                                12,
                                              ),
                                            ),

                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment
                                                      .start,

                                              children: [
                                                const Row(
                                                  children: [
                                                    Icon(
                                                      Icons
                                                          .verified,
                                                      color: Colors
                                                          .green,
                                                    ),

                                                    SizedBox(
                                                      width: 8,
                                                    ),

                                                    Expanded(
                                                      child: Text(
                                                        'Official Coach Answer',

                                                        style:
                                                            TextStyle(
                                                          fontSize:
                                                              18,
                                                          color:
                                                              Colors.green,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),

                                                const SizedBox(
                                                  height: 12,
                                                ),

                                                SelectableText(
                                                  coachAnswer,

                                                  style:
                                                      const TextStyle(
                                                    fontSize: 16,
                                                    height: 1.5,
                                                    color: Colors
                                                        .black87,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],

                                        // ----------------
                                        // ANSWER BUTTON
                                        // COACH ONLY
                                        // ----------------

                                        if (isCoach) ...[
                                          const SizedBox(
                                            height: 16,
                                          ),

                                          FilledButton.icon(
                                            icon: Icon(
                                              answered
                                                  ? Icons.edit
                                                  : Icons.reply,
                                            ),

                                            label: Text(
                                              answered
                                                  ? 'Edit Answer'
                                                  : 'Answer Question',
                                            ),

                                            style:
                                                FilledButton
                                                    .styleFrom(
                                              backgroundColor:
                                                  const Color(
                                                0xFF00A86B,
                                              ),

                                              foregroundColor:
                                                  Colors.white,
                                            ),

                                            onPressed: () {
                                              _answerQuestion(
                                                context,
                                                document.reference,
                                                question['title'] ??
                                                    '',
                                                coachAnswer,
                                              );
                                            },
                                          ),
                                        ],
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
          },
        );
      },
    );
  }
}