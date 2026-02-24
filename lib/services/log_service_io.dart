import 'dart:io';
import 'package:path_provider/path_provider.dart';

class LogServiceImpl {
  static Future<void> writeLog(String message) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/exam_qcm_logs.txt');
      
      final timestamp = DateTime.now().toString();
      await file.writeAsString('[$timestamp] $message\n', mode: FileMode.append);
      
      print(message);
    } catch (e) {
      print('Error writing log: $e');
    }
  }

  static Future<void> clearLogs() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/exam_qcm_logs.txt');
      
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      print('Error clearing logs: $e');
    }
  }

  static Future<String> getLogsPath() async {
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/exam_qcm_logs.txt';
  }

  static Future<String> readLogs() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/exam_qcm_logs.txt');
      
      if (await file.exists()) {
        return await file.readAsString();
      }
      return 'No logs found';
    } catch (e) {
      return 'Error reading logs: $e';
    }
  }
}
