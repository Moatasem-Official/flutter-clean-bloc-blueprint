/// Typed exceptions thrown by the data layer before mapping to [Failure].
class ServerException implements Exception {
  const ServerException({required this.message, this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() =>
      'ServerException(statusCode: $statusCode, message: $message)';
}

/// Exception thrown when no local cache entry exists or cache read fails.
class CacheException implements Exception {
  const CacheException({required this.message});

  final String message;

  @override
  String toString() => 'CacheException(message: $message)';
}

/// Exception thrown when the device has no active network connectivity.
class NetworkException implements Exception {
  const NetworkException({
    this.message = 'Unable to reach server. Check your internet connection.',
  });

  final String message;

  @override
  String toString() => 'NetworkException(message: $message)';
}
