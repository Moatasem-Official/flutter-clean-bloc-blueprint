import 'package:equatable/equatable.dart';

/// Base domain failure returned on the Left side of [Either].
abstract class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}

/// Failure originating from a backend/HTTP error response.
class ServerFailure extends Failure {
  const ServerFailure(super.message, {this.statusCode});

  final int? statusCode;

  @override
  List<Object?> get props => <Object?>[message, statusCode];
}

/// Failure originating from network timeouts or connectivity drops.
class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'No internet connection. Please check your network.',
  ]);
}

/// Failure originating from local cache storage.
class CacheFailure extends Failure {
  const CacheFailure([super.message = 'No cached data available.']);
}
