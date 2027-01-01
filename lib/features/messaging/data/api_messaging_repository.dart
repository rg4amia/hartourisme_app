import '../../../core/error/result.dart';
import '../../../core/network/api_client.dart';
import '../domain/conversation.dart';
import '../domain/messaging_repository.dart';

class ApiMessagingRepository implements MessagingRepository {
  ApiMessagingRepository(this._api);

  final ApiClient _api;

  @override
  Future<Result<List<Conversation>>> conversations() => _api.send(
    'GET',
    'conversations',
    parse: (body) => [
      for (final item in body['data'] as List)
        _conversation(item as Map<String, dynamic>),
    ],
  );

  @override
  Future<Result<Conversation>> openForListing(String listingId) => _api.send(
    'POST',
    'listings/$listingId/conversation',
    parse: (body) => _conversation(body['data'] as Map<String, dynamic>),
  );

  @override
  Future<Result<Conversation>> openForBooking(String bookingId) => _api.send(
    'POST',
    'bookings/$bookingId/conversation',
    parse: (body) => _conversation(body['data'] as Map<String, dynamic>),
  );

  @override
  Future<Result<List<Message>>> messages(String conversationId) => _api.send(
    'GET',
    'conversations/$conversationId/messages',
    parse: (body) => [
      for (final item in body['data'] as List)
        _message(item as Map<String, dynamic>),
    ],
  );

  @override
  Future<Result<Message>> send(String conversationId, String body) => _api.send(
    'POST',
    'conversations/$conversationId/messages',
    data: {'message': body},
    parse: (json) => _message(json['data'] as Map<String, dynamic>),
  );

  Conversation _conversation(Map<String, dynamic> json) => Conversation(
    id: json['id'] as String,
    listingTitle: json['listing_title'] as String? ?? '',
    thumbnailUrl: json['thumbnail_url'] as String?,
    counterpartName: json['counterpart_first_name'] as String? ?? '',
    unread: json['unread_count'] as int,
    contactsUnlocked: json['contacts_unlocked'] as bool,
    lastMessage: switch (json['last_message']) {
      final Map<String, dynamic> last => _message(last),
      _ => null,
    },
  );

  Message _message(Map<String, dynamic> json) => Message(
    id: json['id'] as String,
    body: json['body'] as String,
    isMine: json['is_mine'] as bool,
    isRead: json['is_read'] as bool,
    sentAt: DateTime.parse(json['sent_at'] as String).toLocal(),
  );
}
