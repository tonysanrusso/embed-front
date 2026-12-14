# embed_api (EXPERIMENTAL)
API de la **app del personal** de un centro: la usan administradores, recepcion y
profesionales desde la tablet o desde la version web. El panel de superadmin tiene su
propia API (`backoffice`).

API First: los DTOs (modulo -model, paquete `com.embed.model.app`) y las interfaces de
los controllers (modulo -ws, paquete `com.embed.ws.api.app`) se generan a partir de
este fichero. La organizacion en ficheros es la misma que en `backoffice`: este raiz
solo enlaza, y cada recurso tiene su `paths/<recurso>.yaml` y su
`schemas/<recurso>.yaml`.

## Acceso

Las contrasenas no pasan por esta API: los administradores se identifican en el
**gestor de identidades** (Keycloak), y el resto del personal entra con PIN.

1. **Cuenta del administrador.** Al dar de alta un centro, su administrador recibe del
   gestor de identidades un email para fijar su contrasena. La app lo identifica alli
   (OpenID Connect, Authorization Code con PKCE) y obtiene su **token de identidad**.
2. **Vincular el dispositivo.** Una vez por tablet u ordenador, el administrador lo
   vincula al centro (`POST /app/auth/devices`, con el token de identidad). La
   respuesta trae el **token del dispositivo**, que la app guarda y no vuelve a pedirse.
3. **Entrar.** En un dispositivo vinculado, el administrador cambia su token de
   identidad por un **token de acceso** de la app (`POST /app/auth/session`, con el
   token del dispositivo en la cabecera `X-Device-Token`). El resto del personal lo
   obtiene con su PIN (`POST /app/auth/pin-login`).

Dos tokens distintos, los dos en `Authorization: Bearer`: el de identidad (`identityAuth`)
solo vale en `POST /app/auth/devices` y `POST /app/auth/session`; el resto de operaciones
exigen el token de acceso de la app (`bearerAuth`), que caduca.

Un dispositivo desvinculado pierde el acceso al instante: sus tokens de acceso dejan
de valer aunque no hayan caducado, y no vuelve a entrar hasta que un administrador lo
vincule de nuevo.

## Estado del centro

| Estado | Efecto en esta API |
|---|---|
| En prueba, activo | Todo |
| Suspendido | Solo lectura: las consultas funcionan y cualquier cambio se rechaza con `ERR-CTR-4031` |
| Bloqueado | Nada: toda operacion se rechaza con `ERR-CTR-4032` |

## Errores

Todos los errores salen con el esquema `ProblemDetail`. Sobre lo que se ramifica es el
campo `code`, no el status. **Esta tabla hay que mantenerla a mano.**

| Codigo | HTTP | Operaciones | Cuando |
|---|---|---|---|
| `ERR-STF-401` | 401 | linkDevice, openAdministratorSession | La cuenta con la que se ha identificado no es la de un administrador activo de ningun centro |
| `ERR-STF-4012` | 401 | loginWithPin | PIN incorrecto, o el empleado no existe, esta desactivado o no tiene PIN |
| `ERR-STF-4031` | 403 | loginWithPin | Tras 5 PIN fallidos seguidos, el empleado esta bloqueado 5 minutos en ese dispositivo |
| `ERR-STF-4032` | 403 | changeOwnPin, startAppointmentLine, updateSale | El PIN no es el de quien tiene la sesion abierta o, al aprobar un descuento, no es el de un administrador |
| `ERR-STF-4091` | 409 | setEmployeePin, changeOwnPin | Ese PIN ya lo usa otro empleado del centro |
| `ERR-STF-404` | 404 | updateEmployee | El empleado no existe en este centro |
| `ERR-STF-4011` | 401 | Cualquier operacion con token | El empleado se ha desactivado o sus roles han cambiado: tiene que volver a entrar |
| `ERR-STF-409` | 409 | createEmployee, updateEmployee | El email ya es el email de acceso de otro administrador de la plataforma |
| `ERR-STF-4221` | 422 | createEmployee, updateEmployee | Un administrador necesita email |
| `ERR-STF-4222` | 422 | updateEmployee | El centro no puede quedarse sin ningun administrador activo |
| `ERR-STF-4223` | 422 | createEmployee, updateEmployee | El documento de identidad no es valido: tipo desconocido en el pais del centro, falta el tipo o el numero, o el numero no tiene el formato del tipo |
| `ERR-DEV-401` | 401 | openAdministratorSession y cualquier operacion con token | El dispositivo no esta vinculado al centro o se ha desvinculado |
| `ERR-DEV-404` | 404 | unlinkDevice | No existe el dispositivo en este centro |
| `ERR-STF-4224` | 422 | createEmployee, updateEmployee | El nivel no existe en este centro o esta desactivado |
| `ERR-STF-4226` | 422 | createEmployee, updateEmployee | ADMIN y RECEPTION a la vez: administrar ya incluye todo lo de recepcion |
| `ERR-LVL-404` | 404 | updateEmployeeLevel | No existe el nivel en este centro |
| `ERR-LVL-409` | 409 | createEmployeeLevel, updateEmployeeLevel | Ya hay otro nivel con ese nombre |
| `ERR-SHF-404` | 404 | updateShiftTemplate | No existe el turno tipo en este centro |
| `ERR-SHF-409` | 409 | createShiftTemplate, updateShiftTemplate | Ya hay otro turno tipo con ese nombre |
| `ERR-SHF-4221` | 422 | createShiftTemplate, updateShiftTemplate, addScheduleException | Un tramo acaba antes de empezar, o dos tramos se pisan |
| `ERR-SCH-404` | 404 | removeScheduleException | No existe la excepcion en este centro |
| `ERR-SCH-4221` | 422 | assignSchedulePattern | El patron no es valido: semana fuera del ciclo, dia repetido o turno que no existe o esta desactivado |
| `ERR-SCH-4222` | 422 | addScheduleException | La excepcion no es valida: acaba antes de empezar, o no lleva los datos de su tipo |
| `ERR-SCH-4223` | 422 | listScheduleExceptions, getWorkSchedule | El periodo acaba antes de empezar o pasa de 62 dias |
| `ERR-CLI-403` | 403 | updateClient, recordClientAuthorization | Quien actua no es administrador ni recepcion y no esta atendiendo a esa clienta ahora |
| `ERR-CLI-404` | 404 | getClient, updateClient, anonymizeClient | No existe la clienta en este centro |
| `ERR-CLI-4041` | 404 | updateClientTag | No existe la etiqueta en este centro |
| `ERR-CLI-409` | 409 | createClientTag, updateClientTag | Ya hay otra etiqueta con ese nombre |
| `ERR-CLI-4221` | 422 | registerClient, updateClient | Documento no valido: el tipo no existe en el pais del centro, el numero no tiene su formato, o falta uno de los dos |
| `ERR-CLI-4222` | 422 | registerClient, updateClient | Etiqueta que no existe en este centro, o desactivada y que la clienta no tenia |
| `ERR-CLI-4223` | 422 | updateClient, anonymizeClient | La ficha esta fusionada o suprimida y ya no se puede modificar |
| `ERR-CLI-4224` | 422 | registerClient, updateClient | Datos fiscales no validos: tipo de documento desconocido, numero sin su formato, repetido, o mas de unos por defecto |
| `ERR-CLI-4225` | 422 | recordClientAuthorization, recordFlowAuthorization | El centro no tiene publicado el texto de esa autorizacion |
| `ERR-CLI-4226` | 422 | recordClientAuthorization, recordFlowAuthorization | La clienta es menor de edad y faltan el nombre o el documento de su madre, padre o tutor |
| `ERR-CLI-4042` | 404 | confirmClientImport | No existe la importacion en este centro |
| `ERR-CLI-4043` | 404 | getClientVisit | La cita no existe, o no es de esa clienta |
| `ERR-CLI-4091` | 409 | confirmClientImport | La importacion ya creo sus fichas |
| `ERR-CLI-4227` | 422 | uploadClientImport, confirmClientImport | El archivo no es un Excel o un CSV legible, esta vacio o pesa mas de 5 MB |
| `ERR-CLI-4228` | 422 | mergeClient | Una ficha no se fusiona consigo misma |
| `ERR-CLI-4229` | 422 | anonymizeClient | Tiene citas reservadas o en curso: se cancelan o se cierran antes |
| `ERR-CLI-42210` | 422 | anonymizeClient | Sigue en la lista de espera: se la quita antes |
| `ERR-CLI-42211` | 422 | anonymizeClient | Tiene saldo a favor: se le devuelve antes |
| `ERR-CLI-42212` | 422 | uploadClientImport, confirmClientImport | Al archivo le faltan las columnas Nombre o Telefono, con esos titulos en su primera fila |
| `ERR-CLI-42213` | 422 | uploadClientImport, confirmClientImport | El archivo tiene mas de 2000 clientas: se parte en varios |
| `ERR-CAT-404` | 404 | updateCategory | No existe la categoria en este centro |
| `ERR-CAT-4041` | 404 | getService, updateService | No existe el servicio en este centro |
| `ERR-CAT-4042` | 404 | updateProduct | No existe el producto en este centro |
| `ERR-CAT-4043` | 404 | Operaciones sobre una plantilla | No existe la plantilla en este centro |
| `ERR-CAT-4044` | 404 | updateSessionNoteTemplate | No existe la plantilla de notas en este centro |
| `ERR-CAT-4045` | 404 | createTemplate | No existe la plantilla base en el pais del centro |
| `ERR-CAT-409` | 409 | Altas y cambios de categorias, servicios y productos | Ya hay otro con ese nombre |
| `ERR-CAT-4092` | 409 | discardTemplate | La plantilla se ha publicado alguna vez: no se descarta, se deja de usar |
| `ERR-CAT-4091` | 409 | createTemplate, updateTemplate | El centro ya tiene en uso una plantilla de ese tipo (cuestionario general, politica de privacidad o una autorizacion) |
| `ERR-CAT-4221` | 422 | Altas y cambios de servicios y productos | La definicion no es coherente: un importe con mas de dos decimales, falta la duracion, las fases no empiezan y acaban en trabajo, el adelanto no cuadra con su tipo, o se repite una variante, un nivel o una profesional |
| `ERR-CAT-4222` | 422 | Altas y cambios de servicios y productos | Una referencia no es valida: categoria de otro tipo o desactivada, impuesto de otro pais, o cabina, equipo, profesional o nivel que no existe en este centro |
| `ERR-CAT-4224` | 422 | Altas y cambios de plantillas | El contenido no vale para ese tipo de plantilla, no hay borrador que publicar, falta confirmar la validacion, o no hay version base nueva que adoptar |
| `ERR-APT-403` | 403 | startAppointmentLine, finishAppointmentLine, markAppointmentLineNotPerformed | El servicio es de otra profesional, y quien actua no es administrador ni recepcion |
| `ERR-APT-404` | 404 | Operaciones sobre una cita | No existe la cita en este centro |
| `ERR-APT-4041` | 404 | Operaciones sobre un servicio de una cita | La cita no tiene ese servicio |
| `ERR-APT-4042` | 404 | justifyAttendanceIncident | No existe la falta en este centro |
| `ERR-APT-4043` | 404 | removeEmployeeBlock | No existe el bloqueo de agenda en este centro |
| `ERR-APT-4044` | 404 | cancelWaitlistEntry, markWaitlistEntryBooked | No existe la entrada de la lista de espera en este centro |
| `ERR-APT-4045` | 404 | skipFlowStep | La cita no tiene ese paso |
| `ERR-APT-4046` | 404 | updateSkipReason | No existe el motivo de omision en este centro |
| `ERR-APT-4031` | 403 | startAppointmentLine | El servicio lleva consentimiento: solo lo inicia la profesional que lo realiza |
| `ERR-APT-4032` | 403 | markAppointmentArrived, undoAppointmentArrival | Quien actua no es administrador ni recepcion y no atiende ningun servicio de la cita |
| `ERR-APT-4091` | 409 | createSkipReason, updateSkipReason | El centro ya tiene ese motivo de omision para ese paso |
| `ERR-APT-409` | 409 | Reservar y cambiar citas | La profesional, la cabina o un equipo ya estan en otra cita a esa hora, o dos servicios de la propia cita se pisan. El detalle dice cual |
| `ERR-APT-4221` | 422 | Reservar y cambiar citas, bloqueos, lista de espera, findAppointmentSlots | Algo de lo que se nombra no vale: la clienta, el servicio o la variante, la profesional (no habilitada o inactiva), la cabina (no valida para el servicio), un equipo desactivado o la cita |
| `ERR-APT-4222` | 422 | Reservar y cambiar citas | El centro no esta abierto durante todo el servicio y su limpieza |
| `ERR-APT-4223` | 422 | Cambios de estado de una cita, de un servicio, de una falta o de la lista de espera | El estado actual no admite el cambio |
| `ERR-APT-4224` | 422 | listAppointments, listEmployeeBlocks | El periodo acaba antes de empezar o abarca mas de 62 dias |
| `ERR-APT-4225` | 422 | Reservar y cambiar citas | La profesional no esta en turno mientras trabaja en el servicio |
| `ERR-APT-4226` | 422 | Reservar y cambiar citas | La profesional, la cabina o un equipo tienen un bloqueo a esa hora |
| `ERR-APT-4227` | 422 | extendDepositDeadline | El nuevo plazo del adelanto no es posterior a este momento |
| `ERR-APT-4228` | 422 | addEmployeeBlock, addWaitlistEntry, bookRecurringAppointment | Fechas incoherentes: acaban antes de empezar, o ninguna cita de la serie cabe en la agenda |
| `ERR-APT-4229` | 422 | startAppointmentLine | El servicio requiere consentimiento y no esta firmado para ese servicio en esa cita |
| `ERR-APT-4230` | 422 | skipFlowStep, createSkipReason | El consentimiento no se puede omitir |
| `ERR-APT-4231` | 422 | skipFlowStep | Falta el motivo de la omision, o el elegido no existe, esta desactivado o no vale para ese paso |
| `ERR-APT-4232` | 422 | startAppointmentLine | El servicio lleva consentimiento y falta el PIN de su profesional |
| `ERR-APT-4233` | 422 | completeFlowRegistration | A la ficha de la clienta le siguen faltando el documento o la fecha de nacimiento |
| `ERR-APT-4234` | 422 | completeFlowRegistration, recordFlowAuthorization | La cita no tiene ese paso pendiente, o es de una clienta de paso |
| `ERR-APT-4235` | 422 | bookWalkIn | La atencion sin cita no empieza ahora: queda a mas de 30 minutos de este momento |
| `ERR-APT-4236` | 422 | cancelAppointment | La cita la cancela el centro (`CENTER`) y no trae su motivo |
| `ERR-CLN-403` | 403 | Ficha clinica, notas, fotos y archivos | Quien actua no tiene permiso clinico |
| `ERR-CLN-404` | 404 | getDocumentFile | No existe el documento firmado en este centro |
| `ERR-CLN-4041` | 404 | getPhotoFile | No existe la foto en este centro |
| `ERR-CLN-4042` | 404 | deactivateClientAlert | No existe la alerta en este centro |
| `ERR-CLN-4043` | 404 | Ficha clinica | No existe la clienta en este centro |
| `ERR-CLN-409` | 409 | signConsent | Ese servicio ya tiene su consentimiento firmado en esa cita |
| `ERR-CLN-4221` | 422 | Modo clienta, notas y fotos | No corresponde en esa cita: clienta de paso o que no ha llegado, servicio sin consentimiento o sin empezar, o documento aun sin cerrar que no es un consentimiento |
| `ERR-CLN-4222` | 422 | submitHealthQuestionnaire | Faltan respuestas obligatorias, sobran, alguna no vale para su pregunta, o se confirma \"nada ha cambiado\" sin tener un cuestionario vigente |
| `ERR-CLN-4223` | 422 | submitHealthQuestionnaire, signConsent | Falta la firma, o no es una imagen PNG o JPEG de hasta 8 MB |
| `ERR-CLN-4224` | 422 | submitHealthQuestionnaire, signConsent | La clienta es menor de edad y falta el nombre, el documento o la firma de su tutor |
| `ERR-CLN-4225` | 422 | signConsent | El servicio ya no tiene una plantilla de consentimiento publicada |
| `ERR-CLN-4226` | 422 | saveSessionNote | Los campos no casan con la plantilla del servicio, falta uno obligatorio, o la nota terminada esta vacia |
| `ERR-CLN-4227` | 422 | addSessionPhoto | El archivo no es una imagen PNG o JPEG, o pasa de 8 MB |
| `ERR-CLN-4228` | 422 | addSessionPhoto | La clienta no ha autorizado fotos de sus sesiones |
| `ERR-CLN-4229` | 422 | addClientAlert, addAllergyTest | Faltan datos de la alerta o de la prueba, o el tipo de alerta no se anota a mano |
| `ERR-CLN-4230` | 422 | startAppointmentLine, syncOfflineActions | La clienta tiene alertas activas y quien inicia el servicio no ha enviado `alertsAcknowledged` |
| `ERR-CLN-4231` | 422 | signConsent | A la ficha de la clienta le falta su documento: hay que completarla antes de que firme |
| `ERR-CLN-4232` | 422 | submitHealthQuestionnaire | La cita ya no tiene pendiente el cuestionario de salud: ya se respondio |
| `ERR-CTR-4222` | 422 | updateBookingRules | Un valor fuera de rango, o la regla de faltas activada sin todos sus datos |
| `ERR-CTR-4223` | 422 | updateCashRules, updatePaymentMethod, changePaymentMethodFee | Un valor de las reglas de caja fuera de rango, el centro se quedaria sin ningun metodo de pago, o una comision fuera de rango o puesta al efectivo |
| `ERR-CTR-4041` | 404 | updatePaymentMethod, changePaymentMethodFee | El metodo de pago no existe en el pais del centro |
| `ERR-CTR-4042` | 404 | getDataExportFile | No existe la exportacion en este centro, o su archivo ya no esta disponible |
| `ERR-CTR-4043` | 404 | requestClientExport | No existe la clienta en este centro |
| `ERR-CTR-4224` | 422 | markOnboardingStep | Ese paso se da por hecho solo y no se marca a mano, o no se puede saltar |
| `ERR-CTR-4225` | 422 | updateBusinessData | Falta el nombre comercial, o el regimen tributario o el documento del contribuyente no son del pais del centro |
| `ERR-CTR-4226` | 422 | adoptBaseCatalog | Un servicio no esta en el catalogo base del centro |
| `ERR-CTR-4227` | 422 | updateClinicalRules | La vigencia del cuestionario no esta entre 1 y 120 meses |
| `ERR-CTR-4044` | 404 | getCenterLogo | El centro no tiene logo |
| `ERR-CTR-4228` | 422 | uploadCenterLogo | No es una imagen PNG o JPEG, o pesa mas de 2 MB |
| `ERR-CTR-409` | 409 | updateBusinessData | Otro centro ya esta registrado con ese documento del contribuyente |
| `ERR-SAL-403` | 403 | Operaciones sobre una venta que admiten a quien tiene el permiso de cobrar | Quien actua no lleva la caja y la venta no es de una cita en la que atiende |
| `ERR-SAL-404` | 404 | Operaciones sobre una venta | No existe la venta en este centro |
| `ERR-SAL-4041` | 404 | getCurrentCashSession, getCashSession | La caja esta cerrada, o no existe esa sesion de caja |
| `ERR-SAL-4043` | 404 | getAppointmentDeposit, resolveDeposit | La cita no tiene adelanto cobrado, o no existe el adelanto |
| `ERR-SAL-4044` | 404 | getClientCredit, refundClientCredit | No existe la clienta en este centro |
| `ERR-SAL-409` | 409 | openCashSession | La caja de la sede ya esta abierta |
| `ERR-SAL-4221` | 422 | Ventas, cobros y movimientos de caja | La caja esta cerrada: hay que abrirla antes |
| `ERR-SAL-4222` | 422 | Preparar y cambiar ventas | La cita aun no se puede cobrar o ya esta cobrada, no esta pendiente de adelanto, un producto no existe o esta desactivado, o la clienta no existe |
| `ERR-SAL-4223` | 422 | updateSale, paySale, discardSale, voidSale | La venta ya esta cobrada o anulada, o el cobro de un adelanto no se anula |
| `ERR-SAL-4224` | 422 | updateSale | Descuento negativo, de mas del 100 %, o mayor que el importe al que se aplica |
| `ERR-SAL-4225` | 422 | paySale | El descuento supera el limite del centro y no lo ha aprobado un administrador |
| `ERR-SAL-4226` | 422 | paySale, voidSale, resolveDeposit, refundClientCredit | Los pagos no suman lo que queda por cobrar, el centro no acepta ese metodo, el efectivo recibido no cubre lo cobrado, o falta el metodo de la devolucion |
| `ERR-SAL-4227` | 422 | paySale | El regimen del centro no emite ese comprobante, o falta identificar al comprador como el comprobante exige |
| `ERR-SAL-4228` | 422 | updateSale, voidSale, refundClientCredit | Mas saldo a favor del que la clienta tiene o del que queda por pagar, o una venta de paso sin clienta a la que dejarlo |
| `ERR-SAL-4229` | 422 | Caja diaria | Fondo o conteo negativos, movimiento sin importe o sin motivo, o periodo no valido |
| `ERR-SAL-4230` | 422 | paySale, voidSale | El centro no esta en modo de facturacion externo: los otros modos aun no estan disponibles |
| `ERR-SAL-4231` | 422 | resolveDeposit | El adelanto ya se aplico, se devolvio, se retuvo o paso a saldo |
| `ERR-SAL-4233` | 422 | sendSaleTicket | La clienta no tiene email en su ficha y no se ha indicado otro, o el indicado no es valido |
| `ERR-SAL-4234` | 422 | prepareSaleTicketWhatsapp | La venta es de una clienta de paso y no se ha indicado a que numero va, o el indicado no lleva el prefijo del pais |
| `ERR-MSG-404` | 404 | markReminderSent | La cita no existe, o ya no hay nada que recordarle: se cancelo o la clienta ya llego |
| `ERR-MSG-4221` | 422 | updateMessageTemplate | Falta el texto, falta el asunto de un email, o un WhatsApp lleva asunto |
| `ERR-RPT-4221` | 422 | getReport, exportReport | El periodo acaba antes de empezar, o pasa de un ano |
| `ERR-BRN-404` | 404 | Operaciones de una sede | No existe la sede en este centro |
| `ERR-BRN-4041` | 404 | removeClosure | No existe el cierre en esa sede |
| `ERR-BRN-4042` | 404 | decideBranchHoliday | No existe el feriado en el pais del centro |
| `ERR-BRN-4221` | 422 | replaceOpeningHours | Un tramo acaba antes de empezar, o dos tramos del mismo dia se pisan |
| `ERR-BRN-4222` | 422 | addClosure | El cierre acaba antes de empezar |
| `ERR-BRN-4223` | 422 | updateBranch | La zona horaria no existe |
| `ERR-RES-404` | 404 | Operaciones de una cabina, de un equipo y createResourceBlock | No existe la cabina o el equipo en este centro |
| `ERR-RES-4041` | 404 | deleteResourceBlock | No existe el bloqueo en este centro |
| `ERR-RES-409` | 409 | createRoom, updateRoom, createEquipment, updateEquipment | Ya hay otra cabina u otro equipo con ese nombre en la sede |
| `ERR-RES-4221` | 422 | createResourceBlock | El bloqueo acaba antes de empezar |
| `ERR-CTR-4031` | 403 | Cualquier cambio | El centro esta suspendido: solo lectura |
| `ERR-CTR-4032` | 403 | Todas las que exigen token | El centro esta bloqueado |

Los `ERR-CORE-NNN` son transversales: `ERR-CORE-400` validacion (con `fieldErrors`),
`ERR-CORE-401` sin token o token no valido, `ERR-CORE-403` sin permiso,
`ERR-CORE-404` ruta inexistente, `ERR-CORE-409` cambio simultaneo, `ERR-CORE-500`
fallo tecnico.


This Dart package is automatically generated by the [OpenAPI Generator](https://openapi-generator.tech) project:

- API version: 1.0.0
- Generator version: 7.27.0
- Build package: org.openapitools.codegen.languages.DartDioClientCodegen

## Requirements

* Dart 2.15.0+ or Flutter 2.8.0+
* Dio 5.0.0+ (https://pub.dev/packages/dio)
* JSON Serializable 6.1.5+ (https://pub.dev/packages/json_serializable)

## Installation & Usage

### pub.dev
To use the package from [pub.dev](https://pub.dev), please include the following in pubspec.yaml
```yaml
dependencies:
  embed_api: 1.0.0
```

### Github
If this Dart package is published to Github, please include the following in pubspec.yaml
```yaml
dependencies:
  embed_api:
    git:
      url: https://github.com/GIT_USER_ID/GIT_REPO_ID.git
      #ref: main
```

### Local development
To use the package from your local drive, please include the following in pubspec.yaml
```yaml
dependencies:
  embed_api:
    path: /path/to/embed_api
```

## Getting Started

Please follow the [installation procedure](#installation--usage) and then run the following:

```dart
import 'package:embed_api/embed_api.dart';


final api = EmbedApi().getAppAgendaApi();
final EmployeeBlockRequest employeeBlockRequest = ; // EmployeeBlockRequest | 

try {
    final response = await api.addEmployeeBlock(employeeBlockRequest);
    print(response);
} on DioException catch (e) {
    print("Exception when calling AppAgendaApi->addEmployeeBlock: $e\n");
}

```

## Documentation for API Endpoints

All URIs are relative to *http://localhost*

Class | Method | HTTP request | Description
------------ | ------------- | ------------- | -------------
[*AppAgendaApi*](doc/AppAgendaApi.md) | [**addEmployeeBlock**](doc/AppAgendaApi.md#addemployeeblock) | **POST** /app/employee-blocks | Bloquea la agenda de una profesional
[*AppAgendaApi*](doc/AppAgendaApi.md) | [**addWaitlistEntry**](doc/AppAgendaApi.md#addwaitlistentry) | **POST** /app/waitlist | Apunta a una clienta en la lista de espera
[*AppAgendaApi*](doc/AppAgendaApi.md) | [**cancelWaitlistEntry**](doc/AppAgendaApi.md#cancelwaitlistentry) | **POST** /app/waitlist/{id}/cancellation | La clienta ya no espera
[*AppAgendaApi*](doc/AppAgendaApi.md) | [**findAppointmentSlots**](doc/AppAgendaApi.md#findappointmentslots) | **POST** /app/availability | Huecos libres para una cita, y lo que costaria
[*AppAgendaApi*](doc/AppAgendaApi.md) | [**getAgendaChanges**](doc/AppAgendaApi.md#getagendachanges) | **GET** /app/agenda/changes | Citas que han cambiado
[*AppAgendaApi*](doc/AppAgendaApi.md) | [**getClientAttendance**](doc/AppAgendaApi.md#getclientattendance) | **GET** /app/clients/{id}/attendance | Faltas de una clienta
[*AppAgendaApi*](doc/AppAgendaApi.md) | [**justifyAttendanceIncident**](doc/AppAgendaApi.md#justifyattendanceincident) | **PUT** /app/attendance-incidents/{id}/justification | Justifica una falta
[*AppAgendaApi*](doc/AppAgendaApi.md) | [**listEmployeeBlocks**](doc/AppAgendaApi.md#listemployeeblocks) | **GET** /app/employee-blocks | Bloqueos de agenda de las profesionales
[*AppAgendaApi*](doc/AppAgendaApi.md) | [**listWaitlist**](doc/AppAgendaApi.md#listwaitlist) | **GET** /app/waitlist | Lista de espera
[*AppAgendaApi*](doc/AppAgendaApi.md) | [**markWaitlistEntryBooked**](doc/AppAgendaApi.md#markwaitlistentrybooked) | **POST** /app/waitlist/{id}/booking | La espera se atendio con una cita
[*AppAgendaApi*](doc/AppAgendaApi.md) | [**removeEmployeeBlock**](doc/AppAgendaApi.md#removeemployeeblock) | **DELETE** /app/employee-blocks/{id} | Quita un bloqueo de agenda
[*AppAgendaReviewApi*](doc/AppAgendaReviewApi.md) | [**getAppointmentHandover**](doc/AppAgendaReviewApi.md#getappointmenthandover) | **GET** /app/agenda/handover | Citas por venir de una persona del equipo
[*AppAgendaReviewApi*](doc/AppAgendaReviewApi.md) | [**getDayReview**](doc/AppAgendaReviewApi.md#getdayreview) | **GET** /app/day-review | Revision del dia
[*AppAgendaReviewApi*](doc/AppAgendaReviewApi.md) | [**handOverAppointments**](doc/AppAgendaReviewApi.md#handoverappointments) | **POST** /app/agenda/handover | Pasar a otra profesional las citas de alguien
[*AppAgendaReviewApi*](doc/AppAgendaReviewApi.md) | [**listAffectedAppointments**](doc/AppAgendaReviewApi.md#listaffectedappointments) | **GET** /app/agenda/affected-appointments | Citas que un cambio ha dejado sin sitio
[*AppAppointmentsApi*](doc/AppAppointmentsApi.md) | [**bookAppointment**](doc/AppAppointmentsApi.md#bookappointment) | **POST** /app/appointments | Reserva una cita
[*AppAppointmentsApi*](doc/AppAppointmentsApi.md) | [**bookRecurringAppointment**](doc/AppAppointmentsApi.md#bookrecurringappointment) | **POST** /app/appointments/recurring | Reserva una cita que se repite
[*AppAppointmentsApi*](doc/AppAppointmentsApi.md) | [**bookWalkIn**](doc/AppAppointmentsApi.md#bookwalkin) | **POST** /app/appointments/walk-in | Atencion sin cita
[*AppAppointmentsApi*](doc/AppAppointmentsApi.md) | [**cancelAppointment**](doc/AppAppointmentsApi.md#cancelappointment) | **POST** /app/appointments/{id}/cancellation | Cancela una cita
[*AppAppointmentsApi*](doc/AppAppointmentsApi.md) | [**confirmAppointment**](doc/AppAppointmentsApi.md#confirmappointment) | **POST** /app/appointments/{id}/confirmation | La clienta confirma que viene
[*AppAppointmentsApi*](doc/AppAppointmentsApi.md) | [**extendDepositDeadline**](doc/AppAppointmentsApi.md#extenddepositdeadline) | **PUT** /app/appointments/{id}/deposit-deadline | Amplia el plazo del adelanto
[*AppAppointmentsApi*](doc/AppAppointmentsApi.md) | [**finishAppointmentLine**](doc/AppAppointmentsApi.md#finishappointmentline) | **POST** /app/appointments/{id}/lines/{lineId}/finish | Finaliza un servicio
[*AppAppointmentsApi*](doc/AppAppointmentsApi.md) | [**listAppointments**](doc/AppAppointmentsApi.md#listappointments) | **GET** /app/appointments | Citas de un periodo de la agenda
[*AppAppointmentsApi*](doc/AppAppointmentsApi.md) | [**markAppointmentArrived**](doc/AppAppointmentsApi.md#markappointmentarrived) | **POST** /app/appointments/{id}/arrival | La clienta ha llegado
[*AppAppointmentsApi*](doc/AppAppointmentsApi.md) | [**markAppointmentLineNotPerformed**](doc/AppAppointmentsApi.md#markappointmentlinenotperformed) | **POST** /app/appointments/{id}/lines/{lineId}/not-performed | Un servicio no se realiza
[*AppAppointmentsApi*](doc/AppAppointmentsApi.md) | [**markAppointmentNoShow**](doc/AppAppointmentsApi.md#markappointmentnoshow) | **POST** /app/appointments/{id}/no-show | La clienta no se presento
[*AppAppointmentsApi*](doc/AppAppointmentsApi.md) | [**markAppointmentNotPerformed**](doc/AppAppointmentsApi.md#markappointmentnotperformed) | **POST** /app/appointments/{id}/not-performed | La clienta se va sin que se le haga nada
[*AppAppointmentsApi*](doc/AppAppointmentsApi.md) | [**rescheduleAppointment**](doc/AppAppointmentsApi.md#rescheduleappointment) | **PUT** /app/appointments/{id} | Cambia una cita
[*AppAppointmentsApi*](doc/AppAppointmentsApi.md) | [**startAppointmentLine**](doc/AppAppointmentsApi.md#startappointmentline) | **POST** /app/appointments/{id}/lines/{lineId}/start | Empieza un servicio
[*AppAppointmentsApi*](doc/AppAppointmentsApi.md) | [**unconfirmAppointment**](doc/AppAppointmentsApi.md#unconfirmappointment) | **DELETE** /app/appointments/{id}/confirmation | Se confirmo por error
[*AppAppointmentsApi*](doc/AppAppointmentsApi.md) | [**undoAppointmentArrival**](doc/AppAppointmentsApi.md#undoappointmentarrival) | **DELETE** /app/appointments/{id}/arrival | Se marco como llegada por error
[*AppAuthApi*](doc/AppAuthApi.md) | [**changeOwnPin**](doc/AppAuthApi.md#changeownpin) | **PUT** /app/auth/pin | Pone o cambia tu propio PIN
[*AppAuthApi*](doc/AppAuthApi.md) | [**getPinScreen**](doc/AppAuthApi.md#getpinscreen) | **GET** /app/auth/pin-screen | La pantalla de PIN de un dispositivo
[*AppAuthApi*](doc/AppAuthApi.md) | [**linkDevice**](doc/AppAuthApi.md#linkdevice) | **POST** /app/auth/devices | Vincula este dispositivo al centro
[*AppAuthApi*](doc/AppAuthApi.md) | [**loginWithPin**](doc/AppAuthApi.md#loginwithpin) | **POST** /app/auth/pin-login | Entra con PIN en un dispositivo vinculado
[*AppAuthApi*](doc/AppAuthApi.md) | [**openAdministratorSession**](doc/AppAuthApi.md#openadministratorsession) | **POST** /app/auth/session | Abre la sesion de un administrador en un dispositivo vinculado
[*AppBranchesApi*](doc/AppBranchesApi.md) | [**addClosure**](doc/AppBranchesApi.md#addclosure) | **POST** /app/branches/{id}/closures | Anade un cierre puntual
[*AppBranchesApi*](doc/AppBranchesApi.md) | [**decideBranchHoliday**](doc/AppBranchesApi.md#decidebranchholiday) | **PUT** /app/branches/{id}/holidays/{holidayId} | Decide si la sede abre un feriado
[*AppBranchesApi*](doc/AppBranchesApi.md) | [**getBranch**](doc/AppBranchesApi.md#getbranch) | **GET** /app/branches/{id} | Datos de una sede
[*AppBranchesApi*](doc/AppBranchesApi.md) | [**getBranchCalendar**](doc/AppBranchesApi.md#getbranchcalendar) | **GET** /app/branches/{id}/calendar | Que hace la sede cada dia de un periodo
[*AppBranchesApi*](doc/AppBranchesApi.md) | [**getOpeningHours**](doc/AppBranchesApi.md#getopeninghours) | **GET** /app/branches/{id}/opening-hours | Horario semanal de apertura de una sede
[*AppBranchesApi*](doc/AppBranchesApi.md) | [**listBranchHolidays**](doc/AppBranchesApi.md#listbranchholidays) | **GET** /app/branches/{id}/holidays | Feriados del pais y que hace la sede en cada uno
[*AppBranchesApi*](doc/AppBranchesApi.md) | [**listBranches**](doc/AppBranchesApi.md#listbranches) | **GET** /app/branches | Sedes del centro
[*AppBranchesApi*](doc/AppBranchesApi.md) | [**listClosures**](doc/AppBranchesApi.md#listclosures) | **GET** /app/branches/{id}/closures | Cierres puntuales de una sede
[*AppBranchesApi*](doc/AppBranchesApi.md) | [**listSpecialDays**](doc/AppBranchesApi.md#listspecialdays) | **GET** /app/branches/{id}/special-days | Dias con horario especial de una sede
[*AppBranchesApi*](doc/AppBranchesApi.md) | [**removeClosure**](doc/AppBranchesApi.md#removeclosure) | **DELETE** /app/branches/{id}/closures/{closureId} | Elimina un cierre puntual
[*AppBranchesApi*](doc/AppBranchesApi.md) | [**removeSpecialDay**](doc/AppBranchesApi.md#removespecialday) | **DELETE** /app/branches/{id}/special-days/{date} | Quita el horario propio de un dia
[*AppBranchesApi*](doc/AppBranchesApi.md) | [**replaceOpeningHours**](doc/AppBranchesApi.md#replaceopeninghours) | **PUT** /app/branches/{id}/opening-hours | Sustituye el horario semanal de apertura
[*AppBranchesApi*](doc/AppBranchesApi.md) | [**saveSpecialDay**](doc/AppBranchesApi.md#savespecialday) | **PUT** /app/branches/{id}/special-days/{date} | Da a un dia un horario propio
[*AppBranchesApi*](doc/AppBranchesApi.md) | [**updateBranch**](doc/AppBranchesApi.md#updatebranch) | **PUT** /app/branches/{id} | Actualiza los datos de una sede
[*AppCashApi*](doc/AppCashApi.md) | [**addCashMovement**](doc/AppCashApi.md#addcashmovement) | **POST** /app/cash-sessions/current/movements | Anota una entrada o una salida de efectivo
[*AppCashApi*](doc/AppCashApi.md) | [**closeCashSession**](doc/AppCashApi.md#closecashsession) | **POST** /app/cash-sessions/current/closing | Cierra la caja
[*AppCashApi*](doc/AppCashApi.md) | [**getCashSession**](doc/AppCashApi.md#getcashsession) | **GET** /app/cash-sessions/{id} | Una sesion de caja con su arqueo
[*AppCashApi*](doc/AppCashApi.md) | [**getCurrentCashSession**](doc/AppCashApi.md#getcurrentcashsession) | **GET** /app/cash-sessions/current | La caja abierta, con su arqueo
[*AppCashApi*](doc/AppCashApi.md) | [**listAppointmentSales**](doc/AppCashApi.md#listappointmentsales) | **GET** /app/appointments/{id}/sales | Lo cobrado de una cita
[*AppCashApi*](doc/AppCashApi.md) | [**listCashSessionSales**](doc/AppCashApi.md#listcashsessionsales) | **GET** /app/cash-sessions/{id}/sales | Ventas cobradas en una sesion de caja
[*AppCashApi*](doc/AppCashApi.md) | [**listCashSessions**](doc/AppCashApi.md#listcashsessions) | **GET** /app/cash-sessions | Sesiones de caja de un periodo
[*AppCashApi*](doc/AppCashApi.md) | [**openCashSession**](doc/AppCashApi.md#opencashsession) | **POST** /app/cash-sessions | Abre la caja
[*AppCatalogApi*](doc/AppCatalogApi.md) | [**createCategory**](doc/AppCatalogApi.md#createcategory) | **POST** /app/catalog/categories | Crea una categoria
[*AppCatalogApi*](doc/AppCatalogApi.md) | [**createProduct**](doc/AppCatalogApi.md#createproduct) | **POST** /app/catalog/products | Crea un producto de venta
[*AppCatalogApi*](doc/AppCatalogApi.md) | [**createService**](doc/AppCatalogApi.md#createservice) | **POST** /app/catalog/services | Crea un servicio
[*AppCatalogApi*](doc/AppCatalogApi.md) | [**getEmployeeServices**](doc/AppCatalogApi.md#getemployeeservices) | **GET** /app/employees/{id}/services | Los servicios que hace una persona del equipo
[*AppCatalogApi*](doc/AppCatalogApi.md) | [**getService**](doc/AppCatalogApi.md#getservice) | **GET** /app/catalog/services/{id} | Detalle de un servicio
[*AppCatalogApi*](doc/AppCatalogApi.md) | [**listCategories**](doc/AppCatalogApi.md#listcategories) | **GET** /app/catalog/categories | Categorias del catalogo
[*AppCatalogApi*](doc/AppCatalogApi.md) | [**listProducts**](doc/AppCatalogApi.md#listproducts) | **GET** /app/catalog/products | Productos de venta
[*AppCatalogApi*](doc/AppCatalogApi.md) | [**listServices**](doc/AppCatalogApi.md#listservices) | **GET** /app/catalog/services | Servicios del catalogo
[*AppCatalogApi*](doc/AppCatalogApi.md) | [**listTaxTypes**](doc/AppCatalogApi.md#listtaxtypes) | **GET** /app/catalog/tax-types | Impuestos entre los que el centro elige
[*AppCatalogApi*](doc/AppCatalogApi.md) | [**setEmployeeServices**](doc/AppCatalogApi.md#setemployeeservices) | **PUT** /app/employees/{id}/services | Dice que servicios hace una persona del equipo
[*AppCatalogApi*](doc/AppCatalogApi.md) | [**updateCategory**](doc/AppCatalogApi.md#updatecategory) | **PUT** /app/catalog/categories/{id} | Actualiza una categoria
[*AppCatalogApi*](doc/AppCatalogApi.md) | [**updateProduct**](doc/AppCatalogApi.md#updateproduct) | **PUT** /app/catalog/products/{id} | Actualiza un producto de venta
[*AppCatalogApi*](doc/AppCatalogApi.md) | [**updateService**](doc/AppCatalogApi.md#updateservice) | **PUT** /app/catalog/services/{id} | Actualiza un servicio
[*AppCenterApi*](doc/AppCenterApi.md) | [**changePaymentMethodFee**](doc/AppCenterApi.md#changepaymentmethodfee) | **PUT** /app/center/payment-methods/{id}/fee | Dice la comision de un metodo de pago
[*AppCenterApi*](doc/AppCenterApi.md) | [**getBookingRules**](doc/AppCenterApi.md#getbookingrules) | **GET** /app/center/booking-rules | Reglas de reserva del centro
[*AppCenterApi*](doc/AppCenterApi.md) | [**getCashRules**](doc/AppCenterApi.md#getcashrules) | **GET** /app/center/cash-rules | Reglas de caja del centro
[*AppCenterApi*](doc/AppCenterApi.md) | [**getCenterLogo**](doc/AppCenterApi.md#getcenterlogo) | **GET** /app/center/logo | Logo del centro
[*AppCenterApi*](doc/AppCenterApi.md) | [**getClinicalRules**](doc/AppCenterApi.md#getclinicalrules) | **GET** /app/center/clinical-rules | Reglas clinicas del centro
[*AppCenterApi*](doc/AppCenterApi.md) | [**getOwnCenter**](doc/AppCenterApi.md#getowncenter) | **GET** /app/center | Centro del empleado que ha entrado
[*AppCenterApi*](doc/AppCenterApi.md) | [**listActivity**](doc/AppCenterApi.md#listactivity) | **GET** /app/center/activity-log | Registro de actividad del centro
[*AppCenterApi*](doc/AppCenterApi.md) | [**listPaymentMethods**](doc/AppCenterApi.md#listpaymentmethods) | **GET** /app/center/payment-methods | Metodos de pago del centro
[*AppCenterApi*](doc/AppCenterApi.md) | [**orderPaymentMethods**](doc/AppCenterApi.md#orderpaymentmethods) | **PUT** /app/center/payment-method-order | Ordena los metodos de pago
[*AppCenterApi*](doc/AppCenterApi.md) | [**removeCenterLogo**](doc/AppCenterApi.md#removecenterlogo) | **DELETE** /app/center/logo | Quita el logo del centro
[*AppCenterApi*](doc/AppCenterApi.md) | [**removeTicketPrinter**](doc/AppCenterApi.md#removeticketprinter) | **DELETE** /app/center/ticket-printer | Deja al centro sin impresora de tickets
[*AppCenterApi*](doc/AppCenterApi.md) | [**updateBookingRules**](doc/AppCenterApi.md#updatebookingrules) | **PUT** /app/center/booking-rules | Cambia las reglas de reserva del centro
[*AppCenterApi*](doc/AppCenterApi.md) | [**updateCashRules**](doc/AppCenterApi.md#updatecashrules) | **PUT** /app/center/cash-rules | Cambia las reglas de caja del centro
[*AppCenterApi*](doc/AppCenterApi.md) | [**updateClinicalRules**](doc/AppCenterApi.md#updateclinicalrules) | **PUT** /app/center/clinical-rules | Cambia las reglas clinicas del centro
[*AppCenterApi*](doc/AppCenterApi.md) | [**updatePaymentMethod**](doc/AppCenterApi.md#updatepaymentmethod) | **PUT** /app/center/payment-methods/{id} | Acepta o deja de aceptar un metodo de pago
[*AppCenterApi*](doc/AppCenterApi.md) | [**updateScreenLock**](doc/AppCenterApi.md#updatescreenlock) | **PUT** /app/center/screen-lock | Cambia el bloqueo de la pantalla del centro
[*AppCenterApi*](doc/AppCenterApi.md) | [**updateTicketPrinter**](doc/AppCenterApi.md#updateticketprinter) | **PUT** /app/center/ticket-printer | Configura la impresora de tickets del centro
[*AppCenterApi*](doc/AppCenterApi.md) | [**uploadCenterLogo**](doc/AppCenterApi.md#uploadcenterlogo) | **PUT** /app/center/logo | Sube el logo del centro
[*AppClientMaintenanceApi*](doc/AppClientMaintenanceApi.md) | [**confirmClientImport**](doc/AppClientMaintenanceApi.md#confirmclientimport) | **POST** /app/clients/imports/{id}/confirmation | Confirma una importacion
[*AppClientMaintenanceApi*](doc/AppClientMaintenanceApi.md) | [**getClientImportTemplate**](doc/AppClientMaintenanceApi.md#getclientimporttemplate) | **GET** /app/clients/imports/template | Plantilla para importar clientas
[*AppClientMaintenanceApi*](doc/AppClientMaintenanceApi.md) | [**mergeClient**](doc/AppClientMaintenanceApi.md#mergeclient) | **POST** /app/clients/{id}/merge | Fusiona una ficha duplicada en esta
[*AppClientMaintenanceApi*](doc/AppClientMaintenanceApi.md) | [**uploadClientImport**](doc/AppClientMaintenanceApi.md#uploadclientimport) | **POST** /app/clients/imports | Sube un archivo de clientas y devuelve la vista previa
[*AppClientsApi*](doc/AppClientsApi.md) | [**anonymizeClient**](doc/AppClientsApi.md#anonymizeclient) | **DELETE** /app/clients/{id} | Suprime los datos personales de una clienta
[*AppClientsApi*](doc/AppClientsApi.md) | [**createClientTag**](doc/AppClientsApi.md#createclienttag) | **POST** /app/client-tags | Crea una etiqueta
[*AppClientsApi*](doc/AppClientsApi.md) | [**findClientDuplicates**](doc/AppClientsApi.md#findclientduplicates) | **GET** /app/clients/duplicates | Posibles duplicados de una clienta
[*AppClientsApi*](doc/AppClientsApi.md) | [**getClient**](doc/AppClientsApi.md#getclient) | **GET** /app/clients/{id} | Ficha de datos de una clienta
[*AppClientsApi*](doc/AppClientsApi.md) | [**getClientVisit**](doc/AppClientsApi.md#getclientvisit) | **GET** /app/clients/{id}/visits/{appointmentId} | Una cita de una clienta
[*AppClientsApi*](doc/AppClientsApi.md) | [**listClientAuthorizations**](doc/AppClientsApi.md#listclientauthorizations) | **GET** /app/clients/{id}/authorizations | Autorizaciones de una clienta
[*AppClientsApi*](doc/AppClientsApi.md) | [**listClientDocumentTypes**](doc/AppClientsApi.md#listclientdocumenttypes) | **GET** /app/clients/document-types | Tipos de documento de identidad de una clienta
[*AppClientsApi*](doc/AppClientsApi.md) | [**listClientTags**](doc/AppClientsApi.md#listclienttags) | **GET** /app/client-tags | Etiquetas de clientas del centro
[*AppClientsApi*](doc/AppClientsApi.md) | [**listClientVisits**](doc/AppClientsApi.md#listclientvisits) | **GET** /app/clients/{id}/visits | Las citas de una clienta
[*AppClientsApi*](doc/AppClientsApi.md) | [**recordClientAuthorization**](doc/AppClientsApi.md#recordclientauthorization) | **POST** /app/clients/{id}/authorizations | Guarda una respuesta de la clienta a una autorizacion
[*AppClientsApi*](doc/AppClientsApi.md) | [**registerClient**](doc/AppClientsApi.md#registerclient) | **POST** /app/clients | Da de alta una clienta
[*AppClientsApi*](doc/AppClientsApi.md) | [**searchClients**](doc/AppClientsApi.md#searchclients) | **GET** /app/clients | Busca clientas
[*AppClientsApi*](doc/AppClientsApi.md) | [**updateClient**](doc/AppClientsApi.md#updateclient) | **PUT** /app/clients/{id} | Rectifica los datos de una clienta
[*AppClientsApi*](doc/AppClientsApi.md) | [**updateClientTag**](doc/AppClientsApi.md#updateclienttag) | **PUT** /app/client-tags/{id} | Actualiza una etiqueta
[*AppClinicalApi*](doc/AppClinicalApi.md) | [**addAllergyTest**](doc/AppClinicalApi.md#addallergytest) | **POST** /app/clients/{id}/allergy-tests | Anota una prueba de alergia
[*AppClinicalApi*](doc/AppClinicalApi.md) | [**addClientAlert**](doc/AppClinicalApi.md#addclientalert) | **POST** /app/clients/{id}/alerts | Anota una alerta en la ficha
[*AppClinicalApi*](doc/AppClinicalApi.md) | [**addSessionPhoto**](doc/AppClinicalApi.md#addsessionphoto) | **POST** /app/appointments/{id}/lines/{lineId}/photos | Anade una foto de la sesion
[*AppClinicalApi*](doc/AppClinicalApi.md) | [**deactivateClientAlert**](doc/AppClinicalApi.md#deactivateclientalert) | **DELETE** /app/clinical/alerts/{id} | Desactiva una alerta
[*AppClinicalApi*](doc/AppClinicalApi.md) | [**getClientMode**](doc/AppClinicalApi.md#getclientmode) | **GET** /app/appointments/{id}/client-mode | Lo que la clienta tiene que rellenar y firmar
[*AppClinicalApi*](doc/AppClinicalApi.md) | [**getClinicalRecord**](doc/AppClinicalApi.md#getclinicalrecord) | **GET** /app/clients/{id}/clinical-record | Ficha clinica de una clienta
[*AppClinicalApi*](doc/AppClinicalApi.md) | [**getClinicalSummary**](doc/AppClinicalApi.md#getclinicalsummary) | **GET** /app/clients/{id}/clinical-summary | Resumen de la ficha clinica, sin su contenido
[*AppClinicalApi*](doc/AppClinicalApi.md) | [**getDocumentFile**](doc/AppClinicalApi.md#getdocumentfile) | **GET** /app/clinical/documents/{id}/file | Archivo de un documento firmado
[*AppClinicalApi*](doc/AppClinicalApi.md) | [**getPhotoFile**](doc/AppClinicalApi.md#getphotofile) | **GET** /app/clinical/photos/{id}/file | Archivo de una foto de sesion
[*AppClinicalApi*](doc/AppClinicalApi.md) | [**getSessionNote**](doc/AppClinicalApi.md#getsessionnote) | **GET** /app/appointments/{id}/lines/{lineId}/session-note | La nota de un servicio y los campos de su plantilla
[*AppClinicalApi*](doc/AppClinicalApi.md) | [**listClinicalAccesses**](doc/AppClinicalApi.md#listclinicalaccesses) | **GET** /app/clinical/access-log | Registro de accesos a fichas clinicas
[*AppClinicalApi*](doc/AppClinicalApi.md) | [**listSessionPhotos**](doc/AppClinicalApi.md#listsessionphotos) | **GET** /app/appointments/{id}/lines/{lineId}/photos | Fotos ya guardadas de la sesion de un servicio
[*AppClinicalApi*](doc/AppClinicalApi.md) | [**listSignedDocuments**](doc/AppClinicalApi.md#listsigneddocuments) | **GET** /app/clients/{id}/signed-documents | Lo que ha firmado una clienta
[*AppClinicalApi*](doc/AppClinicalApi.md) | [**saveSessionNote**](doc/AppClinicalApi.md#savesessionnote) | **PUT** /app/appointments/{id}/lines/{lineId}/session-note | Guarda la nota de un servicio
[*AppClinicalApi*](doc/AppClinicalApi.md) | [**signConsent**](doc/AppClinicalApi.md#signconsent) | **POST** /app/appointments/{id}/lines/{lineId}/consent | La clienta firma el consentimiento de un servicio
[*AppClinicalApi*](doc/AppClinicalApi.md) | [**submitHealthQuestionnaire**](doc/AppClinicalApi.md#submithealthquestionnaire) | **POST** /app/appointments/{id}/client-mode/health-questionnaire | La clienta responde el cuestionario de salud
[*AppDevicesApi*](doc/AppDevicesApi.md) | [**listDevices**](doc/AppDevicesApi.md#listdevices) | **GET** /app/devices | Dispositivos del centro
[*AppDevicesApi*](doc/AppDevicesApi.md) | [**unlinkDevice**](doc/AppDevicesApi.md#unlinkdevice) | **DELETE** /app/devices/{id} | Desvincula un dispositivo
[*AppEmployeesApi*](doc/AppEmployeesApi.md) | [**createEmployee**](doc/AppEmployeesApi.md#createemployee) | **POST** /app/employees | Da de alta un empleado
[*AppEmployeesApi*](doc/AppEmployeesApi.md) | [**createEmployeeLevel**](doc/AppEmployeesApi.md#createemployeelevel) | **POST** /app/employee-levels | Define un nivel de profesional
[*AppEmployeesApi*](doc/AppEmployeesApi.md) | [**listEmployeeLevels**](doc/AppEmployeesApi.md#listemployeelevels) | **GET** /app/employee-levels | Niveles de profesional del centro
[*AppEmployeesApi*](doc/AppEmployeesApi.md) | [**listEmployees**](doc/AppEmployeesApi.md#listemployees) | **GET** /app/employees | Empleados del centro
[*AppEmployeesApi*](doc/AppEmployeesApi.md) | [**listProfessionals**](doc/AppEmployeesApi.md#listprofessionals) | **GET** /app/professionals | Profesionales del centro
[*AppEmployeesApi*](doc/AppEmployeesApi.md) | [**setEmployeePin**](doc/AppEmployeesApi.md#setemployeepin) | **PUT** /app/employees/{id}/pin | Pone o restablece el PIN de un empleado
[*AppEmployeesApi*](doc/AppEmployeesApi.md) | [**updateEmployee**](doc/AppEmployeesApi.md#updateemployee) | **PUT** /app/employees/{id} | Actualiza la ficha, los roles y los permisos de un empleado
[*AppEmployeesApi*](doc/AppEmployeesApi.md) | [**updateEmployeeLevel**](doc/AppEmployeesApi.md#updateemployeelevel) | **PUT** /app/employee-levels/{id} | Actualiza un nivel de profesional
[*AppExportsApi*](doc/AppExportsApi.md) | [**listDataExports**](doc/AppExportsApi.md#listdataexports) | **GET** /app/center/exports | Exportaciones pedidas
[*AppExportsApi*](doc/AppExportsApi.md) | [**requestCenterExport**](doc/AppExportsApi.md#requestcenterexport) | **POST** /app/center/exports | Pide la exportacion completa de los datos del centro
[*AppExportsApi*](doc/AppExportsApi.md) | [**requestClientExport**](doc/AppExportsApi.md#requestclientexport) | **POST** /app/clients/{id}/export | Exporta los datos de una clienta
[*AppFlowApi*](doc/AppFlowApi.md) | [**completeFlowRegistration**](doc/AppFlowApi.md#completeflowregistration) | **POST** /app/appointments/{id}/flow/registration | Los datos de la clienta ya estan completos
[*AppFlowApi*](doc/AppFlowApi.md) | [**createSkipReason**](doc/AppFlowApi.md#createskipreason) | **POST** /app/skip-reasons | Crea un motivo de omision
[*AppFlowApi*](doc/AppFlowApi.md) | [**getAppointmentFlow**](doc/AppFlowApi.md#getappointmentflow) | **GET** /app/appointments/{id}/flow | Flujo guiado de una cita
[*AppFlowApi*](doc/AppFlowApi.md) | [**getMyDay**](doc/AppFlowApi.md#getmyday) | **GET** /app/my-day | Mi dia
[*AppFlowApi*](doc/AppFlowApi.md) | [**listAwaitingConsent**](doc/AppFlowApi.md#listawaitingconsent) | **GET** /app/agenda/awaiting-consent | Servicios del dia a los que les falta la firma
[*AppFlowApi*](doc/AppFlowApi.md) | [**listSkipReasons**](doc/AppFlowApi.md#listskipreasons) | **GET** /app/skip-reasons | Motivos de omision del centro
[*AppFlowApi*](doc/AppFlowApi.md) | [**recordFlowAuthorization**](doc/AppFlowApi.md#recordflowauthorization) | **POST** /app/appointments/{id}/flow/authorizations | La clienta acepta o rechaza algo en la tablet
[*AppFlowApi*](doc/AppFlowApi.md) | [**requestConsentAgain**](doc/AppFlowApi.md#requestconsentagain) | **POST** /app/appointments/{id}/lines/{lineId}/consent-renewal | Pide firmar de nuevo un consentimiento que seguia vigente
[*AppFlowApi*](doc/AppFlowApi.md) | [**skipFlowStep**](doc/AppFlowApi.md#skipflowstep) | **POST** /app/appointments/{id}/flow/steps/{stepId}/skip | Omite un paso
[*AppFlowApi*](doc/AppFlowApi.md) | [**updateSkipReason**](doc/AppFlowApi.md#updateskipreason) | **PUT** /app/skip-reasons/{id} | Cambia el texto o el estado de un motivo de omision
[*AppMessagesApi*](doc/AppMessagesApi.md) | [**getRescheduleNotice**](doc/AppMessagesApi.md#getreschedulenotice) | **GET** /app/appointments/{id}/reschedule-notice | El aviso de una cita movida, para enviarlo por WhatsApp
[*AppMessagesApi*](doc/AppMessagesApi.md) | [**listMessageTemplates**](doc/AppMessagesApi.md#listmessagetemplates) | **GET** /app/message-templates | Plantillas de mensaje del centro
[*AppMessagesApi*](doc/AppMessagesApi.md) | [**listReminders**](doc/AppMessagesApi.md#listreminders) | **GET** /app/reminders | Recordatorios de manana
[*AppMessagesApi*](doc/AppMessagesApi.md) | [**markReminderSent**](doc/AppMessagesApi.md#markremindersent) | **POST** /app/reminders/{id}/sent | Marca un recordatorio como enviado
[*AppMessagesApi*](doc/AppMessagesApi.md) | [**resetMessageTemplate**](doc/AppMessagesApi.md#resetmessagetemplate) | **DELETE** /app/message-templates/{kind}/{channel} | Vuelve al texto por defecto de un mensaje
[*AppMessagesApi*](doc/AppMessagesApi.md) | [**updateMessageTemplate**](doc/AppMessagesApi.md#updatemessagetemplate) | **PUT** /app/message-templates/{kind}/{channel} | Escribe el texto de un mensaje
[*AppOfflineApi*](doc/AppOfflineApi.md) | [**syncOfflineActions**](doc/AppOfflineApi.md#syncofflineactions) | **POST** /app/offline/actions | Sincroniza lo registrado sin conexion
[*AppOnboardingApi*](doc/AppOnboardingApi.md) | [**adoptBaseCatalog**](doc/AppOnboardingApi.md#adoptbasecatalog) | **POST** /app/onboarding/base-catalog | Adopta servicios del catalogo base
[*AppOnboardingApi*](doc/AppOnboardingApi.md) | [**getBusinessData**](doc/AppOnboardingApi.md#getbusinessdata) | **GET** /app/onboarding/business-data | Datos del negocio
[*AppOnboardingApi*](doc/AppOnboardingApi.md) | [**getBusinessDataOptions**](doc/AppOnboardingApi.md#getbusinessdataoptions) | **GET** /app/onboarding/business-data/options | Entre que se elige al rellenar los datos del negocio
[*AppOnboardingApi*](doc/AppOnboardingApi.md) | [**getOnboarding**](doc/AppOnboardingApi.md#getonboarding) | **GET** /app/onboarding | Progreso del alta guiada
[*AppOnboardingApi*](doc/AppOnboardingApi.md) | [**listBaseCatalog**](doc/AppOnboardingApi.md#listbasecatalog) | **GET** /app/onboarding/base-catalog | Catalogo base que la plataforma propone
[*AppOnboardingApi*](doc/AppOnboardingApi.md) | [**markOnboardingStep**](doc/AppOnboardingApi.md#markonboardingstep) | **PUT** /app/onboarding/steps/{step} | Marca un paso del alta
[*AppOnboardingApi*](doc/AppOnboardingApi.md) | [**updateBusinessData**](doc/AppOnboardingApi.md#updatebusinessdata) | **PUT** /app/onboarding/business-data | Guarda los datos del negocio y a que se dedica el centro
[*AppReportsApi*](doc/AppReportsApi.md) | [**exportReport**](doc/AppReportsApi.md#exportreport) | **GET** /app/reports/{block}/export | Informe en Excel
[*AppReportsApi*](doc/AppReportsApi.md) | [**getReport**](doc/AppReportsApi.md#getreport) | **GET** /app/reports/{block} | Informe de un bloque en un periodo
[*AppResourcesApi*](doc/AppResourcesApi.md) | [**createEquipment**](doc/AppResourcesApi.md#createequipment) | **POST** /app/equipment | Da de alta un equipo
[*AppResourcesApi*](doc/AppResourcesApi.md) | [**createResourceBlock**](doc/AppResourcesApi.md#createresourceblock) | **POST** /app/resource-blocks | Bloquea una cabina o un equipo
[*AppResourcesApi*](doc/AppResourcesApi.md) | [**createRoom**](doc/AppResourcesApi.md#createroom) | **POST** /app/rooms | Da de alta una cabina
[*AppResourcesApi*](doc/AppResourcesApi.md) | [**deleteResourceBlock**](doc/AppResourcesApi.md#deleteresourceblock) | **DELETE** /app/resource-blocks/{id} | Quita un bloqueo
[*AppResourcesApi*](doc/AppResourcesApi.md) | [**listEquipment**](doc/AppResourcesApi.md#listequipment) | **GET** /app/equipment | Equipos del centro
[*AppResourcesApi*](doc/AppResourcesApi.md) | [**listResourceBlocks**](doc/AppResourcesApi.md#listresourceblocks) | **GET** /app/resource-blocks | Bloqueos de cabinas y equipos en un periodo
[*AppResourcesApi*](doc/AppResourcesApi.md) | [**listRooms**](doc/AppResourcesApi.md#listrooms) | **GET** /app/rooms | Cabinas del centro
[*AppResourcesApi*](doc/AppResourcesApi.md) | [**updateEquipment**](doc/AppResourcesApi.md#updateequipment) | **PUT** /app/equipment/{id} | Actualiza un equipo
[*AppResourcesApi*](doc/AppResourcesApi.md) | [**updateRoom**](doc/AppResourcesApi.md#updateroom) | **PUT** /app/rooms/{id} | Actualiza una cabina
[*AppSaleFollowUpApi*](doc/AppSaleFollowUpApi.md) | [**addSaleExtraService**](doc/AppSaleFollowUpApi.md#addsaleextraservice) | **POST** /app/sales/{id}/extra-services | Anade a la venta de una cita un servicio extra que se hizo
[*AppSaleFollowUpApi*](doc/AppSaleFollowUpApi.md) | [**assignSaleClient**](doc/AppSaleFollowUpApi.md#assignsaleclient) | **PUT** /app/sales/{id}/client | Pone una venta rapida a nombre de una clienta
[*AppSaleFollowUpApi*](doc/AppSaleFollowUpApi.md) | [**listSaleRefunds**](doc/AppSaleFollowUpApi.md#listsalerefunds) | **GET** /app/sales/{id}/refunds | Devoluciones parciales de una venta
[*AppSaleFollowUpApi*](doc/AppSaleFollowUpApi.md) | [**prepareSaleTicketWhatsapp**](doc/AppSaleFollowUpApi.md#preparesaleticketwhatsapp) | **POST** /app/sales/{id}/ticket/whatsapp | Prepara el ticket de una venta para enviarlo por WhatsApp
[*AppSaleFollowUpApi*](doc/AppSaleFollowUpApi.md) | [**refundSaleLines**](doc/AppSaleFollowUpApi.md#refundsalelines) | **POST** /app/sales/{id}/refunds | Devuelve parte de una venta cobrada
[*AppSaleFollowUpApi*](doc/AppSaleFollowUpApi.md) | [**removeSaleClient**](doc/AppSaleFollowUpApi.md#removesaleclient) | **DELETE** /app/sales/{id}/client | Deja de paso una venta rapida que aun se prepara
[*AppSaleFollowUpApi*](doc/AppSaleFollowUpApi.md) | [**sendSaleTicket**](doc/AppSaleFollowUpApi.md#sendsaleticket) | **POST** /app/sales/{id}/ticket/delivery | Envia el ticket de una venta por email
[*AppSalesApi*](doc/AppSalesApi.md) | [**discardSale**](doc/AppSalesApi.md#discardsale) | **POST** /app/sales/{id}/discard | Descarta una venta sin cobrar
[*AppSalesApi*](doc/AppSalesApi.md) | [**getAppointmentDeposit**](doc/AppSalesApi.md#getappointmentdeposit) | **GET** /app/appointments/{id}/deposit | El adelanto de una cita
[*AppSalesApi*](doc/AppSalesApi.md) | [**getClientCredit**](doc/AppSalesApi.md#getclientcredit) | **GET** /app/clients/{id}/credit | Saldo a favor de una clienta
[*AppSalesApi*](doc/AppSalesApi.md) | [**getSale**](doc/AppSalesApi.md#getsale) | **GET** /app/sales/{id} | Detalle de una venta
[*AppSalesApi*](doc/AppSalesApi.md) | [**getSaleDocumentOptions**](doc/AppSalesApi.md#getsaledocumentoptions) | **GET** /app/sales/document-options | Comprobantes que el centro puede dar al cobrar
[*AppSalesApi*](doc/AppSalesApi.md) | [**getSaleTicket**](doc/AppSalesApi.md#getsaleticket) | **GET** /app/sales/{id}/ticket | Ticket de una venta
[*AppSalesApi*](doc/AppSalesApi.md) | [**getSampleTicket**](doc/AppSalesApi.md#getsampleticket) | **GET** /app/sales/ticket-sample | Ticket de muestra, para probar la impresora
[*AppSalesApi*](doc/AppSalesApi.md) | [**listPendingCharges**](doc/AppSalesApi.md#listpendingcharges) | **GET** /app/sales/pending | Citas pendientes de cobro
[*AppSalesApi*](doc/AppSalesApi.md) | [**listUndecidedDeposits**](doc/AppSalesApi.md#listundecideddeposits) | **GET** /app/deposits/undecided | Adelantos de citas que acabaron sin servicio y siguen sin decidir
[*AppSalesApi*](doc/AppSalesApi.md) | [**openQuickSale**](doc/AppSalesApi.md#openquicksale) | **POST** /app/sales/quick | Abre una venta rapida
[*AppSalesApi*](doc/AppSalesApi.md) | [**paySale**](doc/AppSalesApi.md#paysale) | **POST** /app/sales/{id}/payment | Cobra una venta
[*AppSalesApi*](doc/AppSalesApi.md) | [**prepareAppointmentSale**](doc/AppSalesApi.md#prepareappointmentsale) | **POST** /app/appointments/{id}/sale | Prepara la venta de una cita
[*AppSalesApi*](doc/AppSalesApi.md) | [**prepareDepositSale**](doc/AppSalesApi.md#preparedepositsale) | **POST** /app/appointments/{id}/deposit-sale | Prepara el cobro del adelanto de una cita
[*AppSalesApi*](doc/AppSalesApi.md) | [**refundClientCredit**](doc/AppSalesApi.md#refundclientcredit) | **POST** /app/clients/{id}/credit/refund | Devuelve saldo a favor en dinero
[*AppSalesApi*](doc/AppSalesApi.md) | [**resolveDeposit**](doc/AppSalesApi.md#resolvedeposit) | **POST** /app/deposits/{id}/resolution | Decide que pasa con el adelanto de una cita cancelada
[*AppSalesApi*](doc/AppSalesApi.md) | [**updateSale**](doc/AppSalesApi.md#updatesale) | **PUT** /app/sales/{id} | Cambia una venta abierta
[*AppSalesApi*](doc/AppSalesApi.md) | [**voidSale**](doc/AppSalesApi.md#voidsale) | **POST** /app/sales/{id}/void | Anula una venta cobrada
[*AppSchedulesApi*](doc/AppSchedulesApi.md) | [**addScheduleException**](doc/AppSchedulesApi.md#addscheduleexception) | **POST** /app/schedule-exceptions | Anade una excepcion de horario
[*AppSchedulesApi*](doc/AppSchedulesApi.md) | [**assignSchedulePattern**](doc/AppSchedulesApi.md#assignschedulepattern) | **POST** /app/employees/{id}/schedule-patterns | Asigna un patron de horario a un empleado
[*AppSchedulesApi*](doc/AppSchedulesApi.md) | [**createShiftTemplate**](doc/AppSchedulesApi.md#createshifttemplate) | **POST** /app/shift-templates | Define un turno tipo
[*AppSchedulesApi*](doc/AppSchedulesApi.md) | [**getWorkSchedule**](doc/AppSchedulesApi.md#getworkschedule) | **GET** /app/work-schedule | Cuadrante - que horario hace cada empleado cada dia
[*AppSchedulesApi*](doc/AppSchedulesApi.md) | [**listScheduleExceptions**](doc/AppSchedulesApi.md#listscheduleexceptions) | **GET** /app/schedule-exceptions | Excepciones de horario en un periodo
[*AppSchedulesApi*](doc/AppSchedulesApi.md) | [**listSchedulePatterns**](doc/AppSchedulesApi.md#listschedulepatterns) | **GET** /app/employees/{id}/schedule-patterns | Patrones de horario de un empleado
[*AppSchedulesApi*](doc/AppSchedulesApi.md) | [**listShiftTemplates**](doc/AppSchedulesApi.md#listshifttemplates) | **GET** /app/shift-templates | Turnos tipo del centro
[*AppSchedulesApi*](doc/AppSchedulesApi.md) | [**removeScheduleException**](doc/AppSchedulesApi.md#removescheduleexception) | **DELETE** /app/schedule-exceptions/{id} | Elimina una excepcion de horario
[*AppSchedulesApi*](doc/AppSchedulesApi.md) | [**updateShiftTemplate**](doc/AppSchedulesApi.md#updateshifttemplate) | **PUT** /app/shift-templates/{id} | Actualiza un turno tipo
[*AppTemplatesApi*](doc/AppTemplatesApi.md) | [**adoptBaseTemplateUpdate**](doc/AppTemplatesApi.md#adoptbasetemplateupdate) | **POST** /app/catalog/templates/{id}/base-adoption | Adopta la ultima version de la plantilla base
[*AppTemplatesApi*](doc/AppTemplatesApi.md) | [**createSessionNoteTemplate**](doc/AppTemplatesApi.md#createsessionnotetemplate) | **POST** /app/catalog/session-note-templates | Crea una plantilla de notas de sesion
[*AppTemplatesApi*](doc/AppTemplatesApi.md) | [**createTemplate**](doc/AppTemplatesApi.md#createtemplate) | **POST** /app/catalog/templates | Crea una plantilla
[*AppTemplatesApi*](doc/AppTemplatesApi.md) | [**discardTemplate**](doc/AppTemplatesApi.md#discardtemplate) | **DELETE** /app/catalog/templates/{id} | Descarta una plantilla que nunca se ha publicado
[*AppTemplatesApi*](doc/AppTemplatesApi.md) | [**discardTemplateDraft**](doc/AppTemplatesApi.md#discardtemplatedraft) | **DELETE** /app/catalog/templates/{id}/draft | Descarta el borrador de una plantilla ya publicada
[*AppTemplatesApi*](doc/AppTemplatesApi.md) | [**listBaseTemplates**](doc/AppTemplatesApi.md#listbasetemplates) | **GET** /app/catalog/base-templates | Biblioteca base de plantillas
[*AppTemplatesApi*](doc/AppTemplatesApi.md) | [**listSessionNoteTemplates**](doc/AppTemplatesApi.md#listsessionnotetemplates) | **GET** /app/catalog/session-note-templates | Plantillas de notas de sesion
[*AppTemplatesApi*](doc/AppTemplatesApi.md) | [**listTemplates**](doc/AppTemplatesApi.md#listtemplates) | **GET** /app/catalog/templates | Plantillas de documentos del centro
[*AppTemplatesApi*](doc/AppTemplatesApi.md) | [**publishTemplateDraft**](doc/AppTemplatesApi.md#publishtemplatedraft) | **POST** /app/catalog/templates/{id}/draft/publication | Publica el borrador de una plantilla
[*AppTemplatesApi*](doc/AppTemplatesApi.md) | [**saveTemplateDraft**](doc/AppTemplatesApi.md#savetemplatedraft) | **PUT** /app/catalog/templates/{id}/draft | Guarda el borrador de una plantilla
[*AppTemplatesApi*](doc/AppTemplatesApi.md) | [**setConsentValidity**](doc/AppTemplatesApi.md#setconsentvalidity) | **PUT** /app/catalog/templates/{id}/consent-validity | Dice cada cuanto se firma un consentimiento
[*AppTemplatesApi*](doc/AppTemplatesApi.md) | [**updateSessionNoteTemplate**](doc/AppTemplatesApi.md#updatesessionnotetemplate) | **PUT** /app/catalog/session-note-templates/{id} | Actualiza una plantilla de notas de sesion
[*AppTemplatesApi*](doc/AppTemplatesApi.md) | [**updateTemplate**](doc/AppTemplatesApi.md#updatetemplate) | **PUT** /app/catalog/templates/{id} | Cambia el nombre o el estado de una plantilla
[*AppVersionApi*](doc/AppVersionApi.md) | [**getAppVersionPolicy**](doc/AppVersionApi.md#getappversionpolicy) | **GET** /app/version-policy | Version minima de la app que el servidor admite


## Documentation For Models

 - [ActivityActor](doc/ActivityActor.md)
 - [ActivityPageResponse](doc/ActivityPageResponse.md)
 - [ActivityResponse](doc/ActivityResponse.md)
 - [AffectedAppointmentResponse](doc/AffectedAppointmentResponse.md)
 - [AffectedReason](doc/AffectedReason.md)
 - [AgendaChangesResponse](doc/AgendaChangesResponse.md)
 - [AllergyTestRequest](doc/AllergyTestRequest.md)
 - [AllergyTestResponse](doc/AllergyTestResponse.md)
 - [AppPlatform](doc/AppPlatform.md)
 - [AppVersionPolicyResponse](doc/AppVersionPolicyResponse.md)
 - [AppointmentCancellationCause](doc/AppointmentCancellationCause.md)
 - [AppointmentCancellationRequest](doc/AppointmentCancellationRequest.md)
 - [AppointmentClient](doc/AppointmentClient.md)
 - [AppointmentFlowResponse](doc/AppointmentFlowResponse.md)
 - [AppointmentLineRequest](doc/AppointmentLineRequest.md)
 - [AppointmentLineResponse](doc/AppointmentLineResponse.md)
 - [AppointmentLineStatus](doc/AppointmentLineStatus.md)
 - [AppointmentNotPerformedRequest](doc/AppointmentNotPerformedRequest.md)
 - [AppointmentOrigin](doc/AppointmentOrigin.md)
 - [AppointmentPaymentStatus](doc/AppointmentPaymentStatus.md)
 - [AppointmentPhase](doc/AppointmentPhase.md)
 - [AppointmentRequest](doc/AppointmentRequest.md)
 - [AppointmentResponse](doc/AppointmentResponse.md)
 - [AppointmentSlotResponse](doc/AppointmentSlotResponse.md)
 - [AppointmentWarning](doc/AppointmentWarning.md)
 - [AppointmentWarningCode](doc/AppointmentWarningCode.md)
 - [AttendanceIncidentResponse](doc/AttendanceIncidentResponse.md)
 - [AttendanceIncidentType](doc/AttendanceIncidentType.md)
 - [AuthorizationDecision](doc/AuthorizationDecision.md)
 - [AuthorizationType](doc/AuthorizationType.md)
 - [AvailabilityLineQuote](doc/AvailabilityLineQuote.md)
 - [AvailabilityLineRequest](doc/AvailabilityLineRequest.md)
 - [AvailabilityRequest](doc/AvailabilityRequest.md)
 - [AvailabilityResponse](doc/AvailabilityResponse.md)
 - [AwaitingConsentResponse](doc/AwaitingConsentResponse.md)
 - [BaseCatalogAdoptionRequest](doc/BaseCatalogAdoptionRequest.md)
 - [BaseCatalogAdoptionRequestServicesInner](doc/BaseCatalogAdoptionRequestServicesInner.md)
 - [BaseCatalogAdoptionResponse](doc/BaseCatalogAdoptionResponse.md)
 - [BaseServiceResponse](doc/BaseServiceResponse.md)
 - [BaseTemplateResponse](doc/BaseTemplateResponse.md)
 - [BookingRules](doc/BookingRules.md)
 - [BranchDayResponse](doc/BranchDayResponse.md)
 - [BranchDayStatus](doc/BranchDayStatus.md)
 - [BranchHolidayDecisionRequest](doc/BranchHolidayDecisionRequest.md)
 - [BranchHolidayResponse](doc/BranchHolidayResponse.md)
 - [BranchResponse](doc/BranchResponse.md)
 - [BranchUpdateRequest](doc/BranchUpdateRequest.md)
 - [BusinessData](doc/BusinessData.md)
 - [BusinessDataOptions](doc/BusinessDataOptions.md)
 - [BuyerDocumentTypeOption](doc/BuyerDocumentTypeOption.md)
 - [CashBreakdown](doc/CashBreakdown.md)
 - [CashClosingRequest](doc/CashClosingRequest.md)
 - [CashMethodTotal](doc/CashMethodTotal.md)
 - [CashMovementRequest](doc/CashMovementRequest.md)
 - [CashMovementResponse](doc/CashMovementResponse.md)
 - [CashMovementType](doc/CashMovementType.md)
 - [CashOpeningRequest](doc/CashOpeningRequest.md)
 - [CashRules](doc/CashRules.md)
 - [CashSaleEntry](doc/CashSaleEntry.md)
 - [CashSessionResponse](doc/CashSessionResponse.md)
 - [CashSessionSummary](doc/CashSessionSummary.md)
 - [CategoryCreateRequest](doc/CategoryCreateRequest.md)
 - [CategoryKind](doc/CategoryKind.md)
 - [CategoryResponse](doc/CategoryResponse.md)
 - [CategoryUpdateRequest](doc/CategoryUpdateRequest.md)
 - [CenterLogoRequest](doc/CenterLogoRequest.md)
 - [CenterTypeOption](doc/CenterTypeOption.md)
 - [ClientAlertRequest](doc/ClientAlertRequest.md)
 - [ClientAlertResponse](doc/ClientAlertResponse.md)
 - [ClientAlertType](doc/ClientAlertType.md)
 - [ClientAttendanceResponse](doc/ClientAttendanceResponse.md)
 - [ClientAuthorizationRequest](doc/ClientAuthorizationRequest.md)
 - [ClientAuthorizationResponse](doc/ClientAuthorizationResponse.md)
 - [ClientBookingResponse](doc/ClientBookingResponse.md)
 - [ClientCreditResponse](doc/ClientCreditResponse.md)
 - [ClientDocumentTypeResponse](doc/ClientDocumentTypeResponse.md)
 - [ClientFiscalData](doc/ClientFiscalData.md)
 - [ClientImportConfirmationRequest](doc/ClientImportConfirmationRequest.md)
 - [ClientImportRequest](doc/ClientImportRequest.md)
 - [ClientImportResponse](doc/ClientImportResponse.md)
 - [ClientImportRowResponse](doc/ClientImportRowResponse.md)
 - [ClientImportRowStatus](doc/ClientImportRowStatus.md)
 - [ClientImportStatus](doc/ClientImportStatus.md)
 - [ClientMergeRequest](doc/ClientMergeRequest.md)
 - [ClientModeResponse](doc/ClientModeResponse.md)
 - [ClientPageResponse](doc/ClientPageResponse.md)
 - [ClientRegistrationLevel](doc/ClientRegistrationLevel.md)
 - [ClientRequest](doc/ClientRequest.md)
 - [ClientResponse](doc/ClientResponse.md)
 - [ClientStatus](doc/ClientStatus.md)
 - [ClientSummaryResponse](doc/ClientSummaryResponse.md)
 - [ClientTagRequest](doc/ClientTagRequest.md)
 - [ClientTagResponse](doc/ClientTagResponse.md)
 - [ClientTermOption](doc/ClientTermOption.md)
 - [ClientVisitResponse](doc/ClientVisitResponse.md)
 - [ClientVisitService](doc/ClientVisitService.md)
 - [ClientVisitStatus](doc/ClientVisitStatus.md)
 - [ClientVisitsResponse](doc/ClientVisitsResponse.md)
 - [ClinicalAccessPageResponse](doc/ClinicalAccessPageResponse.md)
 - [ClinicalAccessResponse](doc/ClinicalAccessResponse.md)
 - [ClinicalQuestionnaire](doc/ClinicalQuestionnaire.md)
 - [ClinicalRecordResponse](doc/ClinicalRecordResponse.md)
 - [ClinicalResource](doc/ClinicalResource.md)
 - [ClinicalRules](doc/ClinicalRules.md)
 - [ClinicalSummaryResponse](doc/ClinicalSummaryResponse.md)
 - [ClosureCreateRequest](doc/ClosureCreateRequest.md)
 - [ClosureResponse](doc/ClosureResponse.md)
 - [ConsentCover](doc/ConsentCover.md)
 - [ConsentForm](doc/ConsentForm.md)
 - [ConsentSignatureRequest](doc/ConsentSignatureRequest.md)
 - [ConsentValidityRequest](doc/ConsentValidityRequest.md)
 - [CreditMovementResponse](doc/CreditMovementResponse.md)
 - [CreditOrigin](doc/CreditOrigin.md)
 - [CreditRefundRequest](doc/CreditRefundRequest.md)
 - [DataExportResponse](doc/DataExportResponse.md)
 - [DataExportScope](doc/DataExportScope.md)
 - [DayHoursSlot](doc/DayHoursSlot.md)
 - [DayReviewItemResponse](doc/DayReviewItemResponse.md)
 - [DayReviewPending](doc/DayReviewPending.md)
 - [DepositAppointmentEnding](doc/DepositAppointmentEnding.md)
 - [DepositDeadlineRequest](doc/DepositDeadlineRequest.md)
 - [DepositResponse](doc/DepositResponse.md)
 - [DepositStatus](doc/DepositStatus.md)
 - [DepositType](doc/DepositType.md)
 - [DeviceLinkRequest](doc/DeviceLinkRequest.md)
 - [DeviceLinkResponse](doc/DeviceLinkResponse.md)
 - [DeviceResponse](doc/DeviceResponse.md)
 - [DeviceStatus](doc/DeviceStatus.md)
 - [DeviceType](doc/DeviceType.md)
 - [Discount](doc/Discount.md)
 - [DiscountType](doc/DiscountType.md)
 - [EmployeeBlockRequest](doc/EmployeeBlockRequest.md)
 - [EmployeeBlockResponse](doc/EmployeeBlockResponse.md)
 - [EmployeeCreateRequest](doc/EmployeeCreateRequest.md)
 - [EmployeeLevelRequest](doc/EmployeeLevelRequest.md)
 - [EmployeeLevelResponse](doc/EmployeeLevelResponse.md)
 - [EmployeePinRequest](doc/EmployeePinRequest.md)
 - [EmployeeResponse](doc/EmployeeResponse.md)
 - [EmployeeRole](doc/EmployeeRole.md)
 - [EmployeeServicesRequest](doc/EmployeeServicesRequest.md)
 - [EmployeeServicesResponse](doc/EmployeeServicesResponse.md)
 - [EmployeeUpdateRequest](doc/EmployeeUpdateRequest.md)
 - [EquipmentRequest](doc/EquipmentRequest.md)
 - [EquipmentResponse](doc/EquipmentResponse.md)
 - [FieldError](doc/FieldError.md)
 - [FiscalDocumentKind](doc/FiscalDocumentKind.md)
 - [FiscalDocumentResponse](doc/FiscalDocumentResponse.md)
 - [FiscalDocumentStatus](doc/FiscalDocumentStatus.md)
 - [FlowAuthorizationRequest](doc/FlowAuthorizationRequest.md)
 - [FlowLine](doc/FlowLine.md)
 - [FlowStep](doc/FlowStep.md)
 - [FlowStepActor](doc/FlowStepActor.md)
 - [FlowStepStatus](doc/FlowStepStatus.md)
 - [FlowStepType](doc/FlowStepType.md)
 - [GuardianSignature](doc/GuardianSignature.md)
 - [HandoverLeftResponse](doc/HandoverLeftResponse.md)
 - [HandoverRequest](doc/HandoverRequest.md)
 - [HandoverResponse](doc/HandoverResponse.md)
 - [HandoverSummaryResponse](doc/HandoverSummaryResponse.md)
 - [HealthQuestionnaireRequest](doc/HealthQuestionnaireRequest.md)
 - [IncidentJustificationRequest](doc/IncidentJustificationRequest.md)
 - [LateCancellationPolicy](doc/LateCancellationPolicy.md)
 - [LevelPrice](doc/LevelPrice.md)
 - [LineNotPerformedRequest](doc/LineNotPerformedRequest.md)
 - [LineStartRequest](doc/LineStartRequest.md)
 - [MessageChannel](doc/MessageChannel.md)
 - [MessageKind](doc/MessageKind.md)
 - [MessageTemplateRequest](doc/MessageTemplateRequest.md)
 - [MessageTemplateResponse](doc/MessageTemplateResponse.md)
 - [NoShowDepositType](doc/NoShowDepositType.md)
 - [NoteFieldType](doc/NoteFieldType.md)
 - [OfflineActionRequest](doc/OfflineActionRequest.md)
 - [OfflineActionResult](doc/OfflineActionResult.md)
 - [OfflineActionType](doc/OfflineActionType.md)
 - [OfflineSyncRequest](doc/OfflineSyncRequest.md)
 - [OfflineSyncResponse](doc/OfflineSyncResponse.md)
 - [OnboardingResponse](doc/OnboardingResponse.md)
 - [OnboardingStep](doc/OnboardingStep.md)
 - [OnboardingStepMarkRequest](doc/OnboardingStepMarkRequest.md)
 - [OnboardingStepResponse](doc/OnboardingStepResponse.md)
 - [OnboardingStepStatus](doc/OnboardingStepStatus.md)
 - [OpeningHoursSlot](doc/OpeningHoursSlot.md)
 - [OwnCenterModule](doc/OwnCenterModule.md)
 - [OwnCenterResponse](doc/OwnCenterResponse.md)
 - [OwnCenterStatus](doc/OwnCenterStatus.md)
 - [PageMetadata](doc/PageMetadata.md)
 - [PaymentDirection](doc/PaymentDirection.md)
 - [PaymentMethodFeeRequest](doc/PaymentMethodFeeRequest.md)
 - [PaymentMethodKind](doc/PaymentMethodKind.md)
 - [PaymentMethodOrderRequest](doc/PaymentMethodOrderRequest.md)
 - [PaymentMethodResponse](doc/PaymentMethodResponse.md)
 - [PaymentMethodUpdateRequest](doc/PaymentMethodUpdateRequest.md)
 - [PendingChargeResponse](doc/PendingChargeResponse.md)
 - [PhaseType](doc/PhaseType.md)
 - [PhotoMoment](doc/PhotoMoment.md)
 - [PhotosPolicy](doc/PhotosPolicy.md)
 - [PinChangeRequest](doc/PinChangeRequest.md)
 - [PinEmployeeResponse](doc/PinEmployeeResponse.md)
 - [PinLoginRequest](doc/PinLoginRequest.md)
 - [PinScreenResponse](doc/PinScreenResponse.md)
 - [PriceSource](doc/PriceSource.md)
 - [ProblemDetail](doc/ProblemDetail.md)
 - [ProductRequest](doc/ProductRequest.md)
 - [ProductResponse](doc/ProductResponse.md)
 - [ProfessionalPrice](doc/ProfessionalPrice.md)
 - [ProfessionalResponse](doc/ProfessionalResponse.md)
 - [QuestionType](doc/QuestionType.md)
 - [QuestionnaireAnswer](doc/QuestionnaireAnswer.md)
 - [QuestionnaireAnswersKind](doc/QuestionnaireAnswersKind.md)
 - [QuestionnaireForm](doc/QuestionnaireForm.md)
 - [QuestionnaireMode](doc/QuestionnaireMode.md)
 - [QuestionnaireState](doc/QuestionnaireState.md)
 - [QuickSaleRequest](doc/QuickSaleRequest.md)
 - [RecurringAppointmentRequest](doc/RecurringAppointmentRequest.md)
 - [RecurringAppointmentResponse](doc/RecurringAppointmentResponse.md)
 - [RefundRequest](doc/RefundRequest.md)
 - [RegistrationLevel](doc/RegistrationLevel.md)
 - [ReminderResponse](doc/ReminderResponse.md)
 - [ReportBlock](doc/ReportBlock.md)
 - [ReportColumn](doc/ReportColumn.md)
 - [ReportMetric](doc/ReportMetric.md)
 - [ReportPeriod](doc/ReportPeriod.md)
 - [ReportResponse](doc/ReportResponse.md)
 - [ReportSpan](doc/ReportSpan.md)
 - [ReportTable](doc/ReportTable.md)
 - [ReportUnit](doc/ReportUnit.md)
 - [RescheduleNoticeResponse](doc/RescheduleNoticeResponse.md)
 - [ResourceBlockCreateRequest](doc/ResourceBlockCreateRequest.md)
 - [ResourceBlockResponse](doc/ResourceBlockResponse.md)
 - [ResourceType](doc/ResourceType.md)
 - [RoomRequest](doc/RoomRequest.md)
 - [RoomResponse](doc/RoomResponse.md)
 - [SaleClient](doc/SaleClient.md)
 - [SaleClientRequest](doc/SaleClientRequest.md)
 - [SaleDocumentOptionsResponse](doc/SaleDocumentOptionsResponse.md)
 - [SaleDocumentRequest](doc/SaleDocumentRequest.md)
 - [SaleDocumentTypeOption](doc/SaleDocumentTypeOption.md)
 - [SaleExtraServiceRequest](doc/SaleExtraServiceRequest.md)
 - [SaleKind](doc/SaleKind.md)
 - [SaleLineResponse](doc/SaleLineResponse.md)
 - [SaleLineType](doc/SaleLineType.md)
 - [SalePaymentItem](doc/SalePaymentItem.md)
 - [SalePaymentRequest](doc/SalePaymentRequest.md)
 - [SalePaymentResponse](doc/SalePaymentResponse.md)
 - [SaleProductLine](doc/SaleProductLine.md)
 - [SaleRefundLineResponse](doc/SaleRefundLineResponse.md)
 - [SaleRefundRequest](doc/SaleRefundRequest.md)
 - [SaleRefundResponse](doc/SaleRefundResponse.md)
 - [SaleResponse](doc/SaleResponse.md)
 - [SaleServiceDiscount](doc/SaleServiceDiscount.md)
 - [SaleStatus](doc/SaleStatus.md)
 - [SaleUpdateRequest](doc/SaleUpdateRequest.md)
 - [SaleVoidRequest](doc/SaleVoidRequest.md)
 - [ScheduleExceptionRequest](doc/ScheduleExceptionRequest.md)
 - [ScheduleExceptionResponse](doc/ScheduleExceptionResponse.md)
 - [ScheduleExceptionType](doc/ScheduleExceptionType.md)
 - [SchedulePatternDay](doc/SchedulePatternDay.md)
 - [SchedulePatternRequest](doc/SchedulePatternRequest.md)
 - [SchedulePatternResponse](doc/SchedulePatternResponse.md)
 - [ScreenLockRequest](doc/ScreenLockRequest.md)
 - [ServicePhase](doc/ServicePhase.md)
 - [ServiceRequest](doc/ServiceRequest.md)
 - [ServiceResponse](doc/ServiceResponse.md)
 - [ServiceSummaryResponse](doc/ServiceSummaryResponse.md)
 - [ServiceVariant](doc/ServiceVariant.md)
 - [SessionEmployeeResponse](doc/SessionEmployeeResponse.md)
 - [SessionNoteField](doc/SessionNoteField.md)
 - [SessionNoteFormResponse](doc/SessionNoteFormResponse.md)
 - [SessionNoteRequest](doc/SessionNoteRequest.md)
 - [SessionNoteResponse](doc/SessionNoteResponse.md)
 - [SessionNoteTemplateRequest](doc/SessionNoteTemplateRequest.md)
 - [SessionNoteTemplateResponse](doc/SessionNoteTemplateResponse.md)
 - [SessionNoteValue](doc/SessionNoteValue.md)
 - [SessionPhotoRequest](doc/SessionPhotoRequest.md)
 - [SessionPhotoResponse](doc/SessionPhotoResponse.md)
 - [SessionTokenResponse](doc/SessionTokenResponse.md)
 - [ShiftTemplateRequest](doc/ShiftTemplateRequest.md)
 - [ShiftTemplateResponse](doc/ShiftTemplateResponse.md)
 - [SignedDocumentResponse](doc/SignedDocumentResponse.md)
 - [SignedDocumentType](doc/SignedDocumentType.md)
 - [SkipReasonRequest](doc/SkipReasonRequest.md)
 - [SkipReasonResponse](doc/SkipReasonResponse.md)
 - [SkipReasonUpdateRequest](doc/SkipReasonUpdateRequest.md)
 - [SkippedOccurrence](doc/SkippedOccurrence.md)
 - [SlotResponse](doc/SlotResponse.md)
 - [SpecialDayRequest](doc/SpecialDayRequest.md)
 - [SpecialDayResponse](doc/SpecialDayResponse.md)
 - [StepSkipRequest](doc/StepSkipRequest.md)
 - [TaxRegimeOption](doc/TaxRegimeOption.md)
 - [TaxTypeResponse](doc/TaxTypeResponse.md)
 - [TemplateContent](doc/TemplateContent.md)
 - [TemplateCreateRequest](doc/TemplateCreateRequest.md)
 - [TemplateOrigin](doc/TemplateOrigin.md)
 - [TemplatePublicationRequest](doc/TemplatePublicationRequest.md)
 - [TemplateQuestion](doc/TemplateQuestion.md)
 - [TemplateResponse](doc/TemplateResponse.md)
 - [TemplateType](doc/TemplateType.md)
 - [TemplateUpdateRequest](doc/TemplateUpdateRequest.md)
 - [TemplateVersionResponse](doc/TemplateVersionResponse.md)
 - [TicketDeliveryRequest](doc/TicketDeliveryRequest.md)
 - [TicketDeliveryResponse](doc/TicketDeliveryResponse.md)
 - [TicketFormat](doc/TicketFormat.md)
 - [TicketPaper](doc/TicketPaper.md)
 - [TicketPrinterSetup](doc/TicketPrinterSetup.md)
 - [TicketWhatsappRequest](doc/TicketWhatsappRequest.md)
 - [TicketWhatsappResponse](doc/TicketWhatsappResponse.md)
 - [TimeRange](doc/TimeRange.md)
 - [TreatmentAnswers](doc/TreatmentAnswers.md)
 - [TreatmentQuestions](doc/TreatmentQuestions.md)
 - [UndecidedDepositResponse](doc/UndecidedDepositResponse.md)
 - [VisitAnswersResponse](doc/VisitAnswersResponse.md)
 - [VisitStatus](doc/VisitStatus.md)
 - [WaitlistBookingRequest](doc/WaitlistBookingRequest.md)
 - [WaitlistEntryRequest](doc/WaitlistEntryRequest.md)
 - [WaitlistEntryResponse](doc/WaitlistEntryResponse.md)
 - [WaitlistStatus](doc/WaitlistStatus.md)
 - [WeeklyOpeningHours](doc/WeeklyOpeningHours.md)
 - [WorkDayResponse](doc/WorkDayResponse.md)
 - [WorkDayStatus](doc/WorkDayStatus.md)


## Documentation For Authorization


Authentication schemes defined for the API:
### bearerAuth

- **Type**: HTTP Bearer Token authentication (JWT)

### identityAuth

- **Type**: HTTP Bearer Token authentication (JWT)


## Author



