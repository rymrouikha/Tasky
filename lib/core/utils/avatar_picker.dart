import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Lets the user pick a photo from the gallery and copies it into the app's
/// documents folder. Returns the new path, or null when the user cancels.
///
/// The path is what `AppUser.avatarAsset` stores; no photo is uploaded to the
/// network (Firebase Storage is out of Sprint 1).
Future<String?> pickAvatar(String prefix) async {
  final picked = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 512,
    maxHeight: 512,
    imageQuality: 82,
  );
  if (picked == null) return null;

  final documents = await getApplicationDocumentsDirectory();
  final folder = Directory(p.join(documents.path, 'avatars'));
  await folder.create(recursive: true);

  final extension = p.extension(picked.path).isEmpty
      ? '.jpg'
      : p.extension(picked.path);
  final target = p.join(
    folder.path,
    '$prefix-${DateTime.now().millisecondsSinceEpoch}$extension',
  );
  await File(picked.path).copy(target);
  return target;
}
