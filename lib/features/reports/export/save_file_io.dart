import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Desktop and mobile: the app's documents folder, which is the one place the
/// member can find again without hunting through a sandbox.
Future<String> saveTextFile({
  required String fileName,
  required String contents,
}) async {
  final directory = await getApplicationDocumentsDirectory();
  final file = File('${directory.path}${Platform.pathSeparator}$fileName');
  await file.writeAsString(contents, flush: true);
  return file.path;
}
