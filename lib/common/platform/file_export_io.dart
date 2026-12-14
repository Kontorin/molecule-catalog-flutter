import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'export_result.dart';

Future<ExportResult> exportTextFile(String fileName, String content) async {
  try {
    final directory =
        await getDownloadsDirectory() ??
        await getApplicationDocumentsDirectory();
    await directory.create(recursive: true);
    final dot = fileName.lastIndexOf('.');
    final stem = dot > 0 ? fileName.substring(0, dot) : fileName;
    final extension = dot > 0 ? fileName.substring(dot) : '';
    final timestamp = DateTime.now().microsecondsSinceEpoch;
    var suffix = 0;
    File file;
    do {
      final name =
          '${stem}_$timestamp${suffix == 0 ? '' : '_$suffix'}$extension';
      file = File('${directory.path}${Platform.pathSeparator}$name');
      suffix++;
    } while (await file.exists());
    await file.writeAsString(content, encoding: utf8);
    return SavedTo(file.path);
  } on MissingPluginException {
    return const NotSupported();
  } on UnsupportedError {
    return const NotSupported();
  } on FileSystemException catch (error) {
    return ExportFailed(error.message);
  } catch (error) {
    return ExportFailed(error.toString());
  }
}
