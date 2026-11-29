import 'package:embed_staff/app/shell/app_section.dart';
import 'package:embed_staff/features/access/domain/model/employee_role.dart';
import 'package:flutter_test/flutter_test.dart';

/// Qué secciones tiene cada persona y por cuál empieza, según sus roles.
void main() {
  test('la profesional tiene su día y empieza por él', () {
    const roles = {EmployeeRole.professional};

    expect(AppSection.of(roles), [
      AppSection.myDay,
      AppSection.agenda,
      AppSection.clients,
      AppSection.settings,
    ]);
    expect(AppSection.startOf(roles), AppSection.myDay);
    // La caja no es suya, ni avisar a las clientas de sus citas.
    expect(AppSection.of(roles), isNot(contains(AppSection.cash)));
    expect(AppSection.of(roles), isNot(contains(AppSection.reminders)));
  });

  test(
    'recepción no tiene «Mi día», lleva la caja y empieza por la agenda',
    () {
      const roles = {EmployeeRole.reception};

      expect(AppSection.of(roles), [
        AppSection.agenda,
        AppSection.reminders,
        AppSection.clients,
        AppSection.cash,
        AppSection.settings,
      ]);
      expect(AppSection.startOf(roles), AppSection.agenda);
    },
  );

  test('la dueña que también atiende lleva la agenda y tiene su día', () {
    const roles = {EmployeeRole.admin, EmployeeRole.professional};

    expect(AppSection.of(roles).first, AppSection.myDay);
    expect(AppSection.startOf(roles), AppSection.agenda);
  });
}
