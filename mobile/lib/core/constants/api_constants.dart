class ApiConstants {
  ApiConstants._();

  // Change this to your deployed Railway URL in production
  static const String baseUrl = 'http://10.0.2.2:8000'; // Android emulator
  // static const String baseUrl = 'http://localhost:8000'; // iOS simulator
  // static const String baseUrl = 'https://your-app.railway.app'; // Production

  static const String wsUrl = 'ws://10.0.2.2:8000/ws/detect';

  // Endpoints
  static const String detectImage = '/detect/image';
  static const String detectFrame = '/detect/frame';
  static const String modelInfo   = '/detect/model/info';
  static const String health      = '/health';

  // Timeouts
  static const int connectTimeoutSeconds = 10;
  static const int receiveTimeoutSeconds = 30;

  // Detection
  static const double defaultConfidence = 0.5;
}