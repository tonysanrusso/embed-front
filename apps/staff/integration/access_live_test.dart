import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:embed_staff/core/api/api_client.dart';
import 'package:embed_staff/features/access/data/access_api_gateway.dart';
import 'package:embed_staff/features/access/domain/model/access_failure.dart';
import 'package:embed_staff/features/access/domain/model/app_version.dart';
import 'package:embed_staff/features/access/domain/model/employee_role.dart';
import 'package:embed_staff/features/access/domain/model/session_cut.dart';
import 'package:flutter_test/flutter_test.dart';

/// El acceso contra el back y el Keycloak reales del entorno local.
///
/// No forma parte de `flutter test`: necesita el back en el 8081, Keycloak en el 8080 y
/// los datos de ejemplo de embed-back cargados. Se lanza a propósito:
///
///     flutter test integration/access_live_test.dart
///
/// Las cuentas y los PIN salen del fichero que deja el cargador de datos de ejemplo; aquí
/// no hay ninguna credencial.
void main() {
  const apiUrl = 'http://localhost:8081';
  const tokenUrl =
      'http://localhost:8080/realms/embed/protocol/openid-connect/token';
  const deviceName = 'Prueba de integración del frontal';
  final sample = jsonDecode(
    File('../../../embed-back/dev/sample-data/output/sample-center.json')
        .readAsStringSync(),
  ) as Map<String, dynamic>;
  final owner = sample['owner'] as Map<String, dynamic>;
  final pins = sample['pins'] as Map<String, dynamic>;
  final http = Dio();

  /// Token de identidad de la dueña, con el cliente de Keycloak que solo existe en local.
  Future<String> identityToken() async {
    final response = await http.post<Map<String, dynamic>>(
      tokenUrl,
      data: {
        'grant_type': 'password',
        'client_id': 'embed-dev',
        'username': owner['email'],
        'password': owner['password'],
      },
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
    return response.data!['access_token'] as String;
  }

  /// Desvincula el dispositivo que crea la prueba, para no dejar rastro en el centro.
  Future<void> unlinkTestDevices() async {
    final sampleDevice = (sample['device'] as Map<String, dynamic>)['token'];
    final session = await http.post<Map<String, dynamic>>(
      '$apiUrl/app/auth/session',
      options: Options(
        headers: {
          'Authorization': 'Bearer ${await identityToken()}',
          'X-Device-Token': sampleDevice,
        },
      ),
    );
    final auth = Options(
      headers: {'Authorization': 'Bearer ${session.data!['accessToken']}'},
    );
    final devices = await http.get<List<dynamic>>(
      '$apiUrl/app/devices',
      options: auth,
    );
    for (final device in devices.data!.cast<Map<String, dynamic>>()) {
      if (device['name'] == deviceName && device['status'] == 'LINKED') {
        await http.delete<void>(
          '$apiUrl/app/devices/${device['id']}',
          options: auth,
        );
      }
    }
  }

  Matcher failsWith(AccessFailureReason reason) =>
      throwsA(isA<AccessFailure>().having((f) => f.reason, 'reason', reason));

  tearDownAll(() async {
    await unlinkTestDevices();
    http.close();
  });

  test('vincular, abrir sesión, entrar con PIN y cortes de sesión', () async {
    final client = ApiClient(baseUrl: apiUrl);
    addTearDown(client.close);
    final gateway = AccessApiGateway(client);
    final cuts = <SessionCut>[];
    final subscription = gateway.sessionCuts.listen(cuts.add);
    addTearDown(subscription.cancel);

    // Antes de que nadie entre, la app pregunta qué versión admite el servidor.
    expect(await gateway.minSupportedVersion(), const AppVersion(1, 0, 0));

    // Una administradora vincula el dispositivo y abre su sesión con su cuenta.
    final identity = await identityToken();
    final deviceToken = await gateway.linkDevice(
      identityToken: identity,
      deviceName: deviceName,
    );
    expect(deviceToken, isNotEmpty);

    final administrator = await gateway.openAdministratorSession(
      identityToken: identity,
      deviceToken: deviceToken,
    );
    expect(administrator.fullName, 'Valeria Quispe');
    expect(administrator.roles, contains(EmployeeRole.admin));

    final center = await gateway.ownCenter();
    expect(center.tradeName, 'Estética Lumière');
    expect(center.suspended, isFalse);
    expect(center.sessionLockMinutes, greaterThan(0));
    // El prefijo de su país, para los teléfonos que se escriben sin él.
    expect(center.phonePrefix, '+51');

    // El resto del equipo entra con su PIN en ese dispositivo.
    gateway.closeSession();
    final roster = await gateway.pinRoster(deviceToken: deviceToken);
    // La pantalla de PIN sabe de qué centro es la tablet sin que nadie haya entrado.
    expect(roster.centerName, center.tradeName);
    final employees = roster.employees;
    final rosa = employees.firstWhere((e) => e.fullName == 'Rosa Mendoza');
    expect(rosa.hasPin, isTrue);

    await expectLater(
      gateway.loginWithPin(
        deviceToken: deviceToken,
        employeeId: rosa.id,
        pin: '0000',
      ),
      failsWith(AccessFailureReason.wrongPin),
    );

    final reception = await gateway.loginWithPin(
      deviceToken: deviceToken,
      employeeId: rosa.id,
      pin: pins['Rosa Mendoza'] as String,
    );
    expect(reception.roles, {EmployeeRole.reception});
    expect((await gateway.ownCenter()).tradeName, 'Estética Lumière');

    // Sin sesión, el back rechaza la operación y avisa del corte.
    gateway.closeSession();
    await expectLater(
      gateway.ownCenter(),
      failsWith(AccessFailureReason.sessionCut),
    );

    // Un token de dispositivo con el formato correcto que ningún centro reconoce.
    await expectLater(
      gateway.pinRoster(deviceToken: 'x' * 43),
      failsWith(AccessFailureReason.sessionCut),
    );

    // Un token de identidad que el back no admite no es una sesión caducada.
    await expectLater(
      gateway.linkDevice(identityToken: 'no-es-un-token', deviceName: 'x'),
      failsWith(AccessFailureReason.identityFailed),
    );

    await pumpEventQueue();
    expect(cuts, containsAll([SessionCut.expired, SessionCut.deviceUnlinked]));
  });
}
