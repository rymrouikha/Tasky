/// Public entry point of the data layer. Screens and state classes import:
///
/// ```dart
/// import 'package:tasky/data/data.dart';
/// ```
///
/// It exposes the models, the repository INTERFACES, the container and a few
/// helpers. The in-memory implementations stay private to the data layer.
library;

export 'app_repositories.dart';

export 'package:tasky/core/constants/app_constants.dart';

export 'models/models.dart';
export 'phone_number.dart';
export 'repositories/repositories.dart';
export 'seed/seed_data.dart' show SeedData;
