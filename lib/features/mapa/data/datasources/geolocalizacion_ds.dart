import 'package:geolocator/geolocator.dart';
import '../../domain/entities/coordenada.dart';

abstract class GeolocalizacionDataSource {
  Future<Coordenada> getUbicacionActual();
  Stream<Coordenada> watchUbicacionActual();
  Future<bool> checkPermissions();
  Future<bool> requestPermissions();
}

class GeolocalizacionDataSourceImpl implements GeolocalizacionDataSource {
  @override
  Future<Coordenada> getUbicacionActual() async {
    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    return Coordenada(
      latitud: position.latitude,
      longitud: position.longitude,
    );
  }

  @override
  Stream<Coordenada> watchUbicacionActual() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).map((position) => Coordenada(
          latitud: position.latitude,
          longitud: position.longitude,
        ));
  }

  @override
  Future<bool> checkPermissions() async {
    LocationPermission permission = await Geolocator.checkPermission();
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  @override
  Future<bool> requestPermissions() async {
    LocationPermission permission = await Geolocator.requestPermission();
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }
}
