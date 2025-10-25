import '../models/message.dart';
import '../models/user_profile.dart';

abstract class MessageService {
  Stream<List<Message>> getMessages(String chatId);
  Future<void> sendMessage(Message message);
  Future<void> markAsRead(String messageId);
  Stream<List<UserProfile>> getChatList();
  Future<void> deleteMessage(String messageId);
}

class DefaultMessageService implements MessageService {
  @override
  Stream<List<Message>> getMessages(String chatId) {
    return Stream.value([]); // Return empty list for now
  }

  @override
  Future<void> sendMessage(Message message) async {
    // Implement later
    await Future.delayed(const Duration(milliseconds: 100));
  }

  @override
  Future<void> markAsRead(String messageId) async {
    // Implement later
    await Future.delayed(const Duration(milliseconds: 100));
  }

  @override
  Stream<List<UserProfile>> getChatList() {
    return Stream.value([]); // Return empty list for now
  }

  @override
  Future<void> deleteMessage(String messageId) async {
    // Implement later
    await Future.delayed(const Duration(milliseconds: 100));
  }
}