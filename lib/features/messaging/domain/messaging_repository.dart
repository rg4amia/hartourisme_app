import '../../../core/error/result.dart';
import 'conversation.dart';

abstract interface class MessagingRepository {
  Future<Result<List<Conversation>>> conversations();
  Future<Result<Conversation>> openForListing(String listingId);
  Future<Result<Conversation>> openForBooking(String bookingId);

  /// Du plus ancien au plus récent ; les lire les marque comme lus.
  Future<Result<List<Message>>> messages(String conversationId);
  Future<Result<Message>> send(String conversationId, String body);
}
