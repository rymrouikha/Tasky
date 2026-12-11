import 'dart:io';

import 'package:flutter/widgets.dart';

/// The image to show for a stored avatar path.
///
/// Bundled assets (`assets/...`) use [AssetImage]; a path copied into the app
/// documents folder uses [FileImage]. A missing file returns null so the
/// caller can fall back to the initials.
ImageProvider? avatarImage(String? path) {
  if (path == null || path.isEmpty) return null;
  if (path.startsWith('assets/')) return AssetImage(path);
  final file = File(path);
  return file.existsSync() ? FileImage(file) : null;
}
