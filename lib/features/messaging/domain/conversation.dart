class Conversation {
  const Conversation({
    required this.id,
    required this.listingTitle,
    required this.thumbnailUrl,
    required this.counterpartName,
    required this.unread,
    required this.contactsUnlocked,
    required this.lastMessage,
  });

  final String id;
  final String listingTitle;
  final String? thumbnailUrl;
  final String counterpartName;
  final int unread;

  /// Faux tant qu'aucun paiement : le serveur masque les coordonnées.
  final bool contactsUnlocked;
  final Message? lastMessage;
}

class Message {
  const Message({
    required this.id,
    required this.body,
    required this.isMine,
    required this.isRead,
    required this.sentAt,
  });

  final String id;
  final String body;
  final bool isMine;
  final bool isRead;
  final DateTime sentAt;
}
