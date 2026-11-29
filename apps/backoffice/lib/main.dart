import 'package:flutter/widgets.dart';

import 'app/composition.dart';
import 'core/config/panel_config.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(composePanel(PanelConfig.fromEnvironment));
}
