abstract class Failure {
  final String message;
  const Failure(this.message);
}

class ServerFailure extends Failure {
  ServerFailure([String message = 'Server error']) : super(message);
}

class CacheFailure extends Failure {
  CacheFailure([String message = 'Cache failure']) : super(message);
}

class GeoFailure extends Failure {
  GeoFailure([String message = 'Geo error']) : super(message);
}

class LocationFailure extends Failure {
  LocationFailure([String message = 'Location error']) : super(message);
}
