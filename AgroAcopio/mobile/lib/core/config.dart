/// Configuración de compilación de la app.
///
/// La URL del servidor se puede cambiar sin tocar el código:
/// `flutter run --dart-define=AGRO_API_URL=http://192.168.1.10:8090`
///
/// Además, la app guarda la última dirección que funcionó y permite cambiarla
/// desde la pantalla de identificación, sin recompilar el APK.
class AppConfig {
  AppConfig._();

  /// Puerta de enlace del emulador de Android hacia la máquina anfitriona.
  static const String apiUrl = String.fromEnvironment(
    'AGRO_API_URL',
    defaultValue: 'http://10.0.2.2:8090',
  );

  static const int puertoServidor = 8090;

  /// Direcciones que se prueban al arrancar cuando no hay ninguna guardada.
  static const List<String> servidoresCandidatos = [
    apiUrl,
    'http://10.0.2.2:8090',
    'http://127.0.0.1:8090',
  ];

  static const String nombreApp = 'AgroAcopio';
  static const int maxFotosAnuncio = 3;
  static const Duration intervaloRevision = Duration(seconds: 25);
  static const Duration esperaReintento = Duration(milliseconds: 700);
}
