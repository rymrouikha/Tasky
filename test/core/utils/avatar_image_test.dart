import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/core/utils/avatar_image.dart';

void main() {
  test('avatarImage returns null for an empty path or a missing file', () {
    expect(avatarImage(null), isNull);
    expect(avatarImage(''), isNull);
    expect(avatarImage('/does/not/exist.jpg'), isNull);
  });

  test('avatarImage keeps bundled assets as AssetImage', () {
    expect(
      avatarImage('assets/images/branding/logo_light.svg'),
      isA<AssetImage>(),
    );
  });

  test('avatarImage uses FileImage for an existing picked photo', () async {
    final file = File(
      '${Directory.systemTemp.path}/tasky-avatar-${DateTime.now().microsecondsSinceEpoch}.jpg',
    );
    await file.writeAsBytes([0xFF, 0xD8, 0xFF]);
    addTearDown(() => file.delete());

    expect(avatarImage(file.path), isA<FileImage>());
  });
}
