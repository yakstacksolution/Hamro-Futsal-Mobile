class Result<T, U> {
  U? _error;
  T? _value;

  Result.success(T value) {
    _value = value;
  }

  Result.error(U error) {
    _error = error;
  }

  bool isError() {
    return _value == null;
  }

  bool isSuccess() {
    return _value != null;
  }

  T? getValue() {
    if (_value == null) throw TypeError();
    return _value;
  }

  U? getErrorMsg() {
    if (_error == null) throw TypeError();
    return _error;
  }
}

class DataError {
  final String message;
  final int errorCode;
  final dynamic data;

  /// Seconds from the `Retry-After` header, when the server sent one.
  final int? retryAfterSeconds;

  DataError(this.message, this.errorCode, this.data, {this.retryAfterSeconds});
}
