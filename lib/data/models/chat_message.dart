import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a single chat message in the live chat.
///
/// This model encapsulates all data associated with a chat message,
/// including the message content, sender information, and timestamp.
class ChatMessage {
  /// Unique identifier for the chat message (Firestore document ID).
  final String id;

  /// The content of the chat message.
  final String text;

  /// Username of the person who sent the message.
  final String username;

  /// The timestamp when the message was sent.
  final DateTime timestamp;

  ChatMessage({
    required this.id,
    required this.text,
    required this.username,
    required this.timestamp,
  });

  /// Creates a ChatMessage instance from a Firestore document.
  ///
  /// Converts Firestore data to a ChatMessage object, handling null values
  /// and type conversions. Defaults to empty string for text/username and
  /// current time if timestamp is missing.
  ///
  /// Parameters:
  ///   - [doc]: The Firestore document snapshot containing message data
  ///
  /// Returns:
  ///   A ChatMessage instance populated with data from the document
  factory ChatMessage.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final Map<String, dynamic> data = doc.data()!;
    return ChatMessage(
      id: doc.id,
      text: data['text'] as String? ?? '',
      username: data['username'] as String? ?? 'Unknown',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Converts the ChatMessage to a JSON-compatible map for Firestore.
  ///
  /// Prepares the message data for storage in Firestore, using
  /// server timestamp for the timestamp field to ensure consistency
  /// across all clients.
  ///
  /// Returns:
  ///   A map containing the message text, username, and server timestamp
  Map<String, dynamic> toJson() => <String, dynamic>{
    'text': text,
    'username': username,
    'timestamp': FieldValue.serverTimestamp(),
  };
}
