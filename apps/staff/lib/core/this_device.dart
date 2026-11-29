import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// En qué se está usando la app: la tablet del centro, o un ordenador con la versión web.
enum ThisDevice { tablet, computer }

/// Los tests ponen el suyo.
final thisDeviceProvider = Provider<ThisDevice>(
  (ref) => kIsWeb ? ThisDevice.computer : ThisDevice.tablet,
);
