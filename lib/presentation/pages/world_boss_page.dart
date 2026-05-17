import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/colors.dart';
import '../../data/models/index.dart';
import '../../main.dart';
import '../providers/auth_provider.dart';
import '../providers/raid_provider.dart';

class WorldBossPage extends StatelessWidget {
  const WorldBossPage({super.key});

  void _showClearChatConfirmation(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Clear Chat History'),
        content: const Text(
          'Are you sure you want to delete all chat messages? This action cannot be undone.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _clearChatHistory();
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Chat history cleared'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _clearChatHistory() async {
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await appFirestore
          .collection('messages')
          .get();
      for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
          in snapshot.docs) {
        await doc.reference.delete();
      }
    } catch (_) {
      // Ignore error for missing permissions or network
    }
  }

  @override
  Widget build(BuildContext context) {
    final String username = context.read<AuthProvider>().username ?? 'Unknown';

    return Scaffold(
      appBar: AppBar(
        title: const Text('World Boss Event'),
        backgroundColor: AppColors.background,
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.person_add),
            tooltip: 'Add Dummy User (Debug)',
            onPressed: () {
              context.read<RaidProvider>().addDummyUser();
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: 'Clear Slots (Debug)',
            onPressed: () {
              context.read<RaidProvider>().clearRaidSlots();
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: <Widget>[
            // 1. The Global Pulse
            Selector<RaidProvider, Duration>(
              selector: (_, RaidProvider provider) => provider.timeLeft,
              builder: (BuildContext context, Duration value, Widget? child) {
                final String minutes = value.inMinutes
                    .remainder(60)
                    .toString()
                    .padLeft(2, '0');
                final String seconds = value.inSeconds
                    .remainder(60)
                    .toString()
                    .padLeft(2, '0');
                final int milliseconds =
                    value.inMilliseconds.remainder(1000) ~/ 100;
                return Text(
                  '$minutes:$seconds.$milliseconds',
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: AppColors.accent,
                  ),
                );
              },
            ),
            const SizedBox(height: 16),

            // 2. The Geo-Raid
            Consumer<RaidProvider>(
              builder:
                  (BuildContext context, RaidProvider provider, Widget? child) {
                    final bool hasJoined = provider.participants.contains(
                      username,
                    );

                    return Column(
                      children: <Widget>[
                        Text(
                          'Slots Filled: ${provider.participants.length} / 15',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: provider.isJoining || hasJoined
                              ? null
                              : () async {
                                  final bool success = await provider.joinRaid(
                                    username,
                                  );
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          success
                                              ? 'Successfully joined the raid!'
                                              : 'Failed to join. Slots may be full.',
                                        ),
                                        backgroundColor: success
                                            ? AppColors.success
                                            : AppColors.error,
                                      ),
                                    );
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 16,
                            ),
                            backgroundColor: hasJoined
                                ? AppColors.success
                                : AppColors.buttonPrimary,
                          ),
                          child: provider.isJoining
                              ? const CircularProgressIndicator(
                                  color: AppColors.white,
                                )
                              : Text(
                                  hasJoined
                                      ? 'You Joined!'
                                      : 'Join Dragon Raid',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    color: AppColors.white,
                                  ),
                                ),
                        ),
                      ],
                    );
                  },
            ),
            const SizedBox(height: 16),

            // 3. The Engagement Chat
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                const Text(
                  'Live Chat',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_sweep),
                  tooltip: 'Clear chat history',
                  onPressed: () {
                    _showClearChatConfirmation(context);
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Expanded(child: ChatList()),
            const SizedBox(height: 8),
            ChatInput(username: username),
          ],
        ),
      ),
    );
  }
}

class ChatList extends StatelessWidget {
  const ChatList({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: appFirestore
          .collection('messages')
          .orderBy('timestamp', descending: true)
          .limit(20)
          .snapshots(),
      builder:
          (
            BuildContext context,
            AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot,
          ) {
            if (snapshot.hasError) {
              return const Center(child: Text('Error loading chat'));
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final List<ChatMessage> messages = snapshot.data!.docs
                .map(
                  (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                      ChatMessage.fromFirestore(doc),
                )
                .toList();

            return ListView.builder(
              reverse: true,
              itemCount: messages.length,
              itemBuilder: (BuildContext context, int index) {
                final ChatMessage message = messages[index];
                return ListTile(
                  leading: const Icon(Icons.person, color: AppColors.primary),
                  title: Text(message.text),
                  subtitle: Text(
                    message.username,
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                );
              },
            );
          },
    );
  }
}

class ChatInput extends StatefulWidget {
  const ChatInput({super.key, required this.username});
  final String username;

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput> {
  final TextEditingController _chatController = TextEditingController();

  Future<void> _sendMessage() async {
    final String text = _chatController.text.trim();
    if (text.isEmpty) {
      return;
    }
    _chatController.clear();

    try {
      final ChatMessage message = ChatMessage(
        id: '',
        text: text,
        username: widget.username,
        timestamp: DateTime.now(),
      );
      await appFirestore.collection('messages').add(message.toJson());
    } catch (_) {
      // Ignore error for missing permissions or network
    }
  }

  @override
  void dispose() {
    _chatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: TextField(
            controller: _chatController,
            decoration: const InputDecoration(
              hintText: 'Type a message...',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (String _) {
              unawaited(_sendMessage());
            },
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(Icons.send),
          color: Colors.blueAccent,
          onPressed: () {
            unawaited(_sendMessage());
          },
        ),
      ],
    );
  }
}
