import 'dart:io';

import 'package:flutter/widgets.dart';

Widget? buildPhotoImage(String path) {
  final file = File(path);
  if (!file.existsSync()) return null;
  return Image.file(file);
}
