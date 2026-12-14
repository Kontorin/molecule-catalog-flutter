import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'export_result.dart';

Future<ExportResult> exportTextFile(String fileName, String content) async {
  String? objectUrl;
  try {
    final blob = web.Blob(
      [content.toJS].toJS,
      web.BlobPropertyBag(type: 'application/json;charset=utf-8'),
    );
    objectUrl = web.URL.createObjectURL(blob);
    final anchor = web.HTMLAnchorElement()
      ..href = objectUrl
      ..download = fileName;
    web.document.body?.appendChild(anchor);
    try {
      anchor.click();
    } finally {
      anchor.remove();
    }
    return const Downloaded();
  } on UnsupportedError {
    return const NotSupported();
  } catch (error) {
    return ExportFailed(error.toString());
  } finally {
    final url = objectUrl;
    if (url != null) {
      Future<void>.delayed(
        const Duration(seconds: 1),
        () => web.URL.revokeObjectURL(url),
      );
    }
  }
}
