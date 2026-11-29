import '../model/app_version.dart';

/// La app tal y como está instalada en el dispositivo.
abstract interface class InstalledApp {
  /// La versión con la que se compiló.
  Future<AppVersion> version();
}
