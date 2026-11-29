import 'package:connectivity_plus/connectivity_plus.dart';

/// Detecta si hay red (Wi-Fi o datos). Ojo: tener red no garantiza tener internet,
/// por eso AppState también maneja los errores de las peticiones.
class ConnectivityService {
  final Connectivity _connectivity = Connectivity();

  Future<bool> isOnline() async => _hasNetwork(await _connectivity.checkConnectivity());

  Stream<bool> get onChange => _connectivity.onConnectivityChanged.map(_hasNetwork);

  bool _hasNetwork(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);
}
