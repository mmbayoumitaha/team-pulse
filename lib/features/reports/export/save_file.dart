import 'save_file_io.dart' if (dart.library.js_interop) 'save_file_web.dart';

/// Writes an export and says where it went, in words the member can act on.
///
/// Web downloads it to the browser's downloads; everywhere else it lands in
/// the app's documents folder and the path comes back.
Future<String> saveExport({
  required String fileName,
  required String contents,
}) => saveTextFile(fileName: fileName, contents: contents);
