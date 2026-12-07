import 'package:embed_staff/app/shell/app_section.dart';
import 'package:embed_staff/features/access/domain/model/employee_role.dart';
import 'package:flutter_test/flutter_test.dart';

/// Qué secciones tiene cada persona y por cuál empieza, perfil a perfil: atiende o no, y
/// qué lleva del centro (nada, recepción y caja, o lo administra).
void main() {
  test('quien solo atiende tiene su día y empieza por él', () {
    const roles = {EmployeeRole.professional};

    expect(AppSection.of(roles), [
      AppSection.myDay,
      AppSection.agenda,
      AppSection.clients,
      AppSection.settings,
    ]);
    // Su inicio no depende de cuántas atiendan.
    expect(AppSection.startDependsOnTeam(roles), isFalse);
    expect(AppSection.startOf(roles, attendsAlone: false), AppSection.myDay);
    expect(AppSection.startOf(roles, attendsAlone: true), AppSection.myDay);
    // La caja no es suya, ni avisar a las clientas de sus citas.
    expect(AppSection.of(roles), isNot(contains(AppSection.cash)));
    expect(AppSection.of(roles), isNot(contains(AppSection.reminders)));
  });

  for (final desk in [EmployeeRole.reception, EmployeeRole.admin]) {
    test(
      'quien no atiende ($desk) no tiene «Mi día» y empieza por la agenda',
      () {
        final roles = {desk};

        expect(AppSection.of(roles), [
          AppSection.agenda,
          AppSection.reminders,
          AppSection.clients,
          AppSection.cash,
          AppSection.settings,
        ]);
        expect(AppSection.startDependsOnTeam(roles), isFalse);
        expect(
          AppSection.startOf(roles, attendsAlone: false),
          AppSection.agenda,
        );
        expect(
          AppSection.startOf(roles, attendsAlone: true),
          AppSection.agenda,
        );
      },
    );

    test(
      'quien atiende y lleva el mostrador ($desk) empieza por su día solo si '
      'es la única que atiende',
      () {
        final roles = {desk, EmployeeRole.professional};

        expect(AppSection.of(roles).first, AppSection.myDay);
        expect(AppSection.of(roles), contains(AppSection.cash));
        expect(AppSection.startDependsOnTeam(roles), isTrue);
        // Sola, su día es el del centro.
        expect(AppSection.startOf(roles, attendsAlone: true), AppSection.myDay);
        // Con más profesionales, la agenda: ahí ve llegar a las clientas de todas.
        expect(
          AppSection.startOf(roles, attendsAlone: false),
          AppSection.agenda,
        );
      },
    );
  }
}
