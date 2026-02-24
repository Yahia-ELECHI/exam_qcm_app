// Import conditionnel selon la plateforme
import 'log_service_io.dart' if (dart.library.html) 'log_service_web.dart';

class LogService {
  static Future<void> writeLog(String message) async {
    await LogServiceImpl.writeLog(message);
  }

  static Future<void> clearLogs() async {
    await LogServiceImpl.clearLogs();
  }

  static Future<String> getLogsPath() async {
    return await LogServiceImpl.getLogsPath();
  }

  static Future<String> readLogs() async {
    return await LogServiceImpl.readLogs();
  }
}
