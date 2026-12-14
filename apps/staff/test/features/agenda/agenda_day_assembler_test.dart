import 'package:embed_api/embed_api.dart' as dto;
import 'package:embed_staff/features/agenda/data/agenda_day_assembler.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_entry_state.dart';
import 'package:embed_staff/features/agenda/domain/model/day_opening.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_day.dart';
import 'package:embed_staff/features/agenda/domain/model/minute_span.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// La composición de un día a partir de respuestas con la forma real de la API.
void main() {
  tz_data.initializeTimeZones();

  const carla = '01a1eb20-0312-71ff-82d3-1c5177a5d9a8';
  const marta = '01a1eb20-03bf-7107-b259-ccafb11b692d';
  const rosa = '01a1eb20-02d6-734e-ab22-22767cd0fd5a';
  const facial = '01a1eb20-1111-7000-8000-000000000001';
  final wednesday = DateTime.utc(2026, 11, 18);

  Map<String, dynamic> line({
    required String id,
    required String professional,
    required String start,
    required String end,
    String status = 'PENDING',
    List<Map<String, dynamic>> phases = const [],
    bool? unbooked,
    String? variant,
    String? room,
    String? roomId,
    String? actualEnd,
  }) => {
    'id': id,
    'serviceId': facial,
    'variantName': ?variant,
    'roomName': ?room,
    'roomId': ?roomId,
    'professionalId': professional,
    'equipmentIds': <String>[],
    'plannedStart': start,
    'plannedEnd': end,
    'cleanupMinutes': 10,
    'price': 120.0,
    'priceSource': 'BASE',
    'depositAmount': 0,
    'status': status,
    'phases': phases,
    'requiresConsent': false,
    'unbooked': ?unbooked,
    'actualEnd': ?actualEnd,
  };

  Map<String, dynamic> appointment({
    required String visit,
    required List<Map<String, dynamic>> lines,
    String payment = 'UNPAID',
    String? client,
  }) => {
    'id': '01a1eb20-2222-7000-8000-000000000001',
    'branchId': '01a1eb1f-f90d-71f7-ba3f-7963d50c515b',
    'client': ?(client == null
        ? null
        : {
            'id': 'c',
            'fullName': client,
            'tags': [
              {'id': 't1', 'name': 'Sensible al dolor', 'active': false},
              {'id': 't2', 'name': 'VIP', 'color': '#C9A227', 'active': true},
            ],
          }),
    'origin': 'BOOKED',
    'visitStatus': visit,
    'paymentStatus': payment,
    'startsAt': lines.first['plannedStart'],
    'endsAt': lines.last['plannedEnd'],
    // El centro pide 24 horas de antelación para cancelar.
    'lateCancellationFrom': DateTime.parse(
      lines.first['plannedStart'] as String,
    ).subtract(const Duration(hours: 24)).toIso8601String(),
    'currency': 'PEN',
    'totalAmount': 120.0,
    'depositRequired': 0,
    'lines': lines,
  };

  dto.WorkDayResponse workDay(
    String employee,
    String status, [
    String? from,
    String? to,
  ]) => dto.WorkDayResponse.fromJson({
    'employeeId': employee,
    'date': '2026-11-18',
    'status': status,
    'segments': [
      if (from != null) {'startsAt': from, 'endsAt': to},
    ],
  });

  final assembler = AgendaDayAssembler(
    day: wednesday,
    location: tz.getLocation('America/Lima'),
  );

  final schedule = assembler.assemble(
    professionals: [
      dto.ProfessionalResponse.fromJson({
        'id': carla,
        'fullName': 'Carla Rojas',
        'color': '#2E86AB',
      }),
      dto.ProfessionalResponse.fromJson({
        'id': marta,
        'fullName': 'Marta Díaz',
        'color': null,
      }),
    ],
    workDays: [
      workDay(carla, 'WORKING', '09:00', '18:00'),
      workDay(marta, 'DAY_OFF'),
      workDay(rosa, 'WORKING', '09:00', '14:00'),
    ],
    services: [
      dto.ServiceSummaryResponse.fromJson({
        'id': facial,
        'categoryId': '01a1eb20-3333-7000-8000-000000000001',
        'name': 'Limpieza facial profunda',
        'basePrice': 120.0,
        'currency': 'PEN',
        'hasVariants': false,
        'phased': false,
        'walkInAllowed': true,
        'active': true,
      }),
    ],
    appointments: [
      // Las 15:00 UTC son las 10:00 en Lima.
      dto.AppointmentResponse.fromJson(
        appointment(
          visit: 'CONFIRMED',
          client: 'Ana Torres Vega',
          lines: [
            line(
              id: 'l1',
              professional: carla,
              start: '2026-11-18T15:00:00Z',
              end: '2026-11-18T16:30:00Z',
              phases: [
                {
                  'type': 'WORK',
                  'startsAt': '2026-11-18T15:00:00Z',
                  'endsAt': '2026-11-18T15:30:00Z',
                },
                {
                  'type': 'WAIT',
                  'startsAt': '2026-11-18T15:30:00Z',
                  'endsAt': '2026-11-18T16:00:00Z',
                },
                {
                  'type': 'WORK',
                  'startsAt': '2026-11-18T16:00:00Z',
                  'endsAt': '2026-11-18T16:30:00Z',
                },
              ],
            ),
            line(
              id: 'l-extra',
              professional: carla,
              start: '2026-11-18T16:30:00Z',
              end: '2026-11-18T16:45:00Z',
              unbooked: true,
            ),
          ],
        ),
      ),
      dto.AppointmentResponse.fromJson(
        appointment(
          visit: 'IN_PROGRESS',
          lines: [
            line(
              id: 'l2',
              variant: 'Con extracción',
              room: 'Cabina 2',
              professional: marta,
              start: '2026-11-18T14:00:00Z',
              end: '2026-11-18T14:45:00Z',
              status: 'IN_PROGRESS',
            ),
          ],
        ),
      ),
      dto.AppointmentResponse.fromJson(
        appointment(
          visit: 'CANCELLED_LATE',
          client: 'Cancelada',
          lines: [
            line(
              id: 'l3',
              professional: carla,
              start: '2026-11-18T20:00:00Z',
              end: '2026-11-18T21:00:00Z',
            ),
          ],
        ),
      ),
    ],
    blocks: [
      dto.EmployeeBlockResponse.fromJson({
        'id': '01a1eb20-4444-7000-8000-000000000001',
        'employeeId': carla,
        'startsAt': '2026-11-18T17:00:00Z',
        'endsAt': '2026-11-18T18:00:00Z',
        'reason': 'Formación',
      }),
    ],
    branchDay: dto.BranchDayResponse.fromJson({
      'date': '2026-11-18',
      'status': 'OPEN',
      'ownHours': true,
      'occasion': 'Campaña de Navidad',
      'slots': [
        {'opensAt': '09:00', 'closesAt': '13:00'},
        {'opensAt': '15:00', 'closesAt': '20:00'},
      ],
    }),
    // De la primera cita, que aún no ha llegado, no cuenta aunque viniera.
    awaitingConsent: const {'l1'},
  );

  test(
    'a quien ya ha llegado y le falta la firma se le marca en su servicio',
    () {
      final day = assembler.assemble(
        professionals: [
          dto.ProfessionalResponse.fromJson({
            'id': carla,
            'fullName': 'Carla Rojas',
          }),
        ],
        workDays: [workDay(carla, 'WORKING', '09:00', '18:00')],
        services: const [],
        appointments: [
          dto.AppointmentResponse.fromJson(
            appointment(
              visit: 'ARRIVED',
              lines: [
                line(
                  id: 'sin-firma',
                  professional: carla,
                  start: '2026-11-18T15:00:00Z',
                  end: '2026-11-18T15:30:00Z',
                ),
                line(
                  id: 'sin-nada-que-firmar',
                  professional: carla,
                  start: '2026-11-18T15:30:00Z',
                  end: '2026-11-18T16:00:00Z',
                ),
              ],
            ),
          ),
        ],
        blocks: const [],
        branchDay: dto.BranchDayResponse.fromJson({
          'date': '2026-11-18',
          'status': 'OPEN',
          'ownHours': false,
          'slots': [
            {'opensAt': '09:00', 'closesAt': '18:00'},
          ],
        }),
        awaitingConsent: const {'sin-firma'},
      );

      expect(
        {
          for (final entry in day.columns.single.entries)
            entry.lineId: entry.state,
        },
        {
          'sin-firma': AgendaEntryState.toSign,
          'sin-nada-que-firmar': AgendaEntryState.arrived,
        },
      );
    },
  );

  test(
    'las columnas son las profesionales con turno o con algo en su agenda',
    () {
      // Marta libra pero atiende a una clienta; Rosa trabaja, pero no es profesional.
      expect(schedule.columns.map((c) => c.professional.fullName), [
        'Carla Rojas',
        'Marta Díaz',
      ]);
      expect(schedule.columns.first.shifts, [
        const MinuteSpan(9 * 60, 18 * 60),
      ]);
      expect(schedule.columns.last.shifts, isEmpty);
      expect(schedule.columns.first.professional.color, 0xFF2E86AB);
      expect(schedule.columns.last.professional.color, isNull);
    },
  );

  test(
    'las horas se pasan a la hora de la sede y los servicios llevan su nombre',
    () {
      final entry = schedule.columns.first.entries.single;

      expect(entry.span, const MinuteSpan(10 * 60, 11 * 60 + 30));
      expect(entry.serviceName, 'Limpieza facial profunda');
      expect(entry.clientName, 'Ana Torres Vega');
      expect(entry.state, AgendaEntryState.confirmed);
      expect(entry.waits, [const MinuteSpan(10 * 60 + 30, 11 * 60)]);
    },
  );

  test(
    'la clienta de la cita lleva sus etiquetas, con su color como se pinta',
    () {
      final ana = schedule.appointments.firstWhere(
        (appointment) => appointment.clientName == 'Ana Torres Vega',
      );
      // También la que el centro ya no ofrece: quien la tiene la conserva.
      expect(ana.clientTags, [
        (name: 'Sensible al dolor', color: null),
        (name: 'VIP', color: 0xFFC9A227),
      ]);
    },
  );

  test('la cita dice desde cuándo cancelarla cuenta como falta, en la hora de '
      'la sede', () {
    final ana = schedule.appointments.firstWhere(
      (appointment) => appointment.clientName == 'Ana Torres Vega',
    );
    // Es el 18 a las 10:00 de Lima, y el centro pide 24 horas.
    expect(ana.lateCancelFrom, DateTime(2026, 11, 17, 10));
    expect(ana.lateNoticeHours, 24);
    expect(ana.cancelsLate(DateTime(2026, 11, 17, 9, 30)), isFalse);
    expect(ana.cancelsLate(DateTime(2026, 11, 17, 10, 30)), isTrue);
  });

  test(
    'un servicio cubierto por un consentimiento de otro día lo lleva, con sus '
    'días en la fecha de la sede',
    () {
      final covered = assembler.assemble(
        professionals: [
          dto.ProfessionalResponse.fromJson({
            'id': carla,
            'fullName': 'Carla Rojas',
          }),
        ],
        workDays: [workDay(carla, 'WORKING', '09:00', '18:00')],
        services: const [],
        appointments: [
          dto.AppointmentResponse.fromJson(
            appointment(
              visit: 'ARRIVED',
              client: 'Ana Torres Vega',
              lines: [
                {
                  ...line(
                    id: 'l1',
                    professional: carla,
                    start: '2026-11-18T15:00:00Z',
                    end: '2026-11-18T16:00:00Z',
                  ),
                  'consentCover': {
                    'documentId': 'doc-1',
                    // Las 04:30 UTC del día 4 son las 23:30 del día 3 en Lima.
                    'signedAt': '2026-11-04T04:30:00Z',
                    'validUntil': '2027-11-03',
                  },
                },
              ],
            ),
          ),
        ],
        blocks: const [],
        branchDay: dto.BranchDayResponse.fromJson({
          'date': '2026-11-18',
          'status': 'OPEN',
          'ownHours': false,
          'slots': [
            {'opensAt': '09:00', 'closesAt': '20:00'},
          ],
        }),
        awaitingConsent: const {},
      );
      final cover = covered.appointments.single.services.single.consentCover!;
      expect(cover.documentId, 'doc-1');
      expect(cover.signedOn.day, 3);
      expect(cover.validUntil, DateTime(2027, 11, 3));
    },
  );

  test(
    'una clienta de paso no lleva nombre y su servicio en marcha lo dice',
    () {
      final entry = schedule.columns.last.entries.single;

      // Lleva variante: va detrás del nombre del servicio, en la rejilla y en el detalle.
      expect(entry.serviceName, 'Limpieza facial profunda · Con extracción');
      final service = schedule.appointments
          .expand((appointment) => appointment.services)
          .firstWhere((service) => service.lineId == entry.lineId);
      expect(service.serviceName, 'Limpieza facial profunda · Con extracción');
      expect(service.roomName, 'Cabina 2');
      expect(entry.clientName, isNull);
      expect(entry.span, const MinuteSpan(9 * 60, 9 * 60 + 45));
      expect(entry.state, AgendaEntryState.inProgress);
    },
  );

  test('ni las canceladas ni los servicios añadidos en caja ocupan agenda', () {
    final lineIds = schedule.columns
        .expand((c) => c.entries)
        .map((e) => e.lineId);

    expect(lineIds, ['l1', 'l2']);
  });

  test(
    'los bloqueos y lo que el centro hace ese día, en la hora de la sede',
    () {
      expect(
        schedule.columns.first.blocks.single.span,
        const MinuteSpan(12 * 60, 13 * 60),
      );
      expect(schedule.columns.first.blocks.single.reason, 'Formación');
      // Lo que el centro hace ese día, como lo dice el servidor.
      expect(schedule.opening.kind, DayOpeningKind.open);
      expect(schedule.opening.hours, const [
        MinuteSpan(9 * 60, 13 * 60),
        MinuteSpan(15 * 60, 20 * 60),
      ]);
      expect(schedule.opening.span, const MinuteSpan(9 * 60, 20 * 60));
      expect(schedule.opening.ownHours, isTrue);
      expect(schedule.opening.occasion, 'Campaña de Navidad');
    },
  );

  test(
    'por espacio: qué lo ocupa, con quién lo hace, y cuándo está bloqueado',
    () {
      const cabin = '01a1eb20-5555-7000-8000-000000000001';
      const chair = '01a1eb20-5555-7000-8000-000000000002';
      const retired = '01a1eb20-5555-7000-8000-000000000003';
      dto.RoomResponse room(
        String id,
        String name,
        int order, {
        bool active = true,
      }) => dto.RoomResponse.fromJson({
        'id': id,
        'branchId': '01a1eb1f-f90d-71f7-ba3f-7963d50c515b',
        'name': name,
        'color': id == cabin ? '#2E86AB' : null,
        'sortOrder': order,
        'active': active,
      });
      dto.ResourceBlockResponse block(
        String type,
        String resource,
        String from,
        String to,
      ) => dto.ResourceBlockResponse.fromJson({
        'id': 'b-$resource-$from',
        'resourceType': type,
        'resourceId': resource,
        'startsAt': from,
        'endsAt': to,
        'reason': type == 'ROOM' ? 'Avería' : null,
      });

      final day = assembler.assemble(
        professionals: [
          dto.ProfessionalResponse.fromJson({
            'id': carla,
            'fullName': 'Carla Rojas',
          }),
        ],
        workDays: [workDay(carla, 'WORKING', '09:00', '18:00')],
        services: const [],
        appointments: [
          dto.AppointmentResponse.fromJson(
            appointment(
              visit: 'CONFIRMED',
              client: 'Ana Torres Vega',
              lines: [
                line(
                  id: 'l1',
                  professional: carla,
                  start: '2026-11-18T15:00:00Z',
                  end: '2026-11-18T16:00:00Z',
                  roomId: cabin,
                ),
                // Sin espacio: no ocupa ninguno.
                line(
                  id: 'l2',
                  professional: carla,
                  start: '2026-11-18T16:00:00Z',
                  end: '2026-11-18T16:30:00Z',
                ),
              ],
            ),
          ),
        ],
        blocks: const [],
        branchDay: dto.BranchDayResponse.fromJson({
          'date': '2026-11-18',
          'status': 'OPEN',
          'ownHours': false,
          'slots': [
            {'opensAt': '09:00', 'closesAt': '20:00'},
          ],
        }),
        awaitingConsent: const {},
        // Llegan desordenados: mandan en su orden.
        rooms: [
          room(chair, 'Sillón', 2),
          room(retired, 'Cabina vieja', 3, active: false),
          room(cabin, 'Cabina 1', 1),
        ],
        roomBlocks: [
          // Empezó ayer y acaba hoy a las 11:00 de Lima: hoy se ve desde la medianoche.
          block('ROOM', chair, '2026-11-17T20:00:00Z', '2026-11-18T16:00:00Z'),
          // El de un equipo no ocupa ningún espacio; el de mañana no es de hoy.
          block(
            'EQUIPMENT',
            chair,
            '2026-11-18T15:00:00Z',
            '2026-11-18T16:00:00Z',
          ),
          block('ROOM', cabin, '2026-11-19T15:00:00Z', '2026-11-19T16:00:00Z'),
        ],
      );

      // El retirado no sale: ese día no tiene nada.
      expect([for (final room in day.rooms) room.name], ['Cabina 1', 'Sillón']);
      final first = day.rooms.first;
      expect(first.color, 0xFF2E86AB);
      expect(first.blocks, isEmpty);
      expect(first.entries.single.lineId, 'l1');
      expect(first.entries.single.span, const MinuteSpan(10 * 60, 11 * 60));
      expect(first.entries.single.clientName, 'Ana Torres Vega');
      expect(first.entries.single.professionalName, 'Carla Rojas');
      final second = day.rooms.last;
      expect(second.entries, isEmpty);
      expect(second.blocks.single.span, const MinuteSpan(0, 11 * 60));
      expect(second.blocks.single.reason, 'Avería');
      // En la columna de la profesional siguen los dos, y sin decir quién.
      expect(day.columns.single.entries, hasLength(2));
      expect(day.columns.single.entries.first.professionalName, isNull);
      // El bloqueo del espacio también cabe en lo que se pinta.
      expect(day.visibleSpan.start, 0);

      // Lo que se pide por instantes: de medianoche a medianoche en la sede.
      expect(assembler.from, DateTime.utc(2026, 11, 18, 5));
      expect(assembler.to, DateTime.utc(2026, 11, 19, 5));
    },
  );

  test('un servicio terminado antes acaba en su hora real: lo que queda se ve libre', () {
    AgendaDay withLine(Map<String, dynamic> one) => assembler.assemble(
      professionals: [
        dto.ProfessionalResponse.fromJson({
          'id': carla,
          'fullName': 'Carla Rojas',
        }),
      ],
      workDays: [workDay(carla, 'WORKING', '09:00', '18:00')],
      services: const [],
      appointments: [
        dto.AppointmentResponse.fromJson(
          appointment(visit: 'COMPLETED', lines: [one]),
        ),
      ],
      blocks: const [],
      branchDay: dto.BranchDayResponse.fromJson({
        'date': '2026-11-18',
        'status': 'OPEN',
        'ownHours': false,
        'slots': [
          {'opensAt': '09:00', 'closesAt': '20:00'},
        ],
      }),
      awaitingConsent: const {},
    );
    MinuteSpan spanOf(AgendaDay day) => day.columns.single.entries.single.span;

    // Previsto de 10:00 a 11:30, con una espera de 10:30 a 11:00; terminado a las 10:40.
    final early = withLine(
      line(
        id: 'l1',
        professional: carla,
        start: '2026-11-18T15:00:00Z',
        end: '2026-11-18T16:30:00Z',
        status: 'COMPLETED',
        actualEnd: '2026-11-18T15:40:00Z',
        phases: [
          {
            'type': 'WAIT',
            'startsAt': '2026-11-18T15:30:00Z',
            'endsAt': '2026-11-18T16:00:00Z',
          },
        ],
      ),
    );
    expect(spanOf(early), const MinuteSpan(10 * 60, 10 * 60 + 40));
    expect(early.columns.single.entries.single.waits, [
      const MinuteSpan(10 * 60 + 30, 10 * 60 + 40),
    ]);

    // Vino y no se le hizo nada: ya no se pinta en la agenda; su sitio es la ficha.
    final nothing = assembler.assemble(
      professionals: [
        dto.ProfessionalResponse.fromJson({
          'id': carla,
          'fullName': 'Carla Rojas',
        }),
      ],
      workDays: const [],
      services: const [],
      appointments: [
        dto.AppointmentResponse.fromJson(
          appointment(
            visit: 'NOT_PERFORMED',
            lines: [
              line(
                id: 'l1',
                professional: carla,
                start: '2026-11-18T15:00:00Z',
                end: '2026-11-18T16:30:00Z',
                status: 'NOT_PERFORMED',
              ),
            ],
          ),
        ),
      ],
      blocks: const [],
      branchDay: dto.BranchDayResponse.fromJson({
        'date': '2026-11-18',
        'status': 'OPEN',
        'ownHours': false,
        'slots': const [],
      }),
      awaitingConsent: const {},
    );
    expect(nothing.appointments, isEmpty);
    expect(nothing.columns.expand((column) => column.entries), isEmpty);

    // Terminado tarde, ocupa lo previsto; terminado antes de su hora, se queda en ella
    // sin ocupar nada.
    expect(
      spanOf(
        withLine(
          line(
            id: 'l1',
            professional: carla,
            start: '2026-11-18T15:00:00Z',
            end: '2026-11-18T16:30:00Z',
            status: 'COMPLETED',
            actualEnd: '2026-11-18T16:45:00Z',
          ),
        ),
      ),
      const MinuteSpan(10 * 60, 11 * 60 + 30),
    );
    expect(
      spanOf(
        withLine(
          line(
            id: 'l1',
            professional: carla,
            start: '2026-11-18T15:00:00Z',
            end: '2026-11-18T16:30:00Z',
            status: 'COMPLETED',
            actualEnd: '2026-11-18T14:54:00Z',
          ),
        ),
      ),
      const MinuteSpan(10 * 60, 10 * 60),
    );
  });
}
