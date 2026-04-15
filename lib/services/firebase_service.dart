import 'package:dio/dio.dart';
import 'package:practise_live_chat_flutter_app/data/message.dart';
import 'package:practise_live_chat_flutter_app/data/message_type.dart';
import 'package:firebase_database/firebase_database.dart';


class FirebaseService {
  //create instance dio for making http requests
  final Dio _dio = Dio();
  final String _baseUrl =
      'https://practisesampleauthwithblocapp-default-rtdb.firebaseio.com/';


   
  /// Compose a new message in Firebase Realtime Database.
  ///
  /// The [data] map must contain the required fields for composing a new message.
  ///
  /// Returns the generated message ID if the operation is successful.
  ///
  /// Throws a [DioException] if the operation fails due to a Dio-specific error.
  ///
  /// Throws a [String] if the operation fails due to an unexpected error.
  Future<String?> composeMessage(Map<String,dynamic> data) async{
    try{
      final payload = <String,dynamic>{
        ...data,
         'timestamp': data['timestamp'] ?? DateTime.now().toIso8601String(),
      };
      final response = await _dio.post('$_baseUrl/messages.json',
       data: payload);
      return response.data['name']; // Return the generated message ID
    } on DioException catch (e) {
      // Handle Dio-specific errors
      final errorMessage = _handleDioError(e);
      throw errorMessage;
    } catch (e) {
      throw 'An unexpected error occurred: $e';
    }

  }

Stream<List<Message>> getMessageStream(String senderId, String receiverId) {
  final ref = FirebaseDatabase.instance.ref('messages');

  return ref.onValue.map((event) {
    final raw = event.snapshot.value;
    if (raw is! Map) return <Message>[];

    final filteredMessages = <Message>[];

    for (final entry in raw.entries) {
      final value = entry.value;
      if (value is! Map) continue;

      final message = Map<String, dynamic>.from(value);

      final msgSenderId = message['senderId']?.toString();
      final msgReceiverId = message['receiverId']?.toString();

      // Skip malformed records.
      if (msgSenderId == null || msgReceiverId == null) continue;

      final isForCurrentChat =
          (msgSenderId == senderId && msgReceiverId == receiverId) ||
          (msgSenderId == receiverId && msgReceiverId == senderId);

      if (!isForCurrentChat) continue;

      final messageText = message['messageText']?.toString() ?? '';

      final timestampRaw = message['timestamp'];
      DateTime timestamp;
      if (timestampRaw is String) {
        timestamp =
            DateTime.tryParse(timestampRaw) ??
            DateTime.fromMillisecondsSinceEpoch(0);
      } else if (timestampRaw is int) {
        timestamp = DateTime.fromMillisecondsSinceEpoch(timestampRaw);
      } else {
        timestamp = DateTime.fromMillisecondsSinceEpoch(0);
      }

      final messageTypeRaw = message['messageType']?.toString();
      final messageType = MessageType.values.firstWhere(
        (e) => e.name == messageTypeRaw,
        orElse: () => MessageType.client,
      );

      filteredMessages.add(
        Message(
          messageId: entry.key.toString(),
          messageText: messageText,
          messageType: messageType,
          timestamp: timestamp,
        ),
      );
    }

    filteredMessages.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return filteredMessages;
  });
}

  Future deleteMessage(String messageId) async {
    try {
      await _dio.delete('$_baseUrl/messages/$messageId.json');
    } on DioException catch (e) {
      // Handle Dio-specific errors
      final errorMessage = _handleDioError(e);
      throw errorMessage;
    } catch (e) {
      throw 'An unexpected error occurred: $e';
    }
  }

  


/// Handle Dio-specific errors and return a human-readable error message.
///
/// This function takes a DioException as an argument and returns a string containing an error message.
///
/// The error message returned by this function is based on the type of the DioException.
///
/// The error messages are as follows:
/// - Connection timed out: 'Connection timed out. Please check your internet and try again.'
/// - Server error: 'Server error ($statusCode). Please try again later.'
/// - Request to the server was cancelled: 'Request to the server was cancelled.'
/// - No internet connection: 'No internet connection. Please connect to a network.'
/// - Internal security error (Bad Certificate): 'Internal security error (Bad Certificate).'
/// - Unknown error: 'Something went wrong. Please try again.'
  String _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timed out. Please check your internet and try again.';
      case DioExceptionType.badResponse:
        // You can extract specific Firebase error messages here if needed
        final statusCode = e.response?.statusCode;
        return 'Server error ($statusCode). Please try again later.';
      case DioExceptionType.cancel:
        return 'Request to the server was cancelled.';
      case DioExceptionType.connectionError:
        return 'No internet connection. Please connect to a network.';
      case DioExceptionType.badCertificate:
        return 'Internal security error (Bad Certificate).';
      case DioExceptionType.unknown:
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
