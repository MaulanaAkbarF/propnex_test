abstract class HttpErrorConnection implements Exception {
  final int status;
  final String message;
  final String? description;

  HttpErrorConnection({required this.status, required this.message, this.description});

  static String classNameFromStatusCode(int statusCode) {
    switch (statusCode) {
      case 200: return 'Success';
      case 201: return 'SuccessCreated';
      case 202: return 'SuccessAccepted';
      case 203: return 'SuccessNonAuthoritative';
      case 204: return 'SuccessNoContent';
      case 205: return 'SuccessResetContent';
      case 206: return 'SuccessPartialContent';
      case 208: return 'SuccessAlreadyReported';
      case 304: return 'IdempotencyException';
      case 400: return 'BadRequestException';
      case 401: return 'UnauthorizedException';
      case 403: return 'ForbiddenException';
      case 404: return 'NotFoundException';
      case 408: return 'TimeoutException';
      case 422: return 'UnprocessableEntityException';
      case 429: return 'TooManyRequestException';
      case 500: return 'ServerErrorException';
      case 999: return 'UnknownException';
      default: return 'UnknownException';
    }
  }

  String get className => runtimeType.toString();

  @override
  String toString() {
    return "Error $status, $message, $description";
  }
}

/// Status Code: 304
class IdempotencyException extends HttpErrorConnection {
  IdempotencyException({required super.status, required super.message, super.description});
}

/// Status Code: 400
class BadRequestException extends HttpErrorConnection {
  BadRequestException({required super.status, required super.message, super.description});
}

/// Status Code: 401
class UnauthorizedException extends HttpErrorConnection {
  UnauthorizedException({required super.status, required super.message, super.description});
}

/// Status Code: 403
class ForbiddenException extends HttpErrorConnection {
  ForbiddenException({required super.status, required super.message, super.description});
}

/// Status Code: 404
class NotFoundException extends HttpErrorConnection {
  NotFoundException({required super.status, required super.message, super.description});
}

/// Status Code: 408
class TimeoutException extends HttpErrorConnection {
  TimeoutException({required super.status, required super.message, super.description});
}

/// Status Code: 422
class UnprocessableEntityException extends HttpErrorConnection {
  UnprocessableEntityException({required super.status, required super.message, super.description});
}

/// Status Code: 429
class TooManyRequestException extends HttpErrorConnection {
  TooManyRequestException({required super.status, required super.message, super.description});
}

/// Status Code: 500
class ServerErrorException extends HttpErrorConnection {
  ServerErrorException({required super.status, required super.message, super.description});
}

class ComingsoonException extends HttpErrorConnection {
  ComingsoonException({required super.status, required super.message, super.description});
}

class CrashException extends HttpErrorConnection {
  CrashException({required super.status, required super.message, super.description});
}

class EmptyStateException extends HttpErrorConnection {
  EmptyStateException({required super.status, required super.message, super.description});
}

class MaintenanceException extends HttpErrorConnection {
  MaintenanceException({required super.status, required super.message, super.description});
}

class NetworkException extends HttpErrorConnection {
  NetworkException({required super.status, required super.message, super.description});
}

/// Status Code: 999
class UnknownException extends HttpErrorConnection {
  UnknownException({required super.status, required super.message, super.description});
}