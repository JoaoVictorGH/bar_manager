class Failure {
  final String message;
  final dynamic exception;

  const Failure(this.message, {this.exception});

  @override
  String toString() => message;
}

class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message, {super.exception});
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {super.exception});
}

class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message, {super.exception});
}

class AuthFailure extends Failure {
  const AuthFailure(super.message, {super.exception});
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message, {super.exception});
}

class PermissionFailure extends Failure {
  const PermissionFailure(super.message, {super.exception});
}
