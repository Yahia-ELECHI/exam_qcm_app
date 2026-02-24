class LogServiceImpl {
  static Future<void> writeLog(String message) async {
    // Sur le Web : Logger uniquement dans la console
    print(message);
  }

  static Future<void> clearLogs() async {
    // Sur le Web : Rien à faire
  }

  static Future<String> getLogsPath() async {
    return 'Browser console (F12)';
  }

  static Future<String> readLogs() async {
    return 'Logs available in browser console (F12)';
  }
}
