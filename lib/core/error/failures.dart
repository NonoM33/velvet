import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

final class ServerFailure extends Failure {
  final int? statusCode;
  const ServerFailure(super.message, {this.statusCode});
}

final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Vérifiez votre connexion internet']);
}

final class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Erreur de cache local']);
}

final class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Identifiants incorrects']);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Ressource introuvable']);
}

final class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Une erreur inattendue est survenue']);
}
