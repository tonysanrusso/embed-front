import 'dart:math' as math;

import 'package:embed_api/embed_api.dart' as dto;

import '../../../core/api/api_client.dart';
import '../domain/model/list_order.dart';
import '../domain/model/settings_failure.dart';
import '../domain/model/team_member.dart';
import '../domain/port/team_gateway.dart';
import 'settings_guard.dart';

/// El equipo, contra la API de la app.
class TeamApiGateway implements TeamGateway {
  const TeamApiGateway(this._client);

  final ApiClient _client;

  static const _reasons = {
    'ERR-CORE-400': SettingsFailureReason.invalid,
    'ERR-STF-4221': SettingsFailureReason.invalid,
    'ERR-STF-4224': SettingsFailureReason.invalid,
    'ERR-STF-409': SettingsFailureReason.emailTaken,
    'ERR-STF-4222': SettingsFailureReason.lastAdmin,
    'ERR-STF-4223': SettingsFailureReason.documentInvalid,
    'ERR-STF-4225': SettingsFailureReason.hasAppointments,
    'ERR-STF-4091': SettingsFailureReason.pinTaken,
    'ERR-LVL-409': SettingsFailureReason.levelNameTaken,
    'ERR-LVL-4221': SettingsFailureReason.levelInUse,
  };

  static const _roles = {
    TeamRole.professional: dto.EmployeeRole.PROFESSIONAL,
    TeamRole.reception: dto.EmployeeRole.RECEPTION,
    TeamRole.admin: dto.EmployeeRole.ADMIN,
  };

  @override
  Future<TeamSheet> sheet() => guardSettings(() async {
    final employees = await _client.send(
      (api) => api.getAppEmployeesApi().listEmployees(),
    );
    final levels = await _client.send(
      (api) => api.getAppEmployeesApi().listEmployeeLevels(active: true),
    );
    // Los documentos de una persona son los mismos para una clienta que para una empleada.
    final kinds = await _client.send(
      (api) => api.getAppClientsApi().listClientDocumentTypes(),
    );
    return TeamSheet(
      members: [for (final employee in employees) _member(employee)],
      levels: [
        for (final level in levels) TeamLevel(id: level.id, name: level.name),
      ],
      documentKinds: [
        for (final kind in kinds)
          DocumentKind(
            code: kind.code,
            name: kind.name,
            digitsOnly: kind.digitsOnly,
          ),
      ],
    );
  });

  @override
  Future<TeamMember> add(TeamMemberData data) => guardSettings(() async {
    final created = await _client.send(
      (api) => api.getAppEmployeesApi().createEmployee(
        employeeCreateRequest: dto.EmployeeCreateRequest(
          fullName: data.fullName,
          roles: _dtoRoles(data),
          identityDocumentType: data.documentType,
          identityDocumentNumber: data.documentNumber,
          phone: data.phone,
          email: data.email,
          licenseNumber: data.licenseNumber,
          levelId: data.levelId,
          color: data.color,
          clinicalPermission: data.clinicalPermission,
          schedulingPermission: data.schedulingPermission,
          chargingPermission: data.chargingPermission,
        ),
      ),
    );
    return _member(created);
  }, reasons: _reasons);

  @override
  Future<TeamMember> save(String id, TeamMemberData data) =>
      guardSettings(() async {
        final saved = await _client.send(
          (api) => api.getAppEmployeesApi().updateEmployee(
            id: id,
            employeeUpdateRequest: dto.EmployeeUpdateRequest(
              fullName: data.fullName,
              roles: _dtoRoles(data),
              identityDocumentType: data.documentType,
              identityDocumentNumber: data.documentNumber,
              phone: data.phone,
              email: data.email,
              licenseNumber: data.licenseNumber,
              levelId: data.levelId,
              color: data.color,
              clinicalPermission: data.clinicalPermission,
              schedulingPermission: data.schedulingPermission,
              chargingPermission: data.chargingPermission,
              active: data.active,
            ),
          ),
        );
        return _member(saved);
      }, reasons: _reasons);

  @override
  Future<void> setPin(String id, String pin) => guardSettings(
    () => _client.send(
      (api) => api.getAppEmployeesApi().setEmployeePin(
        id: id,
        employeePinRequest: dto.EmployeePinRequest(pin: pin),
      ),
    ),
    reasons: _reasons,
  );

  @override
  Future<Set<String>> servicesOf(String id) => guardSettings(() async {
    final services = await _client.send(
      (api) => api.getAppCatalogApi().getEmployeeServices(id: id),
    );
    return services.serviceIds.toSet();
  }, reasons: _reasons);

  @override
  Future<Set<String>> setServices(String id, Set<String> serviceIds) =>
      guardSettings(() async {
        final services = await _client.send(
          (api) => api.getAppCatalogApi().setEmployeeServices(
            id: id,
            employeeServicesRequest: dto.EmployeeServicesRequest(
              serviceIds: serviceIds,
            ),
          ),
        );
        return services.serviceIds.toSet();
      }, reasons: const {'ERR-CAT-4222': SettingsFailureReason.invalid});

  @override
  Future<void> addLevel(String name) => guardSettings(() async {
    final all = await _allLevels();
    // Un nivel quitado conserva su nombre: añadirlo otra vez es volver a usarlo.
    final retired = all
        .where((level) => level.name.toLowerCase() == name.toLowerCase())
        .where((level) => !level.active)
        .firstOrNull;
    if (retired != null) {
      await _putLevel(retired, name: name, active: true);
      return;
    }
    final highest = all.fold(0, (top, level) => math.max(top, level.sortOrder));
    await _client.send(
      (api) => api.getAppEmployeesApi().createEmployeeLevel(
        employeeLevelRequest: dto.EmployeeLevelRequest(
          name: name,
          sortOrder: math.min(highest + 1, 999),
        ),
      ),
    );
  }, reasons: _reasons);

  @override
  Future<void> renameLevel(String id, String name) => guardSettings(
    () async => _putLevel(await _level(id), name: name, active: true),
    reasons: _reasons,
  );

  @override
  Future<void> moveLevel(String id, int step) => guardSettings(() async {
    final levels = [
      for (final level in await _allLevels())
        if (level.active) level,
    ];
    final next = moved(
      levels,
      levels.indexWhere((level) => level.id == id),
      step,
    );
    // Cada uno a su puesto: solo se guardan los que cambian.
    for (final (index, level) in next.indexed) {
      if (level.sortOrder != index + 1) {
        await _putLevel(
          level,
          name: level.name,
          active: true,
          sortOrder: index + 1,
        );
      }
    }
  }, reasons: _reasons);

  @override
  Future<void> removeLevel(String id) => guardSettings(() async {
    final level = await _level(id);
    await _putLevel(level, name: level.name, active: false);
  }, reasons: _reasons);

  @override
  Future<int> upcomingAppointments(String id) => guardSettings(() async {
    final found = await _client.send(
      (api) =>
          api.getAppAgendaReviewApi().getAppointmentHandover(employeeId: id),
    );
    return found.appointments;
  });

  @override
  Future<HandoverResult> handOver(String fromId, TeamMember to) =>
      guardSettings(() async {
        final done = await _client.send(
          (api) => api.getAppAgendaReviewApi().handOverAppointments(
            handoverRequest: dto.HandoverRequest(
              fromEmployeeId: fromId,
              toEmployeeId: to.id,
            ),
          ),
        );
        return HandoverResult(
          toName: to.data.fullName,
          moved: done.moved,
          left: [
            for (final left in done.left)
              HandoverLeft(
                // Se enseña en la hora de quien mira.
                at: left.appointment.startsAt.toLocal(),
                clientName: left.appointment.client?.fullName,
                message: left.message,
              ),
          ],
        );
      }, reasons: _reasons);

  Future<List<dto.EmployeeLevelResponse>> _allLevels() =>
      _client.send((api) => api.getAppEmployeesApi().listEmployeeLevels());

  Future<dto.EmployeeLevelResponse> _level(String id) async =>
      (await _allLevels()).firstWhere((level) => level.id == id);

  /// Un nivel se guarda entero: lo que no cambia se reenvía como está.
  Future<void> _putLevel(
    dto.EmployeeLevelResponse level, {
    required String name,
    required bool active,
    int? sortOrder,
  }) => _client.send(
    (api) => api.getAppEmployeesApi().updateEmployeeLevel(
      id: level.id,
      employeeLevelRequest: dto.EmployeeLevelRequest(
        name: name,
        sortOrder: sortOrder ?? level.sortOrder,
        active: active,
      ),
    ),
  );

  static Set<dto.EmployeeRole> _dtoRoles(TeamMemberData data) => {
    for (final role in data.roles) _roles[role]!,
  };

  static TeamMember _member(dto.EmployeeResponse employee) => TeamMember(
    id: employee.id,
    pinSet: employee.pinSet,
    data: TeamMemberData(
      fullName: employee.fullName,
      roles: {
        for (final entry in _roles.entries)
          if (employee.roles.contains(entry.value)) entry.key,
      },
      email: employee.email,
      phone: employee.phone,
      documentType: employee.identityDocumentType,
      documentNumber: employee.identityDocumentNumber,
      licenseNumber: employee.licenseNumber,
      levelId: employee.levelId,
      color: employee.color?.toUpperCase(),
      clinicalPermission: employee.clinicalPermission,
      schedulingPermission: employee.schedulingPermission,
      chargingPermission: employee.chargingPermission,
      active: employee.active,
    ),
  );
}
