abstract class AppException implements Exception {
  final String errorMessage;
  final int statusCode;
  final String? icon;
  final dynamic data;

  AppException({
    required this.errorMessage,
    required this.statusCode,
    this.icon,
    this.data,
  });
}

class ServerException extends AppException {
  ServerException({
    required super.errorMessage,
    required super.statusCode,
    super.icon,
    super.data,
  });
}

class NetworkException extends AppException {
  NetworkException({
    required super.errorMessage,
    required super.statusCode,
    super.icon,
    super.data,
  });
}

class AuthoriseException extends AppException {
  AuthoriseException({
    required super.errorMessage,
    required super.statusCode,
    super.icon,
    super.data,
  });
}

class NoContentException extends AppException {
  NoContentException({
    required super.errorMessage,
    required super.statusCode,
    super.icon,
    super.data,
  });
}

class DefaultException extends AppException {
  DefaultException({
    required super.errorMessage,
    required super.statusCode,
    super.icon,
    super.data,
  });
}

/// The server answered 429. [retryAfter] is how long it asked to wait, or null
/// when it did not say.
class TooManyRequestsException extends AppException {
  TooManyRequestsException({
    required super.errorMessage,
    super.statusCode = 429,
    super.icon,
    super.data,
    this.retryAfter,
  });

  final Duration? retryAfter;
}

class ValidationException extends AppException {
  ValidationException({
    required super.errorMessage,
    required super.statusCode,
    super.icon,
    super.data,
    this.fieldErrors = const <String, List<String>>{},
  });

  final Map<String, List<String>> fieldErrors;

  List<String> get allMessages =>
      fieldErrors.values.expand((List<String> item) => item).toList();

  List<String> messagesFor(String field) {
    final List<String> messages = <String>[];
    fieldErrors.forEach((String key, List<String> value) {
      if (key == field || key.startsWith('$field.')) {
        messages.addAll(value);
      }
    });
    return messages;
  }
}
