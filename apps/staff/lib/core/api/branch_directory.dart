import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'api_client.dart';

/// La sede del centro y su hora local.
///
/// Todas las horas de la app son las de la sede, nunca las de la tablet. En el MVP hay una
/// sola sede en la interfaz: la primera activa. Se consulta una vez y la comparten los
/// adaptadores de todas las funcionalidades.
class BranchDirectory {
  BranchDirectory(this._client) {
    if (!_zonesLoaded) {
      tz_data.initializeTimeZones();
      _zonesLoaded = true;
    }
  }

  static bool _zonesLoaded = false;

  final ApiClient _client;
  Branch? _main;

  Future<Branch> main() async {
    final known = _main;
    if (known != null) {
      return known;
    }
    final branches = await _client.send(
      (api) => api.getAppBranchesApi().listBranches(),
    );
    final branch = branches.firstWhere((branch) => branch.active);
    return _main = Branch(branch.id, tz.getLocation(branch.timezone));
  }
}

class Branch {
  const Branch(this.id, this.location);

  final String id;
  final tz.Location location;

  /// El momento actual en la sede.
  tz.TZDateTime now() => tz.TZDateTime.now(location);

  /// Los minutos desde la medianoche de la sede a los que cae un instante.
  int minuteOfDay(DateTime instant) {
    final local = tz.TZDateTime.from(instant, location);
    return local.hour * 60 + local.minute;
  }

  /// Un instante como se lee en el reloj de la sede: su día y su hora, sin zona.
  DateTime wallClock(DateTime instant) {
    final local = tz.TZDateTime.from(instant, location);
    return DateTime(
      local.year,
      local.month,
      local.day,
      local.hour,
      local.minute,
    );
  }

  /// El instante al que corresponde un día y una hora del reloj de la sede.
  DateTime instantOf(DateTime wallClock) => tz.TZDateTime(
    location,
    wallClock.year,
    wallClock.month,
    wallClock.day,
    wallClock.hour,
    wallClock.minute,
  ).toUtc();

  /// Un día sin hora tal y como lo espera el contrato: `AAAA-MM-DD`.
  static String dateText(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';
}
