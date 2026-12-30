import 'package:flutter/foundation.dart';

import 'app_repository_base.dart';
import 'app_repository_web.dart' if (dart.library.io) 'app_repository_io.dart';

export 'app_repository_base.dart';

final AppRepository appRepository =
    kIsWeb ? DummyRepository() : createLocalRepository();
