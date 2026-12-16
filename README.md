# embed-front

Frontal de embed, en Flutter. Son dos aplicaciones:

- **La app del personal** de un centro (`apps/staff`): tablet Android en horizontal, y
  web. Habla con `embed-back` por la API de la app (`/app/**`).
- **El panel de plataforma** (`apps/backoffice`): web, de escritorio, para el equipo de
  la plataforma. Habla con `embed-back` por la API del panel (`/backoffice/**`). Ver
  [Panel de plataforma](#panel-de-plataforma).

- **Flutter 3.50** (Dart 3.14). Plataforma principal: tablet Android en horizontal. El mismo
  código compila para web.
- El contrato de `embed-back` es la fuente de verdad: el cliente de la API se **genera** a
  partir de él y nunca se escribe a mano.

> **Estado:** hechos el acceso y las vistas del día y de la semana de la agenda.
>
> - **Acceso:** comprobar al abrirse que la versión de la app sigue admitida, vincular el
>   dispositivo con la cuenta de una administradora, entrar con
>   PIN, bloqueo manual y por inactividad, cambio del PIN propio y reacción a los cortes de
>   sesión del servidor (dispositivo desvinculado, permisos cambiados, sesión caducada,
>   centro suspendido o bloqueado).
> - **Agenda:** el día por profesional, en la hora de la sede: turnos, citas con su
>   estado, esperas de los servicios por fases y bloqueos. Se pasa de un día a otro y se
>   pone al día sola cuando otra tablet cambia una cita. Es solo de consulta: reservar,
>   mover y cancelar aún no están.

## Estructura

```
embed-front/
├── apps/staff/              la app del personal
│   ├── lib/
│   │   ├── main.dart
│   │   ├── app/             raíz de composición y marco de la app (barra lateral, bloqueo)
│   │   ├── core/            lo que comparten todas: API, configuración, tema y componentes
│   │   ├── features/<nombre>/
│   │   │   ├── domain/      model/ y port/: Dart puro, sin Flutter ni HTTP
│   │   │   ├── application/ estado y casos de uso (Riverpod)
│   │   │   ├── data/        adaptadores de los puertos y traducción de los DTO
│   │   │   └── presentation/ pantallas y componentes
│   │   └── l10n/            textos (ARB); ninguno va fijo en el código
│   ├── test/                unitarios, de pantalla y de arquitectura
│   └── integration/         pruebas contra el back y el Keycloak reales
├── apps/backoffice/         el panel de plataforma: mismas capas que la app del personal
├── packages/embed_api/      cliente Dart de la app, generado desde el contrato. No se edita
├── packages/embed_backoffice_api/  cliente Dart del panel, generado. No se edita
├── packages/embed_shared/   lo que comparten las dos: colores, tema, componentes
│                            (también el panel lateral, `SidePanel`), tipografías,
│                            selector de fechas, fallos de la API, la entrada con
│                            Keycloak (`OidcSignIn`), validaciones en Dart puro
│                            (`validation/`), y lo que dice un documento (texto y
│                            preguntas) con su editor
└── tool/                    generación de los clientes y la impresora de tickets de mentira
```

Las funcionalidades siguen los contextos del back. Cada una depende solo de sí misma y de
`core`; las capas apuntan hacia el dominio:

| Capa | Puede conocer | No conoce |
|---|---|---|
| `domain` | Nada: Dart puro. De `embed_shared`, solo `templates/` y `validation/`, que también lo son | Flutter, HTTP, DTO, las demás capas |
| `application` | `domain` | El cliente de la API, los adaptadores, las pantallas |
| `data` | `domain`, `core`, el cliente generado | Las pantallas y el estado |
| `presentation` | `application`, `domain` | El cliente de la API y los adaptadores |

`test/architecture_test.dart` lo comprueba en cada ejecución. Quién implementa cada puerto
se decide en un solo sitio, `lib/app/composition.dart`, y `lib/app/shell` es el único que
junta las pantallas de varias funcionalidades.

**Lo que falla al cargar no se repite solo.** Riverpod, si no se le indica otra cosa,
vuelve a pedir por su cuenta hasta diez veces, durante más de medio minuto, cada carga que
falla, también las que el servidor rechaza y no van a cambiar; mientras tanto, quien espera
a que esa carga termine se queda esperando, y si la pantalla desaparece recibe un error que
nadie recoge. Las dos apps lo quitan pasando `retry: noRetry`
(`embed_shared/api/no_retry.dart`) a su `ProviderScope`, y las pruebas al suyo: la pantalla
dice el fallo en el momento y ofrece «Reintentar». Un `ProviderScope` o `ProviderContainer`
nuevo lo lleva siempre.

Las horas de la agenda son siempre las de la sede, nunca las del dispositivo. La API da
instantes; el adaptador de datos los pasa a la zona horaria de la sede y el dominio trabaja
con minutos desde su medianoche.

## El cliente de la API

`packages/embed_api` se genera con el mismo generador y la misma versión que usa el back
(OpenAPI Generator 7.27), y **solo con las operaciones que el frontal usa**, apuntadas en
`tool/api_operations.txt`. Al hacer una pantalla que llama a una operación nueva:

1. Se apunta su `operationId` en `tool/api_operations.txt`.
2. `python tool/generate_api.py`

El del panel se genera igual, desde su contrato (`openapi/backoffice`) y con su lista:
`tool/backoffice_operations.txt` y `python tool/generate_api.py --target backoffice`.

El script falla si una operación apuntada ya no existe en el contrato. Necesita Maven con
un JDK, y Dart.

Dos ajustes sobre lo que da el generador, para que lo enviado sea lo que el back espera:
las fechas sin hora se generan como texto `AAAA-MM-DD` (`tool/api-client/pom.xml`), y los
instantes que van como parámetro de consulta se envían en ISO 8601
(`lib/core/api/api_client.dart`). Si una pantalla necesita algo que la API no da, se cambia primero el
contrato en `embed-back`.

## Acceso

- **Administradoras:** se identifican en Keycloak (OpenID Connect, Authorization Code con
  PKCE) en el navegador del sistema. La contraseña no pasa por la app, se pide siempre
  (el dispositivo es compartido) y el token de Keycloak no se guarda: solo sirve para
  vincular el dispositivo o abrir la sesión.
- **Todo el personal, a diario:** PIN, en la pantalla de la app.
- El token del dispositivo se guarda cifrado. El token de acceso vive solo en memoria: al
  cerrar la app o bloquearse la sesión hay que volver a entrar.
- Los errores se deciden por el `code` del back (`ERR-XXX-NNN`), nunca por el estado HTTP.
  La correspondencia está en `features/access/data/access_api_gateway.dart`.
- Si la pantalla de PIN no puede traer el equipo, dice si es la red («No hay conexión con
  el servidor…») o un fallo, y «Reintentar» enseña que se está volviendo a pedir.

## Arrancar en local

Con `embed-back` en el 8081, Keycloak en el 8080 y los datos de ejemplo cargados (ver el
README de `embed-back`):

```bash
cd apps/staff
flutter pub get
flutter gen-l10n
flutter run -d chrome --web-port 3000     # web
flutter run                               # tablet o emulador Android
```

El puerto 3000 es el que el realm local admite como redirección. En una tablet o un
emulador, para que `localhost` sea este ordenador:

```bash
adb reverse tcp:8081 tcp:8081
adb reverse tcp:8080 tcp:8080
```

### En una tablet de verdad

Con el cable, igual que en el emulador: la tablet con la depuración por USB activada
(«Opciones de desarrollador»), los tres servicios locales arrancados en este ordenador y,
cada vez que se conecta, los dos `adb reverse` de arriba. Después, `flutter run`, o instalar
la versión de depuración ya compilada:

```bash
cd apps/staff
flutter build apk --debug
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

Vale desde Android 7 y lleva el código para los procesadores de las tablets (`arm64-v8a`).
Tiene que ser la versión de depuración: es la única que admite hablar por `http`, que es
como se sirven el back y Keycloak locales; la de perfil y la que se publica no. Va más
lenta que la definitiva, así que no sirve para juzgar la fluidez.

Sin cable (por la wifi) no está preparado: además de compilar con las direcciones de este
ordenador, el back y Keycloak tendrían que anunciar esa misma dirección en vez de
`localhost`, porque el servidor rechaza un acceso firmado para otra.

Para otro entorno, las direcciones se fijan al compilar:

| `--dart-define` | Para qué | Por defecto |
|---|---|---|
| `EMBED_API_URL` | Dirección del back | `http://localhost:8081` |
| `EMBED_IDENTITY_ISSUER` | Realm de Keycloak | `http://localhost:8080/realms/embed` |
| `EMBED_IDENTITY_CLIENT_ID` | Cliente público de la app en el realm | `embed-app` |

En producción, la versión web de las dos aplicaciones la compila el `Dockerfile` de aquí
(`APP=staff` o `APP=backoffice`, con estas direcciones como argumentos) y la sirve con
Caddy. Lo construye y lo despliega el repositorio `infra`.

### La app de la tablet

Una sola APK, con las direcciones de producción, vale para todas las tablets:

```bash
cd apps/staff
flutter build apk --release \
  --dart-define=EMBED_API_URL=https://api.nuxvai.com \
  --dart-define=EMBED_IDENTITY_ISSUER=https://auth.nuxvai.com/realms/embed
```

Queda en `build/app/outputs/flutter-apk/app-release.apk`.

**La firma.** La versión definitiva va firmada con una clave propia, que no está en git. Se
crea una sola vez (pide la contraseña dos veces):

```bash
keytool -genkeypair -keystore embed-app.jks -alias embed -keyalg RSA -keysize 4096 -validity 10000 -dname "CN=Embed"
```

Y se indica en `apps/staff/android/key.properties`, que git ignora:

```properties
storeFile=C:/ruta/a/embed-app.jks
storePassword=la contraseña
keyAlias=embed
```

Sin ese fichero, la versión definitiva no se compila; la de depuración, sí. **La clave y su
contraseña no pueden perderse**: con otra clave, Android no actualiza la app y hay que
desinstalarla y volver a vincular cada tablet.

**Una versión nueva.** Se sube `version` en `apps/staff/pubspec.yaml` (el número de detrás
del `+`, siempre mayor que el anterior), se compila y se instala encima de la que haya.

## Perfiles y permisos

Lo que alguien puede hacer en la app sale de su ficha del equipo (Ajustes › Equipo), que
son dos preguntas y, para quien solo atiende, dos permisos:

- **¿Atiende?** Sí o no.
- **¿Qué lleva del centro?** Una sola cosa: nada, recepción y caja, o lo administra
  (administrar ya incluye la recepción y la caja).
- **Permisos aparte, solo de quien únicamente atiende** (`TeamMemberData.onlyAttends`):
  «Puede reservar y mover citas» y «Puede cobrar sus citas». Quien lleva algo del centro ya
  hace las dos cosas, así que no se le ofrecen ni se le guardan: no vuelven solos el día
  que deje de llevarlo.
- **Ve la ficha clínica**, para cualquiera, si el centro tiene ese módulo.

Qué puede cada perfil:

| | Solo atiende | + puede reservar | + puede cobrar | Recepción y caja | Administra |
|---|---|---|---|---|---|
| Ver la agenda y las fichas | sí | sí | sí | sí | sí |
| Ver su propio horario | sí | sí | sí | sí | sí |
| Iniciar y finalizar un servicio | los suyos | los suyos | los suyos | cualquiera | cualquiera |
| Marcar la llegada y deshacerla | sus citas | sus citas | sus citas | cualquiera | cualquiera |
| Reservar, cambiar, atender sin cita | — | sí | — | sí | sí |
| Cobrar una cita (y su adelanto) | — | — | sus citas | cualquiera | cualquiera |
| Cancelar, confirmar, marcar una falta | — | — | — | sí | sí |
| Completar los datos de una ficha | de quien atiende ahora | igual | igual | cualquiera | cualquiera |
| Dar de alta fichas y crear etiquetas | — | — | — | sí | sí |
| La caja: abrir, cerrar, ventas rápidas, «Preparar» | — | — | — | sí | sí |
| Anular, devolver, aprobar descuentos | — | — | — | — | sí |
| Ajustes del centro | — | — | — | — | sí |

«Sus citas» son aquellas en las que hace algún servicio. Los dos permisos se pueden tener a
la vez. Quien atiende y además lleva recepción o administra suma las dos columnas.

Dónde está cada regla, para no repetirla por las pantallas:

- Las secciones y el inicio, en `AppSection` (`app/shell/app_section.dart`).
- Reservar y cobrar, en el armazón: `_canBook` y `_canCharge` deciden a qué pantallas se
  les pasa la acción.
- De quién es cada cita, en `AgendaViewer` (`mayAdvance`, `mayReceive`, `mayCharge`): lo
  usan el detalle de la cita y «Mi día».
- Lo que solo es de quien administra (`_admin`), en la caja y en Ajustes.

El servidor repite cada una: la app solo evita ofrecer lo que va a rechazar.

### Su horario

Cada persona ve **su horario** en Ajustes › «Tu cuenta» (`OwnSchedule`, que el marco pone en
`SessionHomeScreen`): su semana, día a día, con sus horas, sus descansos y sus ausencias
(vacaciones, permiso, día libre), hoy señalado, y con las flechas pasa a otras semanas.
Solo se lee: es su fila del cuadrante (`rosterProvider`), y lo cambia quien administra en
la ficha del equipo; quien no tiene horario puesto lo lee así. Quien atiende llega además
con un toque desde «Mi día» («Mi horario», arriba). El cuadrante de todo el equipo sigue
siendo de quien administra, en Ajustes › Equipo.

### Por dónde empieza cada persona

Quien administra un centro que aún no puede dar citas empieza por «Puesta en marcha», en
Ajustes: el armazón lo pregunta al entrar (`setupProgressProvider`, `readyToBook`) y, si
falta lo mínimo, la lleva ahí. Si no se puede saber, empieza por donde le toca.

Con el centro en marcha, el inicio sale de lo que cada persona hace en él
(`AppSection.startOf`, `app/shell/app_section.dart`):

| Perfil | Empieza por |
|---|---|
| Solo atiende (con o sin permiso de reservar) | Mi día |
| Solo recepción y caja, o solo administra | Agenda |
| Atiende y además lleva el mostrador, y es la única que atiende | Mi día |
| Atiende y además lleva el mostrador, con más profesionales | Agenda |

Quien atiende y lleva el mostrador empieza por su día solo si su día es el del centro. Con
más profesionales tiene que ver llegar a las clientas de todas, y eso es la agenda. Cuántas
atienden se pregunta una vez (`attendingCountProvider`, `AgendaGateway.attendingCount`) y
se recuerda; al cambiar el equipo en Ajustes se vuelve a preguntar. Mientras no se sabe,
empieza por la agenda y el armazón la lleva a su día al saberlo (`_settleStart`), salvo
que ya se haya movido ella.

## Tests

```bash
cd apps/staff
flutter analyze
flutter test               # unitarios, de pantalla y de arquitectura
flutter test integration --concurrency=1   # contra el back y el Keycloak locales
```

Las pruebas contra el back dejan en el centro local las citas que cobran, y pasada tras
pasada llenan los días siguientes: `bookService` busca hueco hasta dos meses vista y con
cualquiera de quienes hacen el servicio. Si aun así se queda sin huecos, toca volver a
cargar los datos de ejemplo.

Las de integración van de una en una (`--concurrency=1`): comparten cuenta, y dos entradas
con el mismo PIN a la vez se estorban.

Las pruebas de integración leen las cuentas del fichero que deja el cargador de datos de
ejemplo de `embed-back`. La del acceso vincula un dispositivo de prueba y lo desvincula al
terminar; la de la agenda entra como recepción y solo consulta; la de la reserva reserva
una cita de verdad a tres días vista o más, la confirma, la mueve y la cancela, todo con
las operaciones de la app. La de las clientas solo consulta: busca, abre fichas y lee
faltas, autorizaciones y alertas con y sin permiso clínico. La de los ajustes cambia los
datos del negocio, las reglas de caja y un método de pago como administradora y los deja
como estaban. La del modo clienta reserva un láser, marca la llegada, hace lo
que haría la clienta en la tablet y lo inicia su profesional con su PIN; al acabar da el
servicio por no realizado, así que cada ejecución deja en ese día una cita cerrada, sin
importe y sin ocupar agenda, y en la ficha de esa clienta sus respuestas y su firma.

## Nueva cita

`features/booking` lleva la reserva de una cita en dos pasos: para quién es (buscar a la
clienta o darla de alta con nombre y teléfono, con aviso si el teléfono ya existe) y qué
se va a hacer y cuándo (servicios, profesional, día y hora). La abre el botón «Nueva
cita» de la agenda, para administradoras, recepción y la profesional que tenga el permiso
expreso de agenda. Esta última solo da cita a quien ya tiene ficha: dar de alta clientas
sigue siendo cosa de recepción.

- **Las horas y el dinero los decide el back.** Cada vez que cambian los servicios o el
  día, la app pregunta a `POST /app/availability` a qué horas cabe la cita entera, cuánto
  cuesta y qué adelanto pide. La app no calcula ninguna de las tres cosas.
- **Hueco ocupado.** Si otra tablet se lleva la hora mientras se reserva, la cita no se
  guarda y se proponen las horas más cercanas de ese día, cada una reservable con un toque.
- **Sin rutas.** El flujo y su panel de servicios se pintan dentro del marco de la app, no
  como pantallas apiladas: así el bloqueo por inactividad los cubre y al volver están como
  se dejaron.
- **Desde un rato libre de la agenda.** Tocar un rato libre de la columna de alguien abre
  `FreeSlotPanel` («Libre a las 13:00»), con «Reservar una cita aquí» y «Bloquear este
  rato»; quien puede reservar pero no bloquear va derecho a la cita. «Nueva cita» se abre
  entonces con esa profesional y esa hora (`NewAppointmentFlow.preferredProfessionalId` y
  `preferredMinute`): al añadir un servicio que ella hace queda puesta sin preguntar
  (`ServicePicker.preferred`), y si
  no lo hace se dice y se elige con quién. La hora tocada llega elegida si la cita cabe
  justo ahí (`DraftState.wantedMinute`, `BookingOffer.slotAt`); si no, se dice y no se
  elige otra por ella. En otro día esa hora ya no se busca. Las etiquetas de la clienta
  salen al buscarla.

### El paso dos, cómo se ve

A la izquierda, lo que se hace y cuándo: cada servicio en su fila (`LineCard`), con las
iniciales de quien lo hace delante, lo que cuesta, y «Cambiar» y quitar discretos; debajo,
el día y sus horas libres en una sola pieza. Sin servicios todavía, en su sitio va qué toca
y el botón que lo hace. A la derecha, el resumen (`BookingSummary`): lo que la cita es —su
día, su hora en grande, sus servicios con quién y el total— va junto en una pieza oscura
que se lee como un resguardo, la única de la pantalla; lo que se le puede añadir (la nota,
repetirla) queda debajo, y abajo del todo el botón que la reserva. Es igual en «Nueva cita»
y en «Atender ahora».

### Con quién, también en el resumen

El resumen de la derecha dice con quién es cada servicio («con Marta Díaz»), también cuando
nadie lo ha elegido porque solo una persona hace ese servicio y la app la pone sin
preguntar: así se ve antes de reservar.

### En qué espacio será

Con la hora elegida, cada servicio dice también dónde se hará («Marta Díaz · 11:00 a
11:45 · Cabina 2»), y al cambiar una cita de hora se ve bajo la hora nueva. El nombre
viene con cada hueco (`SlotLine.roomName`); un servicio que no ocupa espacio no dice nada.

### Si la clienta ya tiene otra cita a esa hora

Al elegir una hora que se cruza con otra cita de la misma clienta ese día, se avisa con
quién y de qué hora a qué hora («Ya tiene cita de 11:15 a 12:00 con Lucía Fernández ese
día…»), al reservar, al atender sin cita y al cambiar una cita (la que se cambia no cuenta).
No se impide: manicura y pedicura a la vez, con dos personas, es algo que se hace; el aviso
es para la cita repetida sin querer. Las citas suyas las da el servidor con las horas
(`BookingOffer.clientBookings`), sin los servicios no realizados y con los terminados antes
hasta su fin real; con cuáles se cruza la elegida lo dice `clashesWith`, y el
aviso es `ClientClashNotice`. El nombre de quien atiende sale del catálogo de la reserva; si
ya no está en él, se dice solo la hora.

### El teléfono, sin prefijo

El teléfono de una clienta se escribe como se dice, sin prefijo: la app le pone el del país
del centro (`withCountryPrefix`, `core/phone`), que le da el servidor con el centro
(`OwnCenter.phonePrefix`). El que ya lo trae —con su `+`, con `00`, o con sus cifras
delante— se respeta, así que una clienta de otro país se apunta con el suyo. El servidor
los sigue guardando siempre con prefijo. Vale para el alta rápida de «Nueva cita» y para la
ficha; los teléfonos del propio centro, en Ajustes, se siguen escribiendo enteros.

### Avisar de una cita cambiada

Al guardar un cambio que mueve la cita de día o de hora, el aviso «Cita cambiada» trae
«Avisar por WhatsApp» si la clienta tiene ficha: abre WhatsApp con su número y el mensaje ya
escrito por el servidor con cómo ha quedado (`getRescheduleNotice`). No se impone: quien la
cambió hablando con ella no lo necesita, y el aviso se va solo a los diez segundos (un
`SnackBar` con acción no se quita solo si no se le dice `persist: false`: se quedaba tapando
el pie de la pantalla siguiente). El texto es el de Ajustes · Mensajes («Cambio de
cita · WhatsApp»), que el centro puede escribir a su manera. Por correo sigue saliendo solo
cuando cambia de día.

### Atender ahora, sin cita

«Atender ahora», junto a «Nueva cita», es para quien llega sin cita. Usa el mismo flujo
(`NewAppointmentFlow(walkIn: true)`), con tres diferencias:

- **A quién**: alguien con ficha, alguien a quien se da de alta, o **alguien de paso**
  («Seguir sin ficha»). De paso solo se pueden elegir los servicios que no piden ficha
  (`ServiceOption.walkInAllowed`, que da el listado de servicios del back); los demás se
  ven apagados con «Pide ficha».
- **Cuándo**: ahora. La app pide los huecos con `fromNow`, y el servidor prueba además
  este mismo minuto y dice en `startsNow` si la cita cabe ya: si cabe, queda elegido
  («Ahora · 10:07»); si no, se dice y se ofrece esperar a una de las horas que da, que
  nunca pasan de `walkInMaxWaitMinutes` (30 minutos, lo fija el servidor). El reloj que
  manda es el del servidor, no el de la tablet. Si la pantalla se queda abierta tanto rato
  que la hora elegida ya no es «ahora», el servidor la rechaza (`ERR-APT-4235`,
  `BookingFailureReason.walkInNoLongerNow`): se dice y se vuelven a pedir las horas.
- **Qué crea**: una cita ya llegada (`bookWalkIn`), que ocupa a la profesional y su espacio
  como cualquier otra. No pide adelanto ni se repite.

Si ahora no cabe y la clienta tiene ficha, **«Darle cita para más tarde»** pasa a «Nueva
cita» con la misma clienta, los mismos servicios y la nota (`ServicesStep.onBookLater`,
`DraftController.startWith`): allí están las horas de hoy y de otros días, y la lista de
espera. Lo reservado ya no es una atención sin cita, y el aviso lo dice («Cita reservada»).
Alguien de paso no puede, y se dice: una cita necesita ficha.

**Lo hecho por error se deshace** desde el panel de la cita, mientras no se haya empezado
ningún servicio ni se haya cobrado:

- una atención sin cita se **cancela** con el mismo «Cancelar» de cualquier cita,
  eligiendo «Se registró por error»: sale de la agenda, queda en su historial con el
  motivo y no cuenta como falta;
- una cita marcada «Llegó» por error **vuelve a como estaba** («Deshacer la llegada»,
  `canUndoArrival`), reservada o confirmada, y desde ahí se cancela o se marca la falta
  como siempre.

**«Cancelar» y «No se realiza».** Dos botones, cada uno con un solo sentido.

*«Cancelar»* es para la visita entera, sea cita o atención sin cita, antes y después de
que llegue la clienta, mientras no haya empezado ningún servicio. El panel pregunta qué ha
pasado, porque de ello depende lo que le queda a la clienta (`AgendaAppointment.cancelChoices`,
`ChoiceCard`):

| Momento | Respuestas | Qué queda |
|---|---|---|
| Aún no ha llegado | «La clienta ha cancelado» | Cancelada. Si avisa con menos antelación de la que pide el centro, cuenta como falta: el panel lo dice antes («Avisa con menos de 24 horas: cuenta como falta» o «Avisa a tiempo: no cuenta como falta», con `lateCancellationFrom` del servidor). Motivo opcional. |
| Aún no ha llegado | «Es cosa del centro o un error» | Cancelada por el centro: nunca es falta y su adelanto nunca se retiene. Motivo obligatorio. |
| Ya está en el centro | «Se va sin hacerse nada» | Visita «No realizada» de una vez, con un solo motivo para todos sus servicios (`markAppointmentNotPerformed`). No es falta. Si ya estaba cobrada, es la única respuesta, y el panel avisa de que hay que devolver el dinero en Caja. |
| Ya está en el centro, sin nada hecho ni cobrado | «Se registró por error» | Cancelada por el centro. Motivo obligatorio. |

*«No se realiza»* es para un servicio de una visita que sigue: sale del importe y deja
libre su hueco. Quien lleva la recepción no lo ve cuando ese servicio es lo único que
queda y no ha empezado (`AgendaAppointment.isWholeVisit`): para eso tiene «Cancelar».
Quien solo atiende no cancela, así que lo conserva siempre, y el panel le avisa si con él
la cita sale de la agenda. Si el servicio ya estaba cobrado, avisa de devolverlo en Caja.

Si a una clienta que vino no se le hizo ningún servicio, la visita queda **«No
realizada»** y sale de la agenda: no hay nada que cobrar, en la ficha sale como «No
realizada» (`VisitState.notPerformed`) y no cuenta como visita atendida ni como falta.

**Después de cualquiera de las dos**, la Agenda y «Mi día» hacen lo mismo (`afterVisit`):
dicen lo que ha pasado, porque la cita desaparece y su panel se cierra solo; si tenía el
adelanto pagado, abren qué se hace con él; y ofrecen el hueco que deja a quien está en la
lista de espera. Cómo ha quedado la cita lo dice el servidor (`VisitOutcome`).

### Un servicio terminado antes deja libre el resto

Al finalizar un servicio antes de su hora prevista, su bloque en la rejilla acaba en el
fin real (`AgendaDayAssembler._lineSpan`, con `actualEnd`) y el rato que queda se ve libre:
se puede tocar para dar una cita ahí, y «Atender ahora» ofrece a esa profesional desde ya.
Que falte cobrarlo no ocupa a nadie. Es el servidor quien libera ese rato; la app lo
pinta igual. Terminado tarde, el bloque sigue siendo el previsto. Lo que se apunta sin
conexión no lo acorta: se ve al volver a cargar.

### Una cita que se repite

En el resumen de «Nueva cita», «Repetir la cita» pide cada cuántas semanas y cuántas citas
en total (`Repeat`; de entrada, seis cada cuatro semanas), y dice hasta qué día llega la
serie. Se reserva con `bookRecurringAppointment`: cada cita se comprueba por separado, y
antes de cerrar se enseña cuáles se han reservado y cuáles no cabían (`SeriesResult`), para
reservar esas aparte.

### «Falta firma» en la rejilla

Un servicio de quien ya está en el centro, que pide consentimiento y no lo tiene firmado,
sale en la rejilla como «Falta firma» en vez de «Llegó» (`AgendaEntryState.toSign`), con
el color de lo que pide algo a recepción: sin esa firma no puede empezar. Lo dice el
servidor con la agenda del día (`listAwaitingConsent`), y se pone al día con ella. Antes de
la llegada ninguna cita lo lleva: qué documento se firma se decide entonces. Lo que se
apunta sin conexión no lo cambia: se sabe al volver a cargar.

### Lo que recepción tiene entre manos

Encima de la agenda de hoy, y solo para quien lleva la recepción, una franja (`NowStrip`)
con quién ha llegado y espera («Ana Torres · 10:00») y quién ha terminado y aún no ha pagado
(«Camila Paredes · S/ 120.00»). Cada nombre abre su cita, que es donde se la hace pasar o se
le cobra. Sale de la propia agenda del día (`AgendaDay.waiting`, `AgendaDay.toCharge`): no
pregunta nada más al servidor, y se pone al día con ella. Sin nadie esperando ni nada por
cobrar, no hay franja.

### Lo que el centro hace cada día

La agenda no calcula si el centro abre: se lo pregunta al servidor (`getBranchCalendar`),
que aplica al horario de la semana los cierres, los feriados y los días con horario propio.
`DayOpening` lo lleva en el día de la agenda (si abre, sus tramos, si es un horario propio y
cómo se llama lo que ese día tiene de particular) y `dayNotice` lo dice: «El centro cierra
este día: Inventario.», «Feriado: Navidad. El centro no abre.», «Horario especial, de 9:00 a
14:00: Nochebuena.». Si ese día hay citas o turnos, va en una franja encima de la rejilla
(`DayNoticeStrip`) y las citas siguen ahí; si no hay nada que pintar, ocupa el centro. Un
día corriente no lleva aviso.

Al reservar o cambiar una cita en un día en que el centro no abre se dice eso, con su
motivo (`BookingOffer.closed`, `noSlotsText`), en vez de «la cita no cabe a ninguna hora», y
no se ofrece la lista de espera para ese día.

### El día por espacio

Si el centro tiene espacios (cabinas, sillones, consultorios), en la barra aparece
**Espacios** entre «Día» y «Semana»: el mismo día, con una columna por espacio en el orden
que tienen en Ajustes y con su color. Cada servicio sale en el espacio que ocupa, con quién
lo hace detrás del nombre («Limpieza facial · Carla Rojas»), y los bloqueos del espacio (una
avería, una reforma) se ven en su columna con su motivo. Lo que no ocupa ningún espacio no
sale aquí. Es una vista para mirar: tocar un servicio abre su cita, como siempre, pero un
rato libre no reserva ni bloquea nada (se reserva con una profesional, y los bloqueos de
espacio se llevan en Ajustes). La ve todo el que ve la agenda. Un centro sin espacios no
ve la opción. Los espacios y sus bloqueos llegan con el día (`AgendaDay.rooms`,
`AgendaRoom`); la rejilla es la misma (`DayGrid`, con `byRoom`).

### La semana

En la barra de la agenda se elige **Día** o **Semana** (`Segments`, común con Informes).
La semana es la del día que se ve, de lunes a domingo, y es **de una profesional**: con
varias se elige cuál en una fila encima de la rejilla (de entrada, la de quien mira si
atiende; si no, la primera), y con una sola no hay nada que elegir. Es la misma rejilla del
día con una columna por día (`WeekGrid`): las dos comparten sus piezas
(`grid_parts.dart`: `ScheduleColumn`, `HourGutter`) y las mismas tarjetas de cita, que
deciden cuántas líneas enseñan por lo que miden y no por lo que duran (la rejilla de la
semana es más apretada). La cabecera de cada día dice cuántos servicios tiene, «Sin turno»
si esa profesional no trabaja o «Cerrado» si el centro no abre; hoy va señalado.

- Tocar una **cita** abre su detalle sobre la semana: su día pasa a ser el que se ve, y al
  cerrarlo se sigue en la semana.
- Tocar la **cabecera** de un día lleva a verlo entero.
- Tocar un **rato libre** hace lo mismo que en el día (reservar, o elegir entre reservar y
  bloquear), para ese día y esa hora. Donde no tiene turno no hay rato que dar.
- Las flechas van de semana en semana, y «Hoy» vuelve a la de hoy.

La semana se trae **de una vez** (`AgendaGateway.loadWeek`): las mismas consultas que un
día, pero de lunes a domingo, y `AgendaWeekAssembler` reparte cada cosa en su día (una
cita, en el que empieza según el reloj de la sede; un bloqueo, en cada día que toca).
Siete veces las de un día serían medio centenar de peticiones. Se guarda en
`agendaWeekProvider`, que el controlador da por caducado cada vez que una cita cambia, aquí
o en otra tablet. Modelo: `AgendaWeek`.

## Detalle de la cita

Lo que ofrece depende de quién lo abre (`AgendaViewer`): «Ha llegado» y «Deshacer la
llegada», a recepción y a quien atiende en esa cita; «Cobrar» y «Cobrar el adelanto», a
recepción y a quien atiende en ella con el permiso de cobrar; confirmar, cancelar y «No se
ha presentado», solo a recepción. Quien abre la cita de otra profesional sin llevar la
recepción solo la consulta.

Con la visita ya terminada, los pasos de antes de empezar se siguen viendo, pero como lo
que fueron: el bloque se titula «Lo de antes de empezar» y lo que quedó pendiente dice
«No se hizo», sin a quién le tocaba (`VisitStepsList.visitOver`).

**Qué impide iniciar un servicio.** Dos cosas, y las dos las decide el servidor: su
consentimiento sin firmar, que nadie puede omitir, y el cuestionario de salud sin responder
si ese servicio lo pide (`VisitFlow.questionnaireMissing`). El cuestionario sí se puede
omitir con su motivo, que queda apuntado: lo que no puede es quedarse sin mirar. Mientras
falta, el panel no ofrece «Iniciar» y dice por qué («… no se inicia hasta que responda el
cuestionario de salud. Si hoy no se le va a pedir, omítelo con su motivo.»), para que no
parezca que falta el botón. Los servicios de la cita que no lo piden no esperan por él. La
política de privacidad y la autorización de fotos no frenan el inicio.

Si a la clienta le faltan datos que su servicio exige, «Completar sus datos» se ofrece a
quien puede marcar su llegada: recepción, o quien la atiende. Así, sin nadie en recepción,
quien atiende no se queda parada. Completa los datos pero no crea etiquetas
(`ClientFormView.canCreateTags`); a otra profesional se le dice quién lo hace.

A una cita de un día que aún no ha llegado no se le ofrece «Ha llegado» ni «No se ha
presentado» (`AppointmentPanel.upcoming`): nadie llega ni falta antes de su día; si viene
antes, se le cambia la cita a hoy. El servidor todavía lo admitiría: la regla está en la app.

Cada servicio de la cita trae del servidor el nombre de su variante y el del espacio que
ocupa (`variantName`, `roomName`). La variante va detrás del nombre del servicio en todas
partes —rejilla, detalle, «Mi día», notas—, porque quien lo hace necesita saber cuál es
(«Depilación con cera · Piernas completas»); el espacio, en la línea del servicio en el
detalle («15:00 · Lucía Fernández · Cabina 1»).

Si la cita espera su adelanto, el detalle dice hasta cuándo se le guarda el hueco, o que el
plazo ya venció, y recepción puede «Dar un día más» (`extendDepositDeadline`): al vencer, la
cita no se cancela sola.

### Bloquear un rato a una profesional

Recepción y administración bloquean la agenda de una profesional **tocando un rato libre de
su columna** y eligiendo «Bloquear este rato» (el mismo toque ofrece reservar ahí): se abre
`BlockPanel` con la hora de donde se ha tocado, redondeada al cuarto, y una hora de
duración; el motivo es obligatorio. No mueve ni cancela las citas que ya tenga
en ese rato: lo dice. Un bloqueo se abre tocándolo, y desde ahí se quita.

Al tocar una cita en la agenda se abre su detalle en un panel sobre ella: clienta, con sus
etiquetas («VIP», «Piel sensible») bajo el nombre, que es lo que quien la atiende lee antes
de empezar; servicios con su profesional y su hora, importe, estado de la visita y de pago.
Las etiquetas vienen con la cita (`AppointmentClient.tags`); en la rejilla no se pintan,
que una cita de media hora es una línea. Sale de lo
que la agenda ya tiene cargado, sin otra consulta, y se pone al día con ella.

Administradoras y recepción llevan desde ahí la visita: **confirmar**, **ha llegado**,
**cancelar** y **no se ha presentado**. Las dos últimas no tienen vuelta atrás y piden
confirmación en el mismo panel. Qué se ofrece en cada estado repite las reglas del back
(una cita que espera su adelanto no puede llegar; con un servicio empezado la visita ya no
se cancela), y
si otra tablet cambió la cita mientras tanto, el panel lo dice y enseña cómo está. Si la
cancelación cuenta como falta lo decide el servidor, y la app lo avisa. Para las demás
profesionales el panel es solo de consulta.

Con la clienta en el centro, cada profesional lleva **sus servicios** desde el mismo
panel —iniciar, finalizar, no se realiza (con motivo)— y recepción puede hacerlo en su
nombre. El botón grande es siempre lo siguiente que toca. Al iniciar, si la ficha tiene
**alertas**, el panel las enseña antes: quien tiene permiso clínico las lee y confirma que
las ha revisado (leerlas queda como acceso a la ficha); quien no, solo sabe que existen y
confirma que ha avisado a la profesional. Sin esa confirmación el back no deja empezar, y
la guarda en el historial de la cita.

**Cambiar** («Cambiar la cita», `MoveAppointmentFlow`) lleva la cita a otra hora u otro
día, y deja cambiar sus servicios: cada uno se cambia (servicio, variante o quién lo hace)
o se quita, y se añaden otros, con el mismo panel que al reservar (`ServicePicker`,
`LineCard`). «Cambiar» en un servicio abre el panel ya en él y pregunta siempre, aunque no
haya variantes y solo lo haga una persona: desde ahí se vuelve a la lista para elegir otro.
Al tocar un servicio de la lista, en cambio, si no hay nada que preguntar queda elegido sin
más. Al menos uno se queda. Lo pueden hacer quienes pueden reservar, mientras no
haya empezado ninguno de sus servicios. El hueco que la cita ocupa hoy sale como libre (el
back no lo cuenta); elegirlo sin haber cambiado nada no es cambiarla, y llevarla a otro
día avisa de que puede contar como falta. Si lo que cambia son los servicios y la cita
sigue cabiendo donde estaba, su hora llega elegida. Un servicio que sigue igual, con la
misma profesional, conserva el precio con el que se reservó; el que cambia o se añade
toma el de hoy: los precios y el total que se enseñan los da el servidor con las horas
(`findAppointmentSlots` con `appointmentId`), y son los que quedan al guardar. La nota no
cambia. Un servicio de la cita se reconoce por su `lineId` (`MoveLine`, `inPlaceOf`): al
cambiarlo sigue siendo el mismo de la cita; uno añadido no lo lleva. Vive en
`features/booking`, que es quien sabe elegir servicio y hora; el marco de la app le pasa
la cita que la agenda tiene abierta. Los nombres del código (`Move…`) son de cuando solo
movía.

### Antes de empezar

Cuando la clienta llega, el back genera los **pasos** de su cita según lo que piden ese día
sus servicios —también el consentimiento, se reservara como se reservara— y lo que a ella
le falta: política de privacidad, autorización de fotos,
cuestionario de salud y el consentimiento de cada servicio que lo lleva. El panel los
enseña con su estado y con a quién le tocan, y mientras quede alguno de la clienta lo
siguiente es **entregarle la tablet**.

- **Omitir un paso** pide el motivo, de la lista del centro o escrito, y queda apuntado
  quién lo omitió. El consentimiento no se puede omitir: ni se ofrece.
- **Un servicio con consentimiento** no se inicia hasta que está firmado en esa cita, y solo
  lo inicia la profesional que lo realiza, con su **PIN**, que equivale a su firma en el
  documento. A los demás el panel les dice de quién es. El PIN se pide en el centro de la
  pantalla, junto a las alertas de la clienta si las tiene.
- **Un consentimiento que sigue vigente no se vuelve a pedir.** Cada documento de
  consentimiento dice, en Ajustes › Documentos, si se firma «En cada cita» (como nace) o
  «Una vez, y vale un tiempo», con sus meses (`ConsentValidityCard`,
  `CenterTemplate.consentValidityMonths`). Con plazo, a quien ya lo firmó para ese mismo
  servicio no se le pide mientras valga: al llegar, el servidor lo decide y la cita lo
  trae (`AppointmentService.consentCover`). El panel lo dice entre los pasos —«Vigente»,
  «Firmado el 3 nov 2026 · vale hasta el 3 nov 2027» (`VisitStepsList.covered`)—, para
  que nadie se pregunte por qué la tablet no lo ha pedido; si era lo único por firmar, la
  tablet ni se entrega, y el servicio se inicia como uno sin consentimiento: sin PIN, y
  recepción en nombre de la profesional. Si algo ha cambiado, «Pedir que firme de nuevo»
  (recepción o quien hace ese servicio), confirmándolo porque no tiene vuelta atrás:
  vuelve a ser lo primero. En la ficha, cada consentimiento con plazo dice «Vale hasta
  el…» o «Caducó el…», y la cita en la que no firmó, «No firmó en esta cita: seguía
  vigente el del…», con «Ver» para abrir aquel documento. Al elegir el consentimiento de
  un servicio, en el catálogo, se recuerda la regla de su documento.

### Finalizar con las notas de la sesión

Si a un servicio le faltan sus notas y quien lo finaliza tiene permiso clínico, «Finalizar»
abre una pantalla con los campos que el centro ha definido para ese servicio (listas,
texto, números, producto y lote) y unas observaciones. **Finalizar servicio** guarda la
nota terminada y después finaliza: si la nota no se guarda, el servicio sigue en curso y lo
escrito no se pierde. **Finalizar y dejar las notas para después** guarda lo que haya y
finaliza igual; las notas quedan pendientes y su profesional las completa más tarde desde
el mismo detalle («Escribir las notas»), también con la visita ya cerrada. Quien no tiene
permiso clínico finaliza sin notas, como recepción en nombre de una profesional.

### Fotos de la sesión

Las hace quien realiza el servicio, con permiso clínico. Las **de antes**, desde la fila del
servicio en el detalle («Fotos de antes»), con la clienta ya en cabina; las **de después**,
al lado de las notas en «Finalizar», o más tarde desde el mismo detalle si quedaron
pendientes. Cada foto se envía a la ficha en cuanto se acepta y con la primera su paso
queda hecho; en pantalla se ven solo las de esa vez. Si no se hacen, se omiten con su
motivo.

**Sin la respuesta de la clienta no hay fotos.** Mientras su autorización siga pendiente en
la cita, la app no ofrece hacerlas y el back las rechaza: que no haya dicho que no, no es
un sí. Si dice que no, sus pasos de fotos se omiten solos. Si el centro omite la pregunta,
queda su motivo y quién lo hizo, y las fotos se pueden hacer.

### El visor de PDF

Los PDF se pintan con el paquete `pdfx`, que usa el motor del propio dispositivo
(`core/ui/pdf`). Como la cámara, las pantallas lo piden por un proveedor
(`pdfViewProvider`) que las pruebas sustituyen. Se descartó `pdfrx` porque compila
código nativo también al lanzar `flutter test`, y eso exige tener instalado el
compilador de C++ de Visual Studio.

### La cámara

La captura va dentro de la app (`core/ui/camera`, con el plugin `camera`): cámara
trasera, disparador a la derecha, y la foto se revisa antes de usarla («Usar esta foto» o
«Repetir»). **Nada se queda en la tablet:** el archivo temporal que deja la cámara se borra
al leerlo, y la foto no pasa por la galería. La app solo pide el permiso de cámara; del
manifiesto se quitan el micrófono y el almacenamiento que el plugin trae por defecto. Las
pantallas piden la cámara por un proveedor (`photoCaptureProvider`), que en las pruebas
se sustituye por una de mentira.

## Sin conexión

Si el servidor deja de responder, la agenda lo dice bajo su barra (`OfflineBanner`) y sigue
enseñando el día como estaba. Lo que la especificación deja hacer sin conexión y el contrato
admite —**la llegada, y el inicio y el fin de un servicio**— no se pierde:

- `AgendaController` lo intenta con conexión; si no la hay, lo apunta (`OfflineDesk`,
  `OfflineAction`) con la hora a la que ocurrió y lo deja ya hecho en el día que se ve
  (`AgendaDay.applying`).
- Lo apuntado se guarda en el almacén cifrado de la tablet (`SecureOfflineOutbox`): sobrevive
  a que la app se cierre, y puede llevar el PIN con el que se inició un servicio con
  consentimiento, que se comprueba al enviar.
- Sin conexión no se puede saber si la ficha tiene alertas: antes de iniciar se pregunta
  igual, y queda dicho que se han tenido en cuenta. Finalizar no pasa por las notas ni las
  fotos de la sesión, que quedan pendientes.
- En cuanto el servidor vuelve a responder se envía todo de una vez (`syncOfflineActions`),
  el día se vuelve a leer, y el aviso cuenta qué se ha enviado y qué no se ha podido aplicar,
  con el motivo que da el servidor.

Lo demás (reservar, mover, cancelar, cobrar, firmar, abrir fichas) dice que no hay conexión.
Quedan fuera, y están en «Pendiente»: guardar la agenda del día para abrir la app sin red, y
entrar con el PIN sin red.

## Mi día

Es el día de quien atiende (`MyDayScreen`, en `features/agenda`): sus servicios de hoy
por hora, cada uno con cómo va —aún no ha llegado, en recepción porque le falta algo, lista
para pasar, en curso, finalizada—, arriba el que le toca ahora y, a un lado, lo que tiene
pendiente, a un toque.

Es una sola pantalla que crece con lo que hace cada persona; no hay una pantalla «Hoy»
aparte para la dueña:

| En «Mi día» | Solo atiende | + puede reservar | + puede cobrar | Recepción y caja, o administra |
|---|---|---|---|---|
| Sus servicios y el detalle de cada cita | sí | sí | sí | sí |
| «Por escribir» (si el centro tiene ficha clínica y ella permiso) | sí | sí | sí | sí |
| «Ha llegado» en la tarjeta de «a continuación» | discreto | discreto | discreto | destacado |
| «Atender ahora» y «Nueva cita» | — | sí | — | sí |
| «Por cobrar», con su botón «Cobrar» | — | — | sus citas | todo el centro |
| La caja de un vistazo | — | — | — | sí |

Quien no atiende no tiene «Mi día». Lo que solo puede quien administra (anular, devolver)
está en la caja, no aquí. El cuadro completo, en [Perfiles y permisos](#perfiles-y-permisos).

- **Reservar** (`onNewAppointment`, `onAttendNow`): los mismos «Nueva cita» y «Atender
  ahora» de la agenda. «Nueva cita» se abre para hoy, se esté viendo el día que se esté
  viendo en la agenda. Con el día sin citas no van arriba sino en la tarjeta del día vacío,
  con «Atender ahora» como acción principal: es el día corriente de una barbería.
- **La llegada** se marca sin abrir la cita, solo en la siguiente por llegar. Para quien
  recibe es su tarea y el botón va relleno; quien solo atiende también puede (sin nadie en
  recepción no podría empezar su servicio) y lo tiene como un botón más. Si fue un error,
  «Deshacer la llegada» está en la cita. No se ofrece a quien le falta el adelanto.
- **Por cobrar** (`AgendaAppointment.toCharge`, `due`): quien ha terminado y no ha pagado,
  de las que quien mira puede cobrar (`AgendaViewer.mayCharge`): todas si lleva la caja,
  las suyas si tiene el permiso de cobrar.
  En la línea del día su servicio dice «Por cobrar» en vez de «Finalizada»
  (`MyServiceMoment.toCharge`), y si además le faltan las notas siguen en «Por escribir».
  El importe descuenta el adelanto ya pagado; la franja de la agenda usa el mismo.
- **La caja** (`CashGlance`, de `features/cash`; la pone el armazón, porque una
  funcionalidad no conoce a otra): cerrada, pide abrirla; abierta, el efectivo que hay;
  abierta desde otro día, lo avisa; y con el día hecho (`AgendaDay.over`: todo atendido y
  cobrado) ofrece cerrarla. Tocarla lleva a la caja, que es donde se hace.
- **Por escribir** no se enseña a quien no escribe en la ficha (centro sin módulo clínico
  o profesional sin permiso), salvo que tenga algo pendiente de antes.

Lo que le toca **ahora** (en curso o lista para pasar) va en una tarjeta oscura, la única
de la pantalla: se ve antes que nada. Si ahora no le toca nada, en su sitio va lo que viene
**a continuación** (`MyDay.next`: quien ya espera en recepción o, si no, la primera que
falta por llegar), más ligera porque todavía no pide nada. El día entero es una sola pieza
con su línea: el punto de cada servicio dice lo mismo que su etiqueta (lleno si se hizo o
está en marcha, hueco si aún no ha empezado). Arriba a la derecha, cuántos lleva hechos
(`MyDay.performed`). Un día sin citas lo dice con calma, no con una pantalla en blanco.

No hace nada por su cuenta: cada servicio abre el mismo detalle de la cita que la agenda, y
lo pendiente abre el cierre de su sesión. Se compone de la agenda de hoy y de los pasos de
sus citas (`getMyDay`), y se pone al día con la misma consulta de cambios que la agenda.

«Por escribir» es solo lo de hoy. Una nota que no se escribió en su día no se recuerda
aquí ni en ningún otro sitio: quien quiera ponerla va en la Agenda al día de la cita, la
abre y toca «Escribir las notas» en su servicio. Las fotos de después, pasado el día, ya no
se pueden hacer.

Qué secciones tiene cada persona sale de sus roles (`app/shell/app_section.dart`): quien
realiza servicios tiene «Mi día». Por cuál empieza, en
[Por dónde empieza cada persona](#por-dónde-empieza-cada-persona).

## Clientas

`features/clients` es la sección de las clientas, que tiene todo el personal.

- **Buscar:** por un trozo del nombre, del teléfono o del documento; se pregunta al servidor
  cuando se deja de escribir, no por cada letra. Sin texto salen todas, por nombre, en
  tramos («Ver más»). «Faltan datos» marca las fichas sin documento o fecha de nacimiento.
  Cada fila dice su próxima cita o, si no tiene, su última visita (o que aún no ha
  venido), que la búsqueda trae del servidor: así se distingue a dos que se llaman igual.
  Los teléfonos de Perú se leen en grupos de tres (`phoneText`: «+51 987 654 321»).
- **Sus citas** (`ClientVisitsBlock`, `listClientVisits`): en el resumen de la ficha, lo
  que tiene por delante —lo más cercano primero— y sus
  citas anteriores, con las canceladas y las faltas dichas y apagadas. Cada cita trae del
  servidor el nombre de sus servicios y de quien los hace. De entrada tres anteriores;
  «Ver más» trae más. Lo ve todo el personal y solo se lee: una cita se cambia en la agenda.
- **El detalle de una cita** (`ClientVisitView`): tocar una cita de la ficha la abre con
  todo lo de ese día junto, que es como se piensa una visita. De cada servicio, quién lo
  hizo y si se realizó —y si no, por qué—, el consentimiento que firmó (con «Ver»), lo que respondió a las
  preguntas del tratamiento, la nota de la sesión y sus fotos de antes y de después; de la
  cita, qué pasó con su cuestionario de salud (lo rellenó entero, confirmó que nada había
  cambiado, o no se le pidió) y su cobro: cada venta y su adelanto, con su ticket, cómo
  se pagó, quién cobró y su comprobante. Se llega desde el historial y desde lo que está
  por delante, desde cada grupo de «Fotos» y desde cada documento firmado («Ir a la
  cita»). Cada cual ve lo suyo: lo clínico, quien puede leer la ficha clínica; lo firmado,
  quien tiene permiso clínico; el cobro, quien lleva la caja. La cita se pide sola
  (`getClientVisit`) y su cobro también (`listAppointmentSales`); lo clínico sale de la
  ficha clínica ya pedida, que trae lo respondido en cada cita (`visitAnswers`), para no
  dejar un acceso más en el registro por cada cita que se abre. Las pestañas quedan como
  vistas de conjunto: «Ficha clínica», el estado de hoy; «Fotos», la evolución entre
  sesiones; «Documentos», todo lo firmado.
- **Dar de alta y rectificar sus datos** (recepción y administradoras, que es a quien el
  back se lo permite): con el nombre y el teléfono basta; el documento, cuyo tipo se elige
  entre los del país del centro, y la fecha de nacimiento se piden cuando un servicio los
  necesita. Al dar de alta, si ya hay alguien con ese teléfono se avisa al lado y se puede
  abrir su ficha; no impide guardar. Sus etiquetas se ponen y se quitan ahí mismo, entre
  las que el centro tiene en uso (y las que ya tuviera, aunque se hayan retirado).
  Rectificar no toca sus datos fiscales. Si el número no vale para su tipo de documento, lo dice el servidor y se
  enseña en su campo. La fecha se teclea de corrido y las barras se ponen solas
  (`DayInputFormatter`: `14051994` queda `14/05/1994`; quien separe a mano, con barra,
  guion, punto o espacio, también puede). Si al guardar hay un dato mal, el formulario
  se desliza hasta el primero y deja el cursor en él: con el teclado en pantalla su aviso
  puede haber quedado fuera de la vista. Por eso el formulario se monta entero
  (`SingleChildScrollView`) y no como una lista que solo monta lo visible.
- **La ficha:** a la izquierda quién es (sus iniciales, su nombre, desde cuándo y sus
  etiquetas), **«Nueva cita»**, que abre la reserva ya con ella (quien puede reservar), y
  «Editar»; sus **alertas, a la vista en todas las pestañas**, porque es lo que hay que
  saber antes de atenderla; cómo contactarla, con su edad junto a su nacimiento, y la nota
  interna. A la derecha, el resumen empieza con unas cifras de un vistazo (visitas, última
  visita, próxima cita, saldo a favor para quien lleva la caja, y faltas, en rojo si las
  hay) y sigue con sus citas, sus faltas —y si por ellas su próxima cita pide adelanto—, su
  saldo y lo que ha respondido a cada autorización. Las fechas se escriben igual en toda la
  ficha («3 nov 2025»). Cada bloque se pide por separado: si uno falla, los demás se
  siguen viendo.
- **Las alertas** las lee quien tiene permiso clínico, y leerlas queda registrado como
  acceso a su ficha. Los demás solo saben que las hay.
- **El saldo a favor** lo ve quien lleva la caja (recepción y administradoras), en la
  moneda del centro, con sus movimientos del más reciente al más antiguo: de dónde vino
  cada parte (un adelanto, una venta anulada o devuelta, un servicio que no se hizo) y en
  qué se gastó. Una administradora puede devolverlo en dinero, entero o en parte, con el
  método que elija; en efectivo sale del cajón, así que pide la caja abierta.
- **Etiquetas** (recepción y administradoras). Se **crean donde hacen falta**: en los
  datos de una clienta, «Nueva etiqueta» despliega el campo y «Crear y poner» la crea y
  se la pone, sin salir del formulario; hasta entonces el campo no ocupa sitio, que el
  botón de guardar tiene que seguir a la vista. Se **ordenan en «Etiquetas»**, junto a
  «Nueva clienta» (`ClientTagsView`): nombre, color y «Dejar de ofrecer» / «Volver a
  ofrecer». Una etiqueta no se borra: la que deja de ofrecerse no se pone a nadie más y
  quien la tiene la conserva. El color es un punto (`TagDot`) de una paleta corta
  (`tagPalette`), que se ve en la ficha y en «Etiquetas». Fuera de la ficha, las etiquetas
  de una clienta se pintan igual (`TagChips`, en `core/ui/widgets`) en la lista de
  clientas, al buscarla para darle cita y en el detalle de su cita. `ClientTag` lleva `color` y
  `active`; `tags()` trae todas y el formulario se queda con las que se ofrecen. Un
  nombre repetido (`ERR-CLI-409`), se ofrezca o no la otra, se dice.
- **Mantenimiento y derechos** (solo administradoras), aparte: se abre con su botón al
  pie de la columna de sus datos, porque se usa poco y no debe estorbar el día a día
  (`ClientMaintenanceBlock`). **Exportar sus datos** pide el archivo
  (`requestClientExport`) y lleva a Ajustes › Copia de los datos, donde se guarda como
  cualquier copia: no hay una segunda pantalla de descargas. **Fusionar con una ficha
  duplicada** (`ClientMergeView`) propone las que comparten su teléfono o deja buscar,
  enseña las dos lado a lado y deja elegir cuál se conserva; avisa del teléfono que se
  pierde si son distintos. **Suprimir sus datos personales** se confirma en el sitio y
  cierra la ficha. El servidor no la suprime mientras tenga citas sin terminar
  (`ERR-CLI-4229`), siga en la lista de espera (`ERR-CLI-42210`) o tenga saldo a favor
  (`ERR-CLI-42211`), y cada caso dice qué hay que hacer antes.
- **Ficha clínica y fotos**, en dos pestañas que solo tiene quien cuenta con permiso
  clínico. La ficha clínica se pide una sola vez para todas las pestañas, porque cada
  consulta queda en el registro de accesos. Enseña su cuestionario de salud (si está
  vigente y hasta cuándo, y lo que respondió, con lo que avisa destacado), las notas de sus
  sesiones, lo que ha firmado (qué, cuándo y con quién si era menor) y sus pruebas de
  alergia. Ahí mismo se anotan alertas (una alergia o una contraindicación) y pruebas de
  alergia; una alerta anotada a mano se puede retirar, con confirmación: deja de avisar
  pero no se borra. Las que salen de su cuestionario no se retiran, porque son sus
  respuestas. Cada documento firmado se abre con «Ver», a pantalla completa: su PDF. Se
  descarga al abrirlo (cada descarga queda registrada) y no se queda en la tablet: el
  visor (`pdfx`) lo guarda en la carpeta temporal mientras lo pinta, y la app lo borra al
  cerrarlo y al arrancar (`core/files/viewed_pdfs.dart`). Un
  consentimiento cuyo servicio aún no ha empezado, o no llegó a hacerse, lleva «Sin
  cerrar» y se lee igual: el PDF lo dice y no lleva la confirmación de la profesional (y
  por eso no vale para otra cita, aunque su documento tenga plazo). Las
  fotos salen por visita, con las de antes y las de después una al lado de la otra; tocar
  una la abre a pantalla completa. Se piden al verlas y no se guardan en la tablet.

Todos los momentos de la ficha (un alta, una firma, una foto) se leen en la hora de la
sede, no en la de la tablet.

Una ficha fusionada o suprimida ya no se abre: lo dice, sin ofrecer reintentar.

**Desde una cita.** Si a la clienta le faltan datos que sus servicios exigen, el detalle de
la cita ofrece a recepción «Completar sus datos»: abre este mismo formulario y, al guardar
con la ficha ya completa, el paso de la cita queda hecho. Si se guarda sin completarla, se
dice lo que sigue faltando y el paso sigue pendiente.

### El número de un documento

Un documento que son solo cifras (el DNI, el RUC) se escribe con el teclado numérico; el
que admite letras, con el de siempre. Lo dice el servidor con cada tipo de documento
(`digitsOnly`), y vale igual en la ficha de la clienta, en la del equipo, en los datos de
quien compra de un comprobante y en el RUC del negocio (`taxIdDigitsOnly`).

### Faltas y autorizaciones

- **Faltas** (`ClientAttendanceBlock`): además del total, cada falta con su día. Una
  administradora la justifica con su motivo (`justifyAttendanceIncident`): sigue en el
  historial, pero deja de contar para pedirle adelanto.
- **Autorizaciones** (`ClientAuthorizationsBlock`): todo se le pregunta en la tablet la
  primera vez. Lo que después puede cambiar de palabra, fuera de una cita —las fotos de
  sus sesiones, recibir novedades y que se publique su imagen—, lo apunta recepción con
  «Cambiar» (`recordClientAuthorization`), en los dos sentidos: la tablet no vuelve a
  preguntar lo ya respondido, y le dice que lo puede cambiar en recepción. Si retira las
  fotos estando en el centro, las que le quedaban en esa visita se omiten (lo hace el
  servidor). Si es menor de edad (`guardianRequired`, lo dice el servidor), «Cambiar» pide
  antes el nombre y el documento de quien responde con ella. La privacidad no se apunta de
  palabra: mientras no la haya aceptado, se dice que se le pide en la tablet cuando llega a
  una cita. Lo de las fotos no sale en un centro sin fotos clínicas. Si el centro no tiene
  publicado el texto de una autorización no hay nada que apuntar, y se dice «El centro no
  lo pide».

## El botón «atrás» de Android

La app no tiene rutas: las pantallas se pintan unas sobre otras y de cada una se sale con
su flecha. Sin más, el «atrás» del sistema cerraría la app desde cualquier sitio.
`StayOnBack` (`lib/app`) lo impide; el teclado en pantalla lo sigue cerrando el sistema.
Que «atrás» cierre la pantalla que esté encima, en vez de no hacer nada, queda pendiente.

## Caja

`features/cash` es la sección de la caja, que llevan recepción y las administradoras. Los
importes los calcula siempre el servidor (base, impuesto, lo ya pagado, el vuelto). La app
solo hace tres cuentas, y en céntimos enteros: el resto que se lleva el último método cuando
se paga con varios, cuánto saldo a favor cabe en una venta, y lo que valía una línea antes
de su descuento.

- **Cerrada**, solo ofrece abrirla, con el efectivo que hay de fondo. Si otra tablet la
  abrió antes, lo dice y se pone al día.
- **Abierta**, enseña a la izquierda lo que hay **por cobrar** —las citas cuya clienta ya
  llegó y aún no ha pagado, también las que quedaron de otro día, que dicen de cuál— y a la
  derecha lo que debería haber en el cajón y lo cobrado con cada método.
- **Cobrar una cita:** la venta llega preparada por el servidor, con sus servicios y el
  adelanto ya descontado. Se elige el método; en efectivo se puede apuntar lo que entrega
  para ver el vuelto (vacío es que entrega justo), y con los demás, el número de
  operación. Al cobrar, la agenda enseña la cita como pagada.
- **Con varios métodos:** «Pagar con varios métodos» deja marcar más de uno. Se escribe lo
  de cada uno y el último marcado se lleva el resto, así que con dos solo se escribe un
  importe. Aquí lo de efectivo es justo lo que entrega: no hay vuelto.
- **Lo que se le añade, junto:** bajo las líneas de la venta, en una fila, van las
  opciones de añadirle algo —«Añadir producto», «Añadir un servicio que se le hizo» y
  «Añadir descuento»—, cada una con su «+» y forma de botón; la que se toca se abre ahí
  mismo (`SaleDetail.more`). Después vienen los importes, que así se leen de corrido.
- **Productos:** «Añadir producto» despliega los que el centro vende, con su precio.
  Tocar uno lo añade o suma uno más; en su línea, − y + cambian la cantidad, y a cero se
  quita. Sirve en el cobro de una cita, para lo que la clienta se lleve además, y en la
  venta rápida. Cambiar los productos suelta el saldo a favor, igual que el descuento.
- **Saldo a favor** (`SaleCreditCard`): «Usarlo todo» aplica de un toque lo que cabe en la
  venta; «Usar una parte» abre el importe, que no pasa del saldo ni de lo que falta por
  pagar (`Sale.creditFits`); usándolo, «Cambiar» parte de lo ya puesto y «No usarlo» lo
  suelta.
- **Venta rápida:** en la Caja, abre una venta sin cita ni ficha, que nace vacía. Con ella
  vacía no se puede cobrar, así que abre ya con la lista de productos. Si el centro no
  tiene ninguno dado de alta, el botón no se puede pulsar y dice dónde darlos de alta. El
  cobro es el mismo que el de una cita; salir sin cobrar la descarta. Arriba dice de
  quién es: «De paso» o una clienta, que se elige, se cambia o se quita mientras se
  prepara; cobrada, solo se le pone a alguien si era de paso. `SaleOrigin` dice de dónde
  sale la venta que se cobra (de una cita o una venta rápida) y es la clave de
  `saleProvider`.
- **Cobrado:** dice el vuelto, el comprobante que se pidió (cuál y a nombre de quién) y
  deja ver, imprimir o enviar el ticket. Los comprobantes se emiten fuera de la app, con
  el sistema de la SUNAT o de Hacienda: la app no guarda su serie ni su número, y el
  ticket dice que el comprobante se entrega aparte.
- **Adelanto:** una cita que espera su adelanto tiene «Cobrar el adelanto» en su detalle.
  Es el mismo cobro, sin productos, descuento ni saldo a favor (`SaleOrigin.deposit`).
- **El adelanto de una cita que no se hace:** al cancelar una cita que lo tenía pagado,
  si la clienta no se presenta o si viene y no se le hace nada, sale sola la pantalla de su
  adelanto (`DepositOutcomeFlow`). Lo primero que dice es por qué no se hizo la cita
  (`AppointmentEnding`: «Canceló la cita», «La cita la canceló el centro», «Vino, pero no
  se le hizo nada»). Si la clienta no ha faltado a su palabra se decide ahí: saldo a favor,
  que puede recepción, o devolverlo con un método de pago, que solo se ofrece a una
  administradora. Si canceló tarde o no se presentó, dice lo que ya ha pasado con él según
  las reglas del centro: retenido o pasado a saldo. Si esa pantalla se
  cierra sin elegir, el adelanto no se pierde de vista: la Caja lo lista debajo de lo que
  hay por cobrar, en «Adelantos por decidir» (`listUndecidedDeposits`,
  `UndecidedDeposit`), y «Decidir» abre la misma pantalla. Ahí sale también el de una
  visita en la que no se le hizo nada.
- **Cobrado y ticket:** al cobrar no se vuelve sola a la caja: queda «Cobrado», con el
  vuelto a la vista, «Ver el ticket» (el PDF del servidor) y enviarlo por email, con el de
  la ficha ya escrito. Se sale con «Listo».
- **Imprimir el ticket:** si el centro tiene impresora de tickets y desde ese dispositivo
  se llega a ella, la venta cobrada lleva además «Imprimir el ticket», también al volver a
  ella desde «Ventas de la caja»; si el centro lo ha puesto así, sale solo al cobrar. Que
  no salga no deshace el cobro: se dice ahí mismo y se reintenta. Ver «La impresora de
  tickets».
- **Descuento:** «Añadir descuento», con lo demás que se añade, pone uno sobre el total, en
  porcentaje o en importe; lo que descuenta y cómo quedan la base y el impuesto lo calcula
  el servidor. Hasta el límite del centro recepción lo aplica sola. Por encima, la venta
  queda con él pero no se puede cobrar: en lugar de cómo paga se pide el PIN de una
  administradora, que lo aprueba en la misma pantalla. Al cambiar el descuento se suelta
  el saldo a favor que se estuviera usando, porque cuánto cabe depende del nuevo total.
  Cada **servicio** de la cita puede llevar además el suyo: «Descuento», en su línea, abre
  el mismo formulario (`DiscountForm`), sin dejar pasar en importe de lo que vale el
  servicio; puesto, se dice bajo el servicio y se quita con «Quitar»
  (`SaleContent.withServiceDiscount`, `CashDesk.setServiceDiscount`). Sale sumado en la
  fila «Descuento» de los totales y pide aprobación igual que el del total. Los productos
  no tienen descuento propio en pantalla, y el cobro de un adelanto no lleva descuentos.
- **El contenido viaja entero:** el servidor sustituye el contenido de la venta con cada
  cambio, así que la app nunca envía un cambio suelto. `Sale.content` saca lo que la
  venta lleva (productos, descuento de cada servicio, descuento sobre el total, saldo y
  notas) y cada cambio parte de ahí (`withCredit`, `withDiscount`, `withServiceDiscount`).
- **Saldo a favor:** si la clienta lo tiene, se ofrece usarlo. Se usa todo el que cabe en
  la venta, y se puede dejar de usar. Si lo ya pagado y el saldo lo cubren todo, se da por
  cobrada sin pago.
- **Comprobante:** los que el centro puede dar los dice el servidor
  (`getSaleDocumentOptions`), con lo que cada uno pide de quien compra; en la app no hay
  nada fijado de ningún país. Sale elegido el que el país propone. Si no pide nada de quien
  compra (la boleta normal), va a nombre de la clienta si tiene ficha, con su documento si
  lo tiene, en una sola línea y sin campos; «Quitar sus datos» la deja sin datos, y una
  venta de paso sale sin datos de nadie, con «Poner sus datos». Al escribirlos, el
  documento es opcional y es el primero que ofrece el país (DNI): los demás (CE,
  pasaporte) solo salen con «Otro documento». Si el elegido pide el documento de
  contribuyente y la razón social (en Perú, la factura), o el documento de quien compra por
  encima de un importe (la boleta de más de S/ 700), sus campos aparecen, con lo que ya se
  sabe de la clienta escrito. El formato del número lo comprueba el servidor.
- **Desde la cita:** quien lleva la caja tiene «Cobrar» en el detalle de la cita desde que
  la clienta llega, y como botón principal cuando la visita ha acabado. Abre el mismo
  cobro, sin pasar por la sección Caja; al cerrarlo, la agenda y la caja se ponen al día.
- **Ventas de la caja:** las cobradas desde que se abrió, de la más reciente a la más
  antigua, también las anuladas (las descartadas sin cobrar no salen). Cada una dice lo que
  la distingue de otra de la misma clienta: qué se vendió y de qué cita («Corte · cita de
  las 18:15», «atención sin cita de las 16:13», «Adelanto de la cita del 28 nov…», «Venta
  rápida · Serum»), y su ticket, con qué se pagó y quién la cobró («Ticket 0043 · Efectivo
  · cobró Antonio»). Al abrirla, la barra dice «Clienta · Ticket 0043», y al anular se
  repite qué ticket se anula. Tocar una la abre como quedó: su ticket y enviarlo otra vez. `SaleOrigin.sold` es una venta ya cobrada
  que se vuelve a ver: se pide por su identificador y nunca se descarta.
- **Anular una venta:** solo una administradora, desde la venta cobrada. Con su motivo y
  cómo vuelve el dinero: con un método de pago (en efectivo sale del cajón) o como saldo a
  favor, si la clienta tiene ficha. Si no se cobró dinero basta el motivo. El cobro de un
  adelanto no se anula. Lo demás lo hace el servidor: la cita vuelve a estar por cobrar y
  nace la nota de crédito. La venta anulada se sigue pudiendo ver e imprimir: su ticket
  dice «VENTA ANULADA», el motivo, cuánto volvió en dinero y cuánto como saldo a favor, y
  que la nota de crédito se entrega aparte. Una venta descartada sin cobrar no tiene
  ticket.
- **Cajas anteriores:** arriba a la derecha de la Caja, esté abierta o cerrada. Las de
  los últimos treinta días, de la más reciente a la más antigua, cada una con cómo cuadró
  (justo, o cuánto sobró o faltó). La elegida enseña su fondo, lo que debía haber y lo que
  se contó, lo cobrado con cada método, sus entradas y salidas y el paso a sus ventas.
  Debajo de un método con comisión, lo que se queda su proveedor y lo que llega al centro
  («Comisión estimada S/ 9.15 · te llegan S/ 300.85»); la caja abierta no lo enseña.
  Una caja que sigue abierta desde otro día lo dice, en la Caja y en sus movimientos. La
  que se cerró otro día distinto del que se abrió lo dice con sus dos fechas («Del dom, 29
  nov a las 15:33 al lun, 30 nov a las 14:09»): solo con las horas no se entendería.
- **Devolver una parte:** solo una administradora, desde la venta cobrada, cuando queda
  más de una línea sin devolver. Se devuelven líneas enteras (un producto que vuelve, un
  servicio que al final no se hizo), con su motivo y cómo vuelve el dinero. Cuánto vuelve
  en dinero y cuánto como saldo lo reparte el servidor, y la pantalla lo dice después. Lo
  devuelto queda marcado en la venta; todas las líneas no se devuelven así: para eso la
  venta se anula. Tras devolver, la venta se relee: si luego se anula, vuelve solo lo que
  quedaba cobrado. El ticket marca las líneas devueltas y cuenta cada devolución: cuándo,
  su motivo, cuánto volvió en dinero y cuánto como saldo, y su nota de crédito, aparte.
- **Entrada o salida de efectivo** que no es una venta, siempre con su motivo. No sale
  listada en la Caja, que es para cobrar: cuenta en lo que debería haber, se ve restada o
  sumada al cerrar, y una a una está en «Cajas anteriores», cada una con su hora, su motivo
  y quién la anotó (`SessionMovement.recordedBy`).
- **Cerrar la caja:** antes de contar, el cierre dice de dónde sale lo que debería haber,
  partida a partida —fondo, cobrado en efectivo y, si las ha habido, entradas, salidas y
  devuelto en efectivo—, para que quien no cuadra vea por qué sin salir de ahí. Las
  cifras son del servidor (`CashBreakdown`, `cashBreakdown`); la app no suma nada. Luego
  se cuenta el efectivo y se compara con lo esperado. Lo que sobre o
  falte queda anotado y a la vista; no se ajusta nada.
- **El ticket por WhatsApp:** en la venta cobrada, «Pasar el ticket por WhatsApp» abre
  WhatsApp con el mensaje del centro y un enlace que abre el ticket en PDF, sin entrar en
  ningún sitio (vale 30 días). Con ficha va a su teléfono; a una clienta de paso se le pide
  el número, con su prefijo. No se envía nada hasta que quien cobra pulsa enviar en
  WhatsApp. El texto se cambia en Ajustes, en los mensajes («Envío del comprobante ·
  WhatsApp»), y lleva el dato «Enlace al comprobante». Por correo sigue yendo adjunto.

### La impresora de tickets

Una térmica de rollo, de 58 u 80 mm, que el centro pone en Ajustes › Caja y métodos de
pago. Es del centro, no de cada dispositivo: su rollo, su dirección en la red y si el
ticket sale solo al cobrar (`TicketPrinterSetup` en Ajustes, `TicketPrinter` en la Caja;
las dos lo leen de `getOwnCenter`).

El ticket lo compone siempre el servidor, en PDF: para la impresora, en una tira del ancho
que imprime el rollo y tan larga como su contenido (`getSaleTicket` con `format`). Lo que
cambia es cómo llega al papel, y eso va detrás de un puerto, `TicketPrinting`
(`core/printing`), que la raíz de composición resuelve según dónde corre la app:

- **En una tablet** (`NetworkTicketPrinting`): dibuja el PDF con los puntos de la impresora
  (203 por pulgada: 576 de ancho en 80 mm, 384 en 58), lo pasa a blanco y negro
  (`TicketRaster`) y se lo envía en ESC/POS (`escPosTicket`) por la red del centro, a su
  puerto 9100. El ticket va dibujado, como imagen: las tildes y la tipografía no dependen
  de la impresora. Vale para cualquier térmica de red, por cable o por wifi, sin instalar
  nada; la impresora necesita una **dirección fija** en la red del centro (reservada en el
  router o puesta en la propia impresora), que es la que se escribe en Ajustes. Sin
  dirección, en una tablet no se ofrece imprimir.
- **En la versión web** (`BrowserTicketPrinting`): le pasa el PDF al navegador y abre su
  «Imprimir», en la impresora que el ordenador tiene instalada, con el papel de su
  controlador. La dirección de la red no se usa. Para que salga sin preguntar, Chrome se
  abre con `--kiosk-printing` y esa impresora como predeterminada.

Por Bluetooth no se imprime.

**Sin la impresora** se prueba con una de mentira, que guarda en un PNG lo que le llega
(`tickets-impresos/`), punto a punto:

```bash
python tool/fake_printer.py
```

En Ajustes se pone como dirección la de este ordenador en la red (la de `ipconfig`,
también desde el emulador) y se pulsa «Imprimir una prueba». No vale `10.0.2.2` ni
`localhost` mientras haya un `flutter run` abierto: en el propio ordenador, el 9100 lo
ocupa DevTools de Flutter, y el ticket se iría ahí sin que nada falle.

### Buscar un producto

Al añadir productos a una venta, si el centro vende nueve o más se puede buscar por
nombre, sin mirar tildes ni mayúsculas (`productsMatching`); con menos caben a la vista y
no hay buscador.

### Lo que se le hizo de más, y de quién es una venta

- **Un servicio que no estaba reservado** y se hizo en la sesión se añade al cobrar la cita
  (`ExtraServiceCard`, `addSaleExtraService`): qué servicio, su variante si tiene, y quién
  lo hizo. Queda también en la agenda, ya terminado; el espacio lo pone el servidor. Uno con
  consentimiento no se añade así.
- **Una venta sin ficha** puede pasar a ser de alguien, antes o después de cobrarla
  (`SaleClientCard`, `assignSaleClient`): se busca a la persona y se la elige, y la venta
  cuenta en su historial.

## Etiquetas de estado

Todo estado que se enseña —de una cita, un pago, una caja, un documento, un centro…— es
una `StatusTag(texto, tone: StatusTone.x)` de `embed_shared` (`ui/widgets/status_tag.dart`),
en las dos apps. Ninguna pantalla dibuja su propia píldora ni pinta un estado como texto de
color. El color sale de lo que significa el estado, no de la pantalla:

| Tono | Significa | Ejemplos |
|---|---|---|
| `neutral` | en espera, nada que hacer todavía | Reservada, Sin avisar, Sin pagar |
| `info` | asegurado o avisado | Confirmada, Aviso enviado, Adelanto pagado, En prueba |
| `highlight` | la clienta está aquí, o es lo tuyo | Llegó, Puede pasar, Primera visita |
| `active` | está pasando ahora (la única rellena) | En curso, Abierta, Preparándose |
| `positive` | hecho y en orden | Finalizada, Pagada, Cuadró, Vigente, Con acceso |
| `attention` | pide algo, sin cortar el paso | Por cobrar, Falta el adelanto, Falta firma, Faltan datos |
| `critical` | algo salió mal o corta el paso | No se presentó, Anulada, Faltaron, Pago vencido |
| `inactive` | ya no cuenta (sin relleno) | Cancelada, No realizada, Retirado, Sin acceso |

`small` es la de las tarjetas de la agenda, y `onCard` la aclara sobre una tarjeta de su
mismo tono. Las tarjetas de la agenda toman el fondo de su tono (`StatusTone.card`,
`entryTone`). La etiqueta dice en qué está algo; lo que se puede hacer va en un botón, y
lo que explica o avisa sigue siendo una frase o un `NoticeBanner`. Un estado se dice
igual en todas partes («Falta el adelanto», «Confirmada», «No realizada», «Retirado»). El
diseño está en el lienzo, página «Etiquetas de estado».

## Las opciones secundarias tienen forma de botón

Una opción que es solo un texto («Añadir producto», «Quitar sus datos», «Cambiar») se
confunde con un dato más de la pantalla. Por eso en toda la app, y en el panel de
plataforma, la opción secundaria tiene forma: una píldora suave del color de acento. Sale
del tema común (`buildAppTheme`, `textButtonTheme`), así que un `TextButton` sin estilo
propio ya la lleva. Tres reglas:

- **Lo que añade lleva «+»** (`AddButton`, de `embed_shared`): un producto a la venta, otro
  servicio a la cita, una fase, un tramo del horario, un servicio a una categoría.
- **El color dice lo que hace o dónde está** (`OptionTone`): `danger` para lo que quita o
  deshace algo que no vuelve («Retirar del catálogo», «Anular la venta», «Ya no trabaja
  aquí») y `onDark` sobre un fondo oscuro. No se cambia solo el color del texto: el fondo
  va con él.
- **Dos opciones juntas van separadas** (8 de aire), igual que una opción y la etiqueta de
  estado que tiene al lado: con forma, pegadas se leen como una sola.

La jerarquía queda en tres escalones: relleno, la acción principal; contorno, la segunda;
píldora suave, lo demás. Una respuesta que se elige entre varias no es una opción de estas:
es un `OptionButton`.

## Lo que está mal, cómo se dice

Lo que no está bien relleno o no se ha podido hacer no se dice solo poniéndolo en rojo: se
hace notar con **un toque de atención** (`Nudge`, en `embed_shared`): lo que avisa se mueve
un instante de lado a lado, cada vez menos, y se queda quieto. Es corto (420 ms), no
parpadea ni rebota, y no se mueve si en el dispositivo se ha pedido menos movimiento. Hay
tres formas de decirlo, las tres en `embed_shared/ui/widgets`, y ninguna pantalla pinta la
suya:

- **En un campo** (`FieldNudge`): envuelve al `TextField` y lo ve en su `errorText`, sin
  que haya que decirle cuándo; avisa cuando el campo pasa a estar mal. Con `attempt` vuelve
  a avisar aunque el error sea el mismo: es para cuando se insiste en seguir sin haberlo
  arreglado («Dar de alta y continuar», «Guardar» en la ficha). Una prueba de arquitectura
  comprueba que todo campo con `errorText` lo lleva.
- **Junto a lo que afecta, cuando no es de un solo campo** (`InlineError`): «Tiene que
  acabar después de empezar.», «Elige su categoría.».
- **Un aviso en la pantalla** (`NoticeBanner`): entra con suavidad, con su icono, y si
  corta el paso (`blocking`) da además el toque de atención; lo que solo avisa, no. Si
  cambia lo que dice, vuelve a avisar.

## El teclado

Al tocar fuera del campo en el que se escribe, el campo suelta el foco y el teclado se va,
en toda la app (`TapOutsideUnfocus`, en `embed_shared`, puesto una sola vez por encima de
todas las pantallas). Pasar a otro campo no cuenta como «fuera», y lo que se toca —un
botón, una fila— hace lo suyo igual. Sin ello, en una tablet el teclado se queda hasta que
se cierra con su propia flecha.

## Cómo habla la app de la clientela

Cada centro llama de una forma a quien atiende: clientas en un centro de estética, clientes
en una barbería, pacientes en una clínica. La palabra la elige el centro, de las que
mantiene la plataforma, y llega con el centro al entrar (`OwnCenter.clientTerm`): su
singular, su plural y su género gramatical.

- `lib/core/ui/client_words.dart` tiene las tres piezas. `ClientNoun` es la palabra;
  `ClientNounScope` la pone al alcance de todas las pantallas, diálogos incluidos, desde
  `app.dart`; `ClientWords.of(context)` da las formas ya concordadas: «Nueva clienta»,
  «ningún paciente», «los clientes». Sin sesión se usa la forma genérica.
- La gramática (artículos y concordancias) está en los textos, no en el código: las
  claves `term…` de `app_es.arb`. Las frases que hablan de la clientela reciben la
  forma que necesitan como parámetro.
- **Lo que se dice de una persona concreta se escribe sin género** y sin la palabra del
  centro, porque no se guarda el sexo de nadie: «Es la misma persona: abrir su ficha», «No
  ha autorizado fotos de sus sesiones».
- **El personal, también sin género:** «Administración», «Pídeselo a administración».
- En las pruebas, `inApp` monta un centro que dice «clientas»; para probar otro se le
  pasa `noun`.

## Módulos del centro

Un centro puede no tener ficha clínica (una barbería) o tenerla sin fotos. Llega con el
centro al entrar (`OwnCenter.clinicalRecord` y `clinicalPhotos`) y lo decide el servidor:
los pasos de una cita ya vienen sin lo que el centro no tiene, y los módulos llegan ya
**en vigor** (las fotos necesitan la ficha: esa regla es del servidor y la app no la
repite). En la app solo hay que no enseñar lo que no existe, cada cosa con su módulo:

- **Ficha clínica**: el bloque de alertas y la pestaña «Ficha clínica» de una persona
  (`ClientsViewer.readsClinicalRecord`), las tarjetas de cuestionarios y notas de sesión
  en Documentos, el cuestionario y las notas en «Qué pide» de un servicio, la vigencia
  del cuestionario, la colegiatura y el registro de accesos.
- **Fotos clínicas**: la pestaña «Fotos», «pide fotos» en el servicio, el texto «Fotos
  clínicas» de Documentos y «Fotos de sus sesiones» en lo que ha autorizado.
- Los motivos para saltarse un paso siguen al paso (`SkipStep.offered`): el cuestionario
  y las notas son de la ficha; la autorización de fotos y las fotos, de las fotos.

Los consentimientos, lo firmado, la privacidad, las novedades y la publicidad de su imagen
no dependen de ningún módulo.

## Ajustes

`features/settings` es la configuración del centro. Se ve como en una tablet: la lista de
apartados a la izquierda y, a la derecha, el que se ha elegido (`SettingsScreen`). El
apartado «Tu cuenta» (quién eres y el cambio de tu PIN) lo tiene todo el mundo y lo pone
el armazón, porque es de `features/access`; el resto es solo de una administradora, así
que a los demás se les enseña su cuenta sin lista. En la lista solo están los apartados
que existen.

**Cambios sin guardar.** Antes de dejar atrás un formulario con cambios sin guardar —al
cambiar de apartado o al volver a la lista del equipo, del catálogo, de los documentos o
de los mensajes— se pregunta: «Seguir aquí» o «Salir sin guardar». La pantalla de Ajustes
es una `UnsavedChangesScope` (`core/ui/unsaved_changes.dart`) y cada formulario dice si
tiene cambios con un `UnsavedMark`; los que guardan con `SaveRow` lo hacen por su
parámetro `changed`, que cuenta también lo escrito que aún no vale. Un formulario nuevo
que nadie ha tocado no cuenta. Ir a otra sección de la app o bloquear la sesión no
pregunta porque no pierde nada: Ajustes sigue montado y al volver está como se dejó.

Cada apartado tiene su propio puerto (`CashSettingsGateway`, `BusinessGateway`…), para
que el módulo no acabe en una sola interfaz con todo. Lo que comparten está aparte: la
tarjeta que carga y reintenta (`SettingsCard`), el pie de guardar (`SaveRow`) y la
traducción de los fallos del servidor (`guardSettings`).

- **Datos del negocio.** Nombre comercial, razón social, documento del contribuyente,
  régimen tributario y a qué se dedica; solo el nombre es obligatorio. Nada de lo que se
  elige está fijado en la app: los tipos de centro son los que la plataforma tenga dados
  de alta (estética, peluquería…), y los regímenes y cómo se llama el documento («RUC»)
  son los del país del centro. Todo ello lo da el servidor. A qué se dedica es de marcar
  varios: un centro que hace estética y peluquería marca las dos cosas; no hay «mixto».
  Aquí se elige también cómo llama el centro a quien atiende; al guardar, toda la app
  pasa a hablar con esa palabra sin volver a entrar.
  Que el documento tenga el formato del país y no lo use otro centro lo comprueba el
  servidor al guardar. Al guardar, la sesión vuelve a leer el centro
  (`SessionController.refreshCenter`), porque su nombre se enseña en más sitios.

  Debajo, en su propia tarjeta y con su propio botón, **dónde está y cómo llamar**: la
  dirección, el teléfono y el WhatsApp de la sede. La dirección sale en los recordatorios
  de cita, y los tres se pueden poner en los mensajes del centro. El teléfono se guarda
  como el centro lo escribe; el WhatsApp va con el prefijo del país (con él se abre el
  chat) y se guarda sin espacios: si le falta el prefijo, se dice y no se puede guardar.
  Guardar el contacto no toca ni el nombre ni la zona horaria de la sede.

- **Equipo.** Quién trabaja en el centro. La lista dice qué hace cada cual y marca a quien
  está «Sin PIN», porque no puede entrar; quien ya no trabaja aquí sale solo si se pide.
  Al tocar a alguien, su ficha ocupa el apartado. «Qué hace en el centro» son dos
  preguntas: si **atiende** (un interruptor) y **qué lleva del centro**, una sola opción
  (Nada, Recepción y caja, Administra), porque administrar ya incluye la recepción y la
  caja; debajo se dice qué abre cada una. Cada bloque sale solo si
  hace falta: lo de profesional (color en la agenda, nivel, colegiatura) si atiende; quién
  ve la ficha clínica y la colegiatura, solo si el centro lleva ficha clínica
  (`OwnCenter.clinicalRecord`); «puede reservar y mover citas» y «puede cobrar sus citas»,
  solo para quien únicamente atiende, y al guardar a quien lleva algo del centro van
  apagados (ver [Perfiles y permisos](#perfiles-y-permisos)); el correo es obligatorio
  para quien administra. El PIN se pone aparte
  y se guarda al momento. «Ya no trabaja aquí» se confirma y no borra nada; el servidor no
  lo deja si le quedan citas por delante, ni deja al centro sin nadie que administre, y se
  dice. Si le quedan citas, al decir que se va (o al fallar el guardado por eso) sale
  cuántas son y a quién pasárselas de una vez (`TeamHandover`): solo a quien atiende y
  sigue en el equipo. Las que no caben —la otra no hace ese servicio, o está ocupada o
  fuera de turno— se quedan como estaban y se listan con su motivo, para moverlas desde
  la agenda. Debajo de la lista, el **cuadrante** (`TeamRoster`): una semana con qué
  horario hace cada cual cada día, ya con su patrón y sus ausencias aplicados
  (`getWorkSchedule`), con flechas para cambiar de semana; salen quienes atienden y
  quien, sin atender, tenga horario esa semana, y tocar a alguien abre su ficha. Después, los **niveles** de profesional (para los centros donde el
  precio depende de quién atiende): se añaden, se renombran y se quitan, y cada cambio se
  guarda al momento. Uno que tiene alguien del equipo no se puede quitar; añadir otra vez
  uno quitado lo recupera, porque el servidor no los borra. Su orden, del más básico al
  más alto, se cambia con las flechas de cada uno (`TeamGateway.moveLevel`): es el orden
  en que salen los precios por nivel. Al cambiar el equipo, el armazón recarga la agenda.

  **Qué servicios hace.** En la ficha de quien atiende, los servicios que el centro
  ofrece, por categorías, para marcar todos los suyos de una vez y guardar
  (`TeamServicesForm`, `MemberServices`, `memberServicesProvider`). Es la misma relación
  que «quién lo hace» de cada servicio, vista desde la persona: lo que se marca aquí sale
  allí y al revés. Uno que tenga marcado y el centro ya no ofrezca no se enseña, y se
  conserva al guardar.

  **Turnos y horario de cada profesional.** Quien empieza a atender trabaja cuando abre
  el centro, sin configurar nada (se lo asigna el servidor). En su ficha, «Su horario»
  deja elegir entre *el del centro* y *uno propio*: cada día de la semana, un turno o
  libre, y si rota, un ciclo de hasta cuatro semanas (la semana 1 es la del día en que
  empieza). Rige desde la fecha que se elige; el anterior se conserva hasta la víspera,
  y si ya había uno puesto para más adelante se parte de él y guardarlo lo sustituye.
  Los **turnos** («Mañana», «Partido»…) se definen una vez en «Equipo», debajo de los
  niveles, con el mismo editor de tramos que el horario del centro (`SlotsEditor`);
  cambiarle las horas a un turno se las cambia a todas las que lo tienen, y uno que está
  en el horario de alguien no se puede quitar. Mover horas no cancela citas: se dice
  cuántas han quedado fuera. Modelo: `WorkShift`, `StaffPattern` (`.center`,
  `sameAs`), `StaffSchedule` (`current`, `upcoming`, `latest`);
  `StaffScheduleGateway` y `StaffScheduleEditor`.

  **Ausencias y cambios.** Debajo de su horario, lo que se sale de él unos días: *no
  viene* (vacaciones, permiso o día libre, de una fecha a otra), *hace otro turno* o
  *hace horas de más* un día. Se ven los que quedan por delante, a un año vista, y se
  quitan con un toque; apuntar uno dice a cuántas citas deja fuera. Modelo:
  `StaffExceptionKind`, `StaffExceptionData`, `StaffException`, `StaffExceptions`.
  `LabeledButton` es el botón con su etiqueta encima («Desde · lun, 4 ene 2027») que
  comparten esta tarjeta y los días distintos del centro. `SettingsFrame` es el marco de
  tarjeta que comparten las que no cargan nada por sí mismas.

- **Espacios y máquinas.** Dos listas que se cambian en el sitio. Los *espacios* son donde
  se atiende (cabinas, sillones, consultorios): un servicio que los pide solo se reserva
  si hay uno libre. Las *máquinas* son lo que se comparte entre cabinas (el láser, el
  HIFU): dos citas no usan la misma a la vez. En el código y en la API se llaman
  `equipment`; en pantalla, «máquinas», porque «equipo» ya es el personal. Se añaden, se renombran y se quitan, y cada cambio se
  guarda al momento; añadir otra vez uno quitado lo recupera. No se puede quitar una
  máquina que un servicio en uso necesita, ni el único espacio que le queda a un servicio:
  lo comprueba el servidor y se dice. `NamedListForm` es el editor de listas de cosas
  con nombre que comparten este apartado y los niveles del equipo. Donde el orden cuenta
  (aquí y en los niveles) cada fila lleva sus flechas: mover una es darle a cada cual su
  puesto (`moved`, en `domain/model/list_order.dart`) y guardar solo las que cambian.

  Debajo, los **bloqueos**: para unas horas o unos días (una cabina en obras, una máquina
  en revisión) se elige qué, desde cuándo y hasta cuándo, con día y hora del reloj de la
  sede (`Branch.instantOf` y `Branch.wallClock` hacen la conversión, sea cual sea la zona
  de la tablet). Se listan los que quedan por delante, a un año vista, y se quitan con un
  toque. Mientras dura, la agenda da el recurso por ocupado; bloquear no cancela las
  citas ya reservadas: se dice cuántas han quedado encima.

- **Documentos.** Los textos que la clienta lee y acepta o firma, ordenados por para
  qué sirven y no por su tipo técnico. *Lo que acepta cada clienta* es un texto de cada
  (privacidad, fotos clínicas, comunicaciones comerciales, fotos en publicidad): si
  falta, se ofrece añadirlo. El de las fotos clínicas solo sale si el centro las hace; los
  demás, siempre. Los cuatro se le preguntan en la tablet una sola vez. *Consentimientos* hay los que hagan falta, en cualquier
  centro: no dependen de la ficha clínica. Con ficha clínica salen además las *preguntas
  de cada tratamiento*, las que hagan falta, y el *cuestionario de salud*, uno por
  centro, cada cosa en su tarjeta: las primeras las pide cada servicio; el segundo lo
  rellena una vez y vale para todos los que lo piden. Cada documento tiene **versiones**: se trabaja en un
  borrador y, al publicarlo confirmando que lo ha validado el responsable sanitario o
  legal, pasa a ser la versión en uso; lo ya firmado guarda la suya. «Publicar» publica
  lo que se está viendo, guardándolo antes si hace falta. Al añadir se parte de la
  biblioteca de la plataforma (lo que el centro no haya copiado ya, porque dos
  documentos de una clase no comparten nombre) o de cero. Los campos que se rellenan
  solos se ponen con un toque, y cada clase ofrece solo los que el servidor le
  rellena: lo que se acepta al registrarse no sabe de servicios ni de profesionales.
  Cuando la plataforma mejora un texto del que se copió, se dice y se trae como
  borrador. Un documento que un servicio en uso pide no se puede dejar de usar: lo
  comprueba el servidor. Uno que **nunca se ha publicado** no lo ha visto nadie ni lo
  puede pedir un servicio: no se deja de usar, se **descarta** (con confirmación en la
  misma ficha) y desaparece; si venía de la biblioteca, vuelve a ofrecerse. Uno
  publicado solo se deja de usar, porque lo firmado o respondido con él se conserva. En
  cada lista va primero lo que se usa; lo que ya no, **plegado** al final («2 que ya no
  se usan»), igual que en las notas de sesión. Modelo: `TemplateKind`, `TemplateField`, `TemplateContent`,
  `TemplateVersion`, `CenterTemplate`, `CenterTemplates`; `DocumentsGateway`,
  `DocumentsEditor`, `DocumentsPane`, `DocumentForm`.

  Los **cuestionarios** (el de salud, uno por centro, y las preguntas de cada
  tratamiento) son un documento más, con las mismas versiones, pero en vez de un texto
  llevan preguntas y, si acaso, una introducción. Cada pregunta se resume en una línea
  y se abre para decir qué pregunta, cómo se responde (sí o no, una opción de una
  lista, texto libre), si hay que responderla para seguir y con qué respuestas avisa en
  la ficha de la clienta. Se ordenan con las flechas. A una incompleta se le dice qué
  le falta y no se puede guardar. El identificador de una pregunta no se enseña: una
  nueva recibe uno que no ha tenido ninguna otra (con él se guardan las respuestas) y
  cambiarle el texto lo conserva. Si se cambia el texto de una opción que avisaba,
  sigue avisando. Modelo: `TemplateQuestion`, `AnswerKind`, `QuestionFlaw`;
  `QuestionsEditor`.

  Al final del apartado va algo que no es un documento pero es de la misma familia.
  Las **notas de sesión** (con ficha clínica): plantillas con los campos que
  la profesional apunta al terminar un servicio, cada uno con su nombre, cómo se
  rellena (texto, número, una opción de una lista, un producto con su lote) y si es
  obligatorio. No tienen versiones: al guardar cambian para las notas que se escriban
  desde entonces, y las ya escritas conservan sus etiquetas. Dos campos no se llaman
  igual, y la que un servicio tiene no se deja de usar. Modelo: `NoteField`,
  `NoteTemplateData`; `SessionNotesGateway`, `NoteFieldsEditor`, `SessionNoteForm`. Lo
  que comparten el editor de preguntas y el de campos está en
  `list_editor_parts.dart` (`InlineField`, `EntryLine`, `OrderedRow`, `OpenEntry`,
  `OptionsEditor`).

- **Mensajes.** Lo que el centro le escribe a la clienta, por mensaje y por canal, con
  cuándo sale cada uno (la hora del recordatorio es la de «Citas y reservas»). Solo
  están los que de verdad se envían: el recordatorio (correo y WhatsApp) y, por correo,
  el cambio de cita, el comprobante y el documento firmado. En la ficha de cada uno se
  escribe el texto (un correo lleva además asunto), los datos que se rellenan solos se
  ponen tocándolos, y al lado se ve el mensaje ya relleno con una cita de ejemplo y los
  datos reales del centro, así que lo que al centro le falta (dirección, teléfono,
  WhatsApp) se ve vacío y se avisa. Una línea cuyos datos están todos vacíos no se envía
  (un centro sin dirección no manda «Dirección: .»); la regla es del servidor y
  `MessageText.filled` la repite para que el ejemplo sea lo que llega. Un dato que ese mensaje no sabe rellenar, o unas
  llaves a medio escribir, no dejan guardar; el servidor tampoco los acepta. Se puede
  volver al texto propuesto, confirmándolo. Modelo: `MessageKind` (con sus `fields`),
  `MessageField`, `MessageText` (`flawFor`, `filled`), `CenterMessage`;
  `MessagesGateway`, `MessagesEditor`, `MessagesPane`, `MessageForm`.

- **Dispositivos.** En un grupo propio, «Seguridad». Arriba, el **bloqueo de la
  pantalla**: tras cuántos minutos sin uso (1, 2, 3, 5, 10, 15 o 30; si el centro tiene
  otro, puesto por la API, se ve también) y si además se bloquea al apagarse la pantalla.
  Cada cambio se guarda al tocarlo, esta tablet lo aplica ya (vuelve a leer el centro) y
  las demás al entrar; si no se guarda, se ve lo que había. Modelo: `ScreenLock`;
  `DevicesGateway.saveScreenLock`. El aviso de pantalla apagada es el del sistema
  (`ACTION_SCREEN_OFF`, en `MainActivity`, canal `embed/screen`), y no que la app pase a
  segundo plano: elegir una foto, abrir WhatsApp o guardar un archivo no la bloquean. Lo
  recibe `InactivityWatcher` (`core/device/screen_off.dart`); la versión web no lo tiene.

  Debajo, desde dónde se puede entrar al
  centro: primero el que se está usando y después los de uso más reciente, cada uno
  con desde cuándo tiene acceso y su último uso («hoy, 18:20», «ayer, 09:05» o el día).
  Desvincular se confirma en la misma fila y quita el acceso al instante; hacerlo con
  el que se está usando avisa de que la sesión se cierra, y la app vuelve a la
  pantalla de vincular (es el corte `SessionCut.deviceUnlinked` del acceso). Los que
  ya no tienen acceso van aparte y apagados: los cinco últimos, y el resto se pide,
  porque con el tiempo son muchos. Uno nuevo no se añade aquí: se vincula en él mismo.
  Modelo: `CenterDevice`, `CenterDevices` (`linked`, `unlinked`); `DevicesGateway`,
  `DevicesEditor`, `DevicesPane`.

- **Copia de los datos.** En «Seguridad y datos», debajo de «Dispositivos». Se pide un
  archivo con todo lo del centro (un Excel y, en carpetas, los documentos firmados y
  las fotos). No se genera al momento: queda preparándose, la app sigue libre y la
  lista se vuelve a leer sola hasta que está lista. «Guardar» la descarga a un fichero
  temporal, sin cargarla en memoria (`ApiClient.download`), abre el «Guardar como» de
  Android para que se elija dónde va (`fileSaverProvider`, canal `embed/files` de
  `MainActivity`) y borra lo descargado. La lista dice qué es cada copia, quién la
  pidió y en qué está; se puede guardar 7 días y después su archivo se borra del
  servidor. Enseña las cinco últimas y el resto se pide. Modelo: `DataExport`,
  `DataExports`; `DataExportsGateway`, `DataExportsEditor`, `DataExportsPane`.

- **Lista de espera** (en `features/booking`). Nace al reservar: cuando la cita no cabe
  ese día, «Apuntar en la lista de espera» guarda a la clienta para su primer servicio y
  su profesional, entre dos días (de entrada, una semana); los demás servicios de la
  cita y la nota van en su nota. La lista se abre desde la agenda («Lista de espera»):
  quién espera, para qué, con quién y entre qué días, la que lleva más tiempo primero.
  «Reservar cita» abre la reserva con esa clienta ya elegida, en el primer día que le
  vale, y al reservar la saca de la lista enlazada con su cita; «Quitar de la lista» se
  confirma. Las que ya pasaron su último día no se quitan solas, que puede que aún quieran
  la cita: no cuentan entre las que esperan ni encajan en ningún hueco, y quedan aparte,
  plegadas al final («1 ya pasó su fecha…»), para llamarlas, reservarles o quitarlas
  (`WaitlistEntry.passedBy`, con el hoy de la sede). El plegado es `FoldedSection`, el
  mismo de lo que ya no se usa en Documentos. `WaitlistEntry`, `WaitlistOffer`,
  `WaitlistScreen`, `waitlistProvider`;
  `BookingGateway.addToWaitlist/waitlist/stopWaiting/markWaitlistBooked`, y `book`
  devuelve ya el identificador de la cita.
  **El hueco liberado:** al cancelar una cita desde la Agenda o desde «Mi día», al quedar
  «No realizada» o al moverla a otra hora, el armazón pregunta
  quién de la lista encaja en el hueco que deja (`waitlistFitting`: espera uno de esos
  servicios, le vale ese día y lo quiere con esa profesional o con cualquiera) y, si hay
  alguien, lo avisa arriba (`FreedSlotBanner`) hasta que se mira o se cierra. «Ver quién
  encaja» abre la lista con solo esas (`WaitlistScreen.fitting`) y la reserva sale en el
  día del hueco. `FreedSlot` lleva las dos reglas: no avisa de un hueco que ya ha pasado
  (`isAhead`) ni de una cita que solo se ha movido dentro de su misma hora
  (`stillTakenAt`). Solo a recepción; el aviso no pasa de una persona a otra tras un
  bloqueo.

- **Preparar el día** (`features/reminders`). Una sección de la barra, «Preparar», para
  quien lleva la agenda: lo que se hace antes de que la clienta llegue. Las citas por
  llegar de un día (empieza en mañana; arriba hay una tira con los quince días, de hoy a
  dos semanas, cada uno a un toque), cada una con el recordatorio ya escrito con el texto
  de «Mensajes». Debajo de la tira, cuatro cifras dicen cómo va el día —por llegar, sin
  avisar, sin confirmar y por resolver— y cada una, al tocarla, deja a la vista solo sus
  citas (`ReminderFilter`, `DayReminders.only`); al cambiar de día se vuelven a ver todas.
  Un día sin citas lo dice con calma, y si algo falla al avisar o confirmar se dice en la
  propia cita, que es donde se está mirando.
  Quien tiene varias citas ese día tiene una fila por cita, que cada una tiene lo suyo que
  preparar, y un solo mensaje, el mismo en todas, con la hora de cada una y los servicios
  de todas: al enviarlo desde una quedan avisadas todas (lo hace el servidor).
  Las etiquetas dicen en qué está: si se le ha avisado, si ha dicho que viene y si es su
  primera visita. «Enviar WhatsApp» abre el enlace `wa.me` con Android
  (`linkOpenerProvider`, canal `embed/links` de `MainActivity`) y la deja avisada, con su
  hora en el reloj de la sede; avisada, «Volver a abrir WhatsApp» lo reabre sin apuntar
  nada. «Marcar confirmada» apunta en la cita que viene; si fue un error, «Quitar
  confirmación» la deja otra vez sin confirmar (también desde el panel de la cita, con el
  mismo nombre). Un aviso cuenta para la hora a la que se envió: si la cita cambia de hora,
  aunque sea el mismo día, vuelve a salir sin avisar, con el mensaje de la hora nueva (lo
  decide el servidor). Va relleno el botón que toca: primero avisar y, avisada, confirmar. Lo que hay que resolver sale debajo con su botón:
  «Completar ficha» si a un servicio le faltan sus datos, y «Cobrar adelanto» si la cita
  lo espera; los abre el armazón, con la ficha y el cobro de siempre. Une los
  recordatorios (`listReminders`) y la revisión del día (`getDayReview`). Modelo:
  `Reminder`, `ReminderPending`, `ReminderFilter`, `DayReminders`; `RemindersGateway`, `RemindersDesk`,
  `RemindersScreen`.

- **Puesta en marcha.** El primer apartado de «El centro». No es un asistente con
  pantallas propias: cada cosa se configura en su apartado de siempre, y aquí se ve
  cuánto lleva el centro, si ya puede dar citas o qué le falta para poder, y un «Ir»
  a donde se hace cada paso. Lo que no deja rastro (la caja, la tablet) se marca a
  mano; lo opcional se puede decir que no se va a hacer. Desde el paso de los
  servicios se parte del catálogo base de la plataforma: se marcan los que el centro
  hace, con su precio y, de una vez, quién los hace, para que nazcan reservables; los
  que ya tiene no se vuelven a ofrecer. Modelo: `SetupStep`, `SetupProgress`,
  `BaseService`, `BaseCatalogChoice`; `SetupGateway`, `SetupEditor`, `SetupPane`,
  `BaseCatalogForm`.

- **Logo.** Una tarjeta al final de «Datos del negocio». Se elige de las imágenes de la
  tablet con el selector de archivos de Android (`imagePickerProvider`, canal
  `embed/files`), la app lo deja en PNG y, si era grande, lo reduce a 512 píxeles de
  lado; se cambia y se quita, confirmándolo. Sale arriba en el ticket. `BusinessGateway`
  (`logo`, `saveLogo`, `removeLogo`), `centerLogoProvider`, `BusinessLogoCard`.

- **Citas y reservas.** En el grupo «Reglas», junto a la caja. Lo que el centro decide
  de reservar y de faltar se guarda junto: cada cuánto puede empezar una cita (la
  rejilla con la que se proponen los huecos), con cuánta antelación se cancela sin que
  cuente como tardío, cuánto se guarda el hueco de una cita que espera su adelanto, la
  regla por faltas y los recordatorios de la víspera con su hora. La regla por faltas
  solo pide sus datos si está encendida, y entonces los necesita todos (cuántas, en
  cuántos meses y qué adelanto: un importe o un porcentaje de la cita); apagada los
  conserva si estaban completos. Aparte, con ficha clínica, los meses que vale un
  cuestionario de salud. Modelo: `BookingRules`, `NoShowRule`; `CenterRulesGateway`,
  `CenterRulesEditor`, `BookingRulesPane`.

  Al final, los **motivos para saltarse un paso** de la llegada de una clienta: una lista
  principal, «Para cualquier paso», con sugerencias que se añaden con un toque, y
  plegada debajo, «Solo para un paso concreto», con los de cada paso. El consentimiento
  no aparece porque es el único que no se puede saltar, y un centro sin ficha clínica
  solo ve los pasos que tiene. Quitar un motivo no cambia lo ya apuntado; añadirlo otra
  vez lo recupera. Modelo: `SkipStep`; `SkipReasonsGateway`, `SkipReasonsCard`.

- **Catálogo.** Lo que el centro hace y lo que vende, en dos listas («Servicios» y
  «Productos»). Cada **categoría** es una tarjeta con lo suyo dentro, cuántos se ofrecen
  en ella y su fila «Añadir un servicio», que abre la ficha con esa categoría ya puesta;
  arriba, «Nuevo servicio» es la acción de la pantalla. A partir de nueve
  (`catalogSearchFrom`) sale un buscador que no distingue mayúsculas ni tildes
  (`catalogNameMatches`); buscando solo se mira. Con el catálogo vacío no hay lista sino
  por dónde empezar. Tocar algo abre su ficha, que lleva su nombre por título. De un
  **servicio** se rellena lo esencial: nombre, categoría, precio, duración y **quién lo
  hace** (sin nadie marcado no se puede reservar, y se avisa). Si la duración la ponen sus
  variantes puede quedar vacía, y si va por fases no se pide. De un **producto**: nombre,
  categoría y precio. «Retirar del catálogo» no borra nada y se deshace con «Volver a
  ofrecer»; que está retirado se dice con una etiqueta junto al nombre, no en el botón.
  Una categoría nueva se crea en la lista («Nueva categoría») o **en la propia ficha**
  (`CatalogCategoryField`), sin tener que salir: por eso `addCategory` devuelve la que
  crea. El lápiz de una categoría la deja cambiar de nombre y quitarla; con algo que se
  ofrece dentro no se puede quitar, y se dice en vez de dejar un botón que falla (es la
  misma regla del servidor, `Catalog.offeredIn`). Un servicio se guarda entero en el servidor, así que el
  adaptador vuelve a leerlo y reenvía tal cual lo que la ficha no toca (variantes, fases,
  precios por nivel, adelanto, requisitos, espacios y equipos): guardar lo esencial no
  pierde nada. Al cambiar el catálogo, el armazón hace que la caja vuelva a leer los
  productos. Modelo: `Catalog`, `ServiceRow`, `ServiceBasics`, `ServiceSheet`,
  `ProductData`; `CatalogGateway` y `CatalogEditor`. Pantallas: `CatalogPane`,
  `CatalogList`, `CatalogServiceSheet`.

  Cuando el servicio ya existe, debajo de lo esencial van sus otras seis partes
  **plegadas**, cada una con lo que tiene puesto en una línea (`catalog_summary_text.dart`:
  «Axilas · Piernas», «Por fases, 90 min · limpieza de 10 min», «30 % del precio»…), para
  leer la ficha de un vistazo y abrir solo lo que se va a cambiar. Cada parte se guarda
  por separado. Una parte cerrada sigue montada: conserva lo escrito y cuenta como cambio
  sin guardar al salir. Las dos primeras: **Variantes** («Axilas»,
  «Piernas completas»): se añaden, se cambian y se quitan, y cada cambio se guarda al
  momento; la que no dice duración o precio hereda los del servicio, y si a alguna le
  falta la duración hay que ponerla en el servicio. Cada variante puede llevar además
  **su precio según el nivel** de quien la hace (un campo por nivel del centro; en
  blanco, el de la variante) y **sus fases propias**, que sustituyen a las del servicio:
  con ellas ya no dice otra duración. Las fases se editan con la misma pieza que las del
  servicio (`CatalogPhasesEditor`). Quitar una la retira, y añadirla otra
  vez la recupera con lo que tuviera. **Precio según quién lo hace**: otro precio para un
  nivel o para una persona de las que lo hacen; el de la persona manda sobre el de su
  nivel, y vaciar el campo vuelve al del servicio. Cada parte toca solo lo suyo: el
  adaptador lee el servicio, cambia esa parte y lo reenvía entero (`_resend` y
  `_request` en `CatalogApiGateway`).

  Y otras dos. **Tiempos**: si va de un tirón o por fases de trabajo y de espera (se
  empieza y se acaba trabajando; mientras algo actúa, quien atiende queda libre), la
  limpieza de después, que deja ocupados el espacio y la máquina y, si se marca, también
  a quien atiende, y los días que conviene dejar entre sesiones, que solo avisan. Por
  fases, lo que dura el servicio es lo que suman: deja de tener duración propia, y si
  vuelve a ir de un tirón se queda durando eso. **Adelanto**: lo que se pide al
  reservarlo, que es nada, un importe o un porcentaje. Modelo: `ServiceTiming`,
  `ServicePhase`, `ServiceDeposit`.

  Después, **Dónde y con qué**: los espacios en los que se puede hacer (vale
  cualquiera de los marcados que esté libre; sin ninguno, no ocupa espacio) y los equipos
  que necesita (todos a la vez).

  Y la última, **Qué pide**: lo que hace falta de la clienta antes de empezar y lo que
  se apunta al terminar. El registro (ninguno, nombre y teléfono, o completo), el
  consentimiento, el cuestionario de salud (no lo pide, solo el del centro, o con las
  preguntas de un tratamiento), las fotos de la sesión y la plantilla de sus notas. Dos
  cosas se arrastran solas y se dicen: con consentimiento el registro es completo, y
  con preguntas propias se pide el cuestionario. Solo se ofrecen los documentos
  publicados y en uso (los lee de los mismos proveedores que el apartado
  «Documentos»); si el servicio tiene uno que ya no se puede pedir, se enseña para
  poder cambiarlo. Si pide el cuestionario y el centro no tiene uno publicado, se
  avisa. Un centro sin ficha clínica solo ve el registro, y sin fotos clínicas no ve
  las fotos. Modelo: `ServiceRequirements`, `RegistrationLevel`, `PhotosPolicy`.

- **Horario.** Tres tarjetas, de lo general a lo concreto.
  - *La semana:* cada día abre o no y, si abre, en uno o más tramos (horario partido).
    Abrir un día le pone el horario del primero que ya abre, y hay un atajo para copiar un
    día a todos los que abren. Guardar sustituye la semana entera.
  - *Días distintos:* las fechas por delante que no siguen la semana. O se cierra (un día
    o un periodo: vacaciones, inventario) o un día abre con otro horario (la víspera de
    fiesta, el domingo de campaña). Si un día con horario propio cae dentro de un cierre,
    manda el cierre y se dice. «Hoy» es el de la sede, no el de la tablet.
  - *Feriados:* los del país, de este año y del siguiente; el centro decide si abre cada
    uno con el horario de su día de la semana. Si en esa fecha ya manda un cierre o un
    horario propio, se enseña qué manda y no hay interruptor.

  Cambiar cuándo abre el centro no cancela citas: después de cada cambio se dice cuántas
  han quedado fuera. Un cambio sin fechas (la semana, un turno) mira las dos próximas
  semanas; uno con fechas (un cierre, un día especial, una ausencia, un bloqueo) mira sus
  propios días, que suelen caer más lejos (`affectedAppointmentsBetween`, que pide la
  revisión al servidor por tramos de 60 días). El armazón recarga la agenda. Las horas
  y las fechas se eligen con los selectores del sistema, que van detrás de un puerto
  (`timePickerProvider`, `datePickerProvider`) como la cámara y el PDF; `SlotsEditor` es
  el editor de tramos que comparten la semana y los días con horario propio.
- **Caja y métodos de pago.** Cada método tiene sus flechas para subirlo o bajarlo: la caja
  los ofrece en ese orden, y se guardan todos de una vez (`orderPaymentMethods`). Los
  métodos de pago del país se encienden y se apagan al
  momento, y el último encendido no se puede apagar: el centro ha de poder cobrar. Al
  cambiarlos, el armazón pone al día la Caja y la ficha de la clienta, que los tenían
  leídos. Cada método, menos el efectivo, dice su **comisión** («Comisión 3,99 % + S/ 0.30
  por cobro» o «Sin comisión»): lo que el proveedor del centro se queda de cada cobro.
  «Cambiar» abre ahí mismo sus dos campos, el porcentaje (de 0 a 30) y el fijo por cobro,
  con un ejemplo que se calcula mientras se escribe («De un cobro de S/ 100.00 te llegan
  S/ 96.01.»); vacíos, el método queda sin comisión (`changePaymentMethodFee`,
  `MethodFee`). Vale para lo que se cobre desde entonces, y la clienta paga lo mismo. Las
  reglas se guardan juntas con su botón, que solo se enciende si algo ha
  cambiado y vale: hasta qué descuento aplica recepción sola, qué pasa con el adelanto
  si la clienta cancela tarde o no viene, y si el saldo a favor caduca. Debajo, la
  **impresora de tickets**, con su propio botón: sin impresora, o con rollo de 58 u 80 mm,
  su dirección en la red (solo la dirección, sin puerto) y si el ticket sale solo al
  cobrar (`updateTicketPrinter`, `removeTicketPrinter`). «Imprimir una prueba» imprime un
  ticket de muestra (`getSampleTicket`) con lo escrito, sin guardarlo, y dice si no ha
  salido; desde una tablet hace falta la dirección. Ver «La impresora de tickets», en la
  Caja.

### Importar fichas

«Importar fichas» (Seguridad y datos) trae de una vez las fichas que el centro ya tiene en
un Excel o un CSV. La plantilla se guarda con el «Guardar como» de la tablet; el archivo se
elige con el selector del sistema (`filePickerProvider`, canal nativo `pickFile` de
`MainActivity`), también desde Drive o desde lo descargado del correo. Antes de crear nada se
enseña cómo se ha leído: las filas que no valen con su motivo, las que parecen repetidas y
las que se importan. Las repetidas se importan todas o ninguna. Lo que no vale se corrige en
el archivo, no en la tablet: subido otra vez, las que ya están no se repiten. El paso
«Importar fichas» de la puesta en marcha lleva aquí.

### Informes y accesos a fichas clínicas

- **Informes** («Cómo va el centro»): ventas, profesionales, agenda, clientela,
  cumplimiento y caja. El periodo es un **día**, una **semana** o un **mes**, y con las
  flechas se va al anterior y se vuelve (así se llega a la semana pasada o a marzo); o unas
  **fechas** sueltas, con su «Desde» y su «Hasta». El de hoy se mira hasta hoy: lo que
  queda aún no ha pasado, y por eso no tiene «siguiente» (`ReportPeriod`: `of`, `range`,
  `earlier`, `later`, `ago`). Con qué se compara lo decide el servidor según la clase de
  periodo, que la app le dice (`ReportSpan`): un día con el mismo día de la semana
  anterior; una semana o un mes, o lo que va de ellos, con los mismos días de la anterior
  o del anterior; unas fechas, con las de la misma duración de justo antes. Arriba van las
  **cifras principales** (las señala el servidor, `headline`), grandes y con cuánto han
  cambiado, con una flecha y sin color: que suban las devoluciones no es bueno. Debajo,
  las demás en una lista con lo de ahora y lo de antes, y las tablas. Si no hay nada más
  que contar, se dice en una línea en vez de enseñar una pared de ceros. Las cifras, las
  tablas y sus títulos los da el servidor; la app solo los escribe según su unidad. Así
  llegan, sin nada propio en la app, las comisiones de los métodos de pago al informe de
  ventas: la cifra «Comisiones estimadas» y las columnas «Comisión estimada» y «Te llega»,
  solo si el centro tiene alguna.
  «Guardar en Excel» saca el mismo informe para el contador.
- **Accesos a fichas clínicas**: quién ha visto qué de la ficha de quién, y cuándo, del más
  reciente al más antiguo. Solo sale si el centro lleva ficha clínica.
- **Registro de actividad** (`ActivityPane`, `listActivity`): quién cambió qué en el centro,
  y cuándo, de lo más reciente a lo más antiguo, por tramos («Ver anteriores»). Es el
  registro de auditoría, que el servidor escribe solo. El servidor da el código de cada
  acción (`CASH_SESSION_CLOSED`) y la app lo dice con una frase sin persona ni género
  («Cierre de caja», `activityText`); una acción que la app aún no conozca sale con su
  código, para que no se pierda. Lo que hizo la plataforma desde su panel se dice así.
  Se puede ver todo, solo lo de hoy, o lo de los últimos 7 o 30 días (`ActivityPeriod`):
  al cambiar se empieza otra vez por lo más reciente.

## Modo clienta

`features/client_mode` es la tablet en manos de la clienta: tapa toda la app y solo le
presenta lo que le falta, con el progreso a la vista. Son **tres pantallas y una firma**,
y cada una sale solo si le queda algo de lo suyo:

1. **Sus datos y sus fotos**, en una pantalla y como decisiones separadas, ninguna
   marcada de antemano: acepta o no la política de privacidad que el centro tiene
   publicada, y autoriza o no las fotos de sus sesiones (las dos respuestas pesan lo mismo
   y las dos dejan el paso hecho). De cada texto se ve el principio y, si no cabe, «Leer
   entera» lo abre. Si no acepta la privacidad queda apuntado y se le pide que devuelva la
   tablet: el paso sigue pendiente para que recepción lo hable con ella o lo omita con su
   motivo, y lo demás, entonces, no se guarda.

   En la misma pantalla va **lo opcional** (`OptionalPermission`): recibir novedades y
   que se publique su imagen. Sale si el centro tiene publicado ese texto y ella nunca lo
   ha respondido, con el mismo sí o no sin marcar, y hay que elegir: decir que no también
   es una respuesta, queda guardada con la versión del texto y no se le vuelve a
   preguntar. No son un paso de la cita: se le preguntan la primera vez que tiene la
   tablet en la mano por otra cosa. A quien ya no le queda nada que hacer en la tablet
   (una clienta de siempre de una peluquería) no se le da solo para esto: en su ficha se
   ve «Sin responder» y recepción lo apunta de palabra.
2. **El cuestionario de salud**, sin firma ahí. Quien tiene uno vigente ve lo que respondió
   y confirma que nada ha cambiado, y eso se guarda al momento; quien no, o quien quiere
   cambiar algo, lo rellena entero, con lo que contó la última vez ya puesto. En los dos
   casos responde las preguntas propias de sus tratamientos de hoy.
3. **Revisa y firma.** La lista de lo que firma: el cuestionario, si lo ha rellenado
   entero, y el consentimiento de cada servicio que lo pide, ya relleno por el back con sus
   datos, el tratamiento, la fecha y la profesional. Cada cosa se abre para leerla entera;
   desde sus respuestas puede volver al cuestionario a cambiar alguna. Dos servicios con
   el mismo documento salen en una línea (se reconocen por su título) y al abrirla se lee
   el de cada uno. Firma **una vez**, con el lápiz o con el dedo.

La firma única es cosa de la app: la API sigue recibiendo cada documento con su firma, y
la app envía la misma imagen PNG con cada uno (`ClientModeController.sign`), así que en la
ficha siguen saliendo por separado, cada uno con su PDF. Por eso el cuestionario relleno
entero no se guarda hasta que firma: si devuelve la tablet antes, lo repite. Lo que no
pide firma se guarda al salir de su pantalla. Si al guardar varias cosas alguna falla, las
que entraron quedan apuntadas (`ClientModeState.saved`, `signedConsents`): al reintentar no
se repiten ni se dejan cambiar.

Lo que se abre para leer ocupa el sitio de la pantalla (`ClientReader`), no es una ventana
aparte: desaparece con el modo clienta.

- **Menores de edad:** que lo sea lo dice el back. Entonces lo primero es que su madre, su
  padre o su tutor diga quién es (nombre y documento, una sola vez); desde ahí va con cada
  respuesta, y al final firman las dos, cada recuadro con el nombre de quien firma.
- **Sin nada que firmar** no hay tercera pantalla: quien solo confirma su cuestionario o
  solo responde a lo de sus datos acaba ahí.

Con el teclado en pantalla el paso conserva su tamaño y se desliza (`FitOrScroll`, que
usa también el panel de la cita): lo que se escribe queda a la vista y nada se descuadra.
`FitOrScroll` deja siempre su contenido en el mismo sitio del árbol, quepa o no: si al
salir el teclado lo cambiara de sitio, Flutter lo crearía de nuevo y se perdería lo ya
respondido y el foco del campo que se acaba de tocar (pasaba, y solo se veía en el
dispositivo: en las pruebas el teclado ya estaba puesto antes de escribir).
Tocar un recuadro de firma recoge el teclado.

En el recuadro traza un solo contacto a la vez: un segundo dedo mientras se firma no
escribe, porque los dos acabarían en el mismo trazo. Y en cuanto se firma con el lápiz, lo
que no es el lápiz —la mano apoyada— deja de escribir, y lo que esa mano llevara trazado
se quita; «Borrar» lo deja otra vez para lápiz o dedo (`SignatureController`). La presión
del lápiz no se usa.

Dos reglas más que salieron de escribir en el emulador y valen para toda la app:

- Lo que se dice bajo un campo —el aviso de lo que falta o su ayuda— se lee entero: el
  tema común (`buildAppTheme`) le da hasta tres líneas. Sin eso, en un campo estrecho se
  cortaba en la primera («Escribe el precio: 120 o 120,…»). No se pone campo a campo.
- Teclear también es usar la tablet: `InactivityWatcher` reinicia su cuenta con cada toque
  y con cada cambio en el campo que tiene el cursor, así que unas notas largas no acaban
  en la pantalla del PIN a media frase. El teclado abierto, sin escribir, no cuenta.

Al acabar, o si la clienta devuelve la tablet antes, **la sesión queda bloqueada**: quien
la recoge entra con su PIN, y la agenda se pone al día en ese momento. También si el modo
clienta no llega a cargar y se vuelve a la agenda: la tablet ha podido cambiar de manos
mientras cargaba. Mientras la clienta
tiene la tablet no hay bloqueo por inactividad ni al apagarse la pantalla, porque leer
un consentimiento lleva su tiempo y desde el modo clienta no se llega a nada más de la
app.

## Panel de plataforma

`apps/backoffice` (paquete `embed_backoffice`): desde donde el equipo de la plataforma da
de alta los centros y lleva lo que la plataforma les ofrece. Es otra aplicación, web y de
escritorio, con su propio acceso y su propia API; de la app del personal solo comparte
`packages/embed_shared`.

**Hecho:**

- **Entrar.** Con la cuenta de la plataforma, en Keycloak (ventana emergente,
  Authorization Code con PKCE, cliente `embed-backoffice`). El panel no tiene contraseña
  propia y Keycloak la pide siempre. Con el token de Keycloak se abre la sesión del panel
  (`openSession`); ese token no se conserva, y el de acceso vive solo en memoria: al
  recargar la página hay que volver a entrar. Una cuenta que no es del equipo de la
  plataforma no entra, y se dice. Cuando el servidor dice que la sesión ha caducado se
  vuelve a la entrada.
- **Centros.** La lista, de la alta más reciente a la más antigua, con su estado, hasta
  cuándo (fin de la prueba, o hasta cuándo ha pagado) y quién lo lleva. Lo que vence en
  una semana o ya venció se dice y va en rojo; un centro suspendido o bloqueado no, que
  su estado ya lo dice. Se filtra por estado y se busca por nombre o por el correo de
  quien lo lleva; «Ver más» trae las altas más antiguas.
- **Nuevo centro.** A un lado, sobre la lista: nombre comercial, país (los que la
  plataforma tiene en uso, `listCountries`; con uno solo ya viene elegido), quién lo
  lleva con su correo y su teléfono, fin de la prueba (si no, la de siempre) y notas del
  panel. Si ese correo ya administra otro centro, no se crea y se dice.

- **Un centro por dentro.** Se abre tocando su fila; «Centros» vuelve a la lista como
  estaba. A la izquierda lo que se cambia y a la derecha lo que se consulta:
  - *Estado y fechas.* Qué puede hacer el centro, y hasta cuándo. «Fin de la prueba» (solo
    mientras está en prueba) y «Pagado hasta» se cambian cada una por su lado. Activar,
    suspender, bloquear o volver a prueba se confirma ahí mismo, diciendo qué va a poder
    hacer el centro; a prueba solo se vuelve si conserva cuándo acaba.
  - *Datos del centro.* Nombre comercial, a quién se llama (nombre, correo de contacto y
    teléfono) y las notas del panel, que se editan a un lado. Se guardan enteros
    (`updateCenter` sustituye todo): las fechas viajan siempre con ellos.
  - *Lo que ha puesto el centro.* Razón social, número fiscal, a qué se dedica (con el
    nombre de sus tipos, `listCenterTypes`) y quién emite sus comprobantes. Solo se lee.
  - *Uso.* Personas en el equipo, dispositivos vinculados, y citas y ventas del mes, con
    el dinero escrito como en el país del centro.
  - *Módulos.* Ficha clínica y fotos clínicas, cada uno con lo que incluye. Encender es
    inmediato; apagar se confirma, porque le quita al centro algo que usaba (lo guardado
    no se borra). Las fotos necesitan la ficha: encendidas sin ella se dice «Sin efecto
    mientras la ficha clínica esté apagada», y al apagar la ficha se avisa de que se
    quedan sin efecto. No se apagan solas: vuelven al encender la ficha. La facturación
    gestionada no se enseña mientras no exista.
  - *Quién entra a administrarlo.* Las personas que lo administran de verdad
    (`listCenterAdministrators`), con el correo con el que entran y cuándo lo hicieron por
    última vez, con ese correo o con su PIN; «Todavía no ha entrado» es la pista de que la
    invitación no llegó. La invitación solo se reenvía mientras no hayan entrado con su
    correo (`invitationPending`); a cualquiera se le cambia el correo (el mal escrito en el
    alta, o perdido), y entonces vuelve a quedar pendiente. Si era también el de contacto
    del centro, se ofrece cambiarlo a la vez.
  - *Eliminar centro.* Al final de la columna izquierda, sin llamar la atención, porque no
    se deshace. Se abre a un lado (`DeleteCenterPanel`) y enseña antes lo que tiene el
    centro y qué pasa con cada cuenta de acceso (`getCenterDeletion`): se elimina, o se
    conserva si con ella se entra también al panel. Si el centro nunca se ha llevado la
    copia de sus datos, se avisa. «Eliminar definitivamente» no se enciende hasta escribir
    el nombre del centro (`deleteCenter`). Al terminar vuelve a la lista y dice cuál se ha
    eliminado. Si falla a medias se dice que el centro ha quedado bloqueado y con sus
    datos, y se repite desde ahí mismo; si al repetir ya no existe, está hecho.

  Soporte ve lo mismo y cambia fechas y datos; el estado, los módulos, el acceso y eliminar
  el centro son cosa de superadmin, y a soporte no se le ofrecen.
- **Tipos de centro y vocabulario** (`features/offering`): lo que la plataforma ofrece a
  los centros para que elijan. Las dos pantallas son la misma lista
  (`OfferedListScreen`): en el orden en que se ofrece, con flechas para cambiarlo, y lo
  retirado apagado, que los centros que ya lo tienen lo conservan. Tocar una fila la abre
  a un lado; lo puede cambiar cualquiera del panel.
  - *Tipos de centro.* Nombre, los módulos que propone a los centros que lo eligen, y si
    se ofrece. Proponer fotos sin ficha no se impide (el centro puede recibir la ficha de
    otro de sus tipos), pero se avisa de que así no tienen efecto.
  - *Vocabulario.* La palabra con la que un centro llama a quien atiende: singular,
    plural y cómo concuerda. Se guardan en minúsculas. Según se escribe se ve cómo va a
    escribir la app con ella («el huésped · los huéspedes · un huésped · Nuevo huésped ·
    ningún huésped»), con las mismas formas que usa la app del personal.

  - *Catálogo base.* Los servicios típicos que se le proponen a un centro al empezar: uno
    por país y tipo de centro. La lista dice lo que tiene el de cada tipo, y el que no
    tiene ninguno («a un centro así no se le propone nada»); con más de un país se elige
    cuál. Tocar un tipo abre su catálogo para escribirlo: categorías y, dentro, servicios
    con sus minutos, con flechas para ordenar y ✕ para quitar. Nada llega al servidor
    hasta «Guardar», que lo sustituye entero (`saveBaseCatalog`); las filas en blanco no
    cuentan, y mientras falte un nombre o una duración, o haya algo repetido, no se guarda
    y se dice qué (`BaseCatalog.problem`). Al salir con cambios sin guardar se pregunta.
    El nombre con el que el servidor guarda cada catálogo no se pide: es el de su tipo.

  - *Textos base.* La biblioteca de documentos de la que parten los centros: lo que su
    clientela acepta, firma o responde. Salen por lo que son (política de privacidad,
    autorizaciones, consentimientos, cuestionarios), cada uno con su versión y cuándo se
    publicó. Tocar uno lo abre: se escribe sobre la versión publicada y «Publicar la
    versión N» lo confirma ahí mismo, porque avisa a los centros que lo copiaron y no hay
    borradores. Su nombre y si se ofrece se guardan aparte, sin versión nueva. «Nuevo
    texto» pide qué es, su nombre y lo que dice, y nace con su versión 1 publicada.

    Lo que dice un documento —un texto con campos que se rellenan solos, o una
    introducción y sus preguntas— y su editor son los mismos que en la app del personal:
    viven en `packages/embed_shared` (`templates/template_content.dart`, que es modelo en
    Dart puro y pueden importar los dominios, y `ui/templates/`: `TemplateContentEditor`,
    `QuestionsEditor`, `templatePreview`). Los textos los pone cada app con los suyos
    (`TemplateWords`).

  El código con el que el back guarda cada cosa no se pide: sale del nombre
  (`referenceCodeFor`) y nunca repite uno que ya exista, porque guardar con un código
  existente cambiaría eso otro en vez de crear lo nuevo. Mover algo un puesto guarda solo
  lo que cambia de sitio (`ordersFor`); si se queda a medias, se dice y sale la lista del
  servidor.

**Arrancar en local**, con el back y Keycloak como para la app del personal:

```bash
cd apps/backoffice
flutter pub get
flutter gen-l10n
flutter run -d chrome --web-port 3001
```

El puerto 3001 es el que el realm local admite como redirección del cliente
`embed-backoffice`. Entra el superadmin que crea el perfil `local` del back (ver
`dev/keycloak/README.md` en `embed-back`). Las direcciones se fijan al compilar con los
mismos `--dart-define` que la app del personal (`EMBED_IDENTITY_CLIENT_ID` vale por
defecto `embed-backoffice`).

**Tests:** `flutter analyze`, `flutter test` (pantallas con dobles, modelo y reglas de
capas) y `flutter test integration --concurrency=1` contra el back y el Keycloak locales.
La de integración no da de alta ningún centro —un centro no se puede borrar y quedaría en
el entorno—: del alta prueba los rechazos (país que no está en uso, correo que ya
administra otro centro) y comprueba que no han creado nada. Lo que le cambia al centro de
ejemplo (datos, estado, un módulo que tenga encendido) lo deja como estaba; no reenvía
ninguna invitación ni le cambia el correo a nadie: del acceso prueba la lista y los
rechazos. De los tipos de centro y del vocabulario no da de alta nada (no se puede
borrar): guarda lo que hay tal como está, prueba el rechazo por nombre repetido, y sube y
baja un puesto el último de cada lista. Del catálogo base guarda uno de los que hay tal
como está, y prueba los rechazos. De los textos base no publica ninguna versión ni da de
alta ninguno (una versión publicada avisa a los centros y no se puede retirar): prueba
los rechazos, que no publican nada.

- **Versión de la app** (`features/platform`, `AppVersionsScreen`): la versión mínima que
  se admite en la tablet y en la web. La ve todo el equipo; un superadmin la cambia, y
  antes de guardar se le dice lo que pasa («Las apps anteriores a la 1.4.0 dejarán de
  funcionar hasta que se actualicen») y tiene que decir que sí. Solo vale una versión de
  tres números. La prueba contra el back guarda la que ya hay, para no dejar sin
  trabajar a ninguna tablet.

- **Equipo del panel** (solo la ve un superadmin; soporte no tiene la sección): quién
  entra al panel, qué es (superadmin o soporte) y cuándo entró por última vez. «Añadir
  persona» pide nombre, correo y qué puede hacer (de entrada, soporte) y le envía el correo
  para fijar su contraseña; si el correo no sale, se dice y se reenvía desde la lista.
  A quien aún no ha entrado se le reenvía la invitación; a cualquiera menos a uno mismo se
  le quita el acceso (con confirmación) y se le devuelve. Modelo: `PanelMember`.

El panel usa las 28 operaciones de su contrato; la que no llamaba nadie
(`getCurrentUser`) se quitó del back. **Falta**, y el back tampoco lo tiene: el acceso del
soporte a un centro con autorización de su administrador. Sin resolver en el panel: la
sesión no sobrevive a recargar la página, y cambiar de sección con algo a medio escribir
lo pierde sin avisar.

## Pendiente

De la reserva:

- **Otra profesional u otro día cuando la hora se ocupa.** Se proponen horas del mismo día
  con las mismas profesionales; para lo demás se vuelve a todas las horas.
- **Formato del dinero** según la región del centro: hoy es fijo, el de Perú.

De la agenda:

- **Las fotos de la sesión, lado a lado**: en la pantalla de fotos se ven las ya guardadas
  de ese momento (`savedSessionPhotosProvider`), pero el antes y el después juntos solo
  están en la ficha.

De la caja:

- **La impresora de tickets, con la de verdad.** Está hecha y probada con una de mentira
  (`tool/fake_printer.py`) y con el «Guardar como PDF» del navegador; falta verla imprimir
  en papel: el corte, cómo queda el logo en blanco y negro y, en la web, el tamaño de papel
  del controlador de la impresora.
- **Lo que no hace la impresora**: abrir el cajón, imprimir el cierre de caja, avisar de
  que no hay papel e imprimir por Bluetooth.

De los ajustes:

- **De los equipos**: sus bloqueos solo se ven en Ajustes (los de los espacios ya salen en
  la agenda por espacio).
- **De los documentos**: en el editor, las llaves de los campos se ven tal cual.
- **El logo en las pantallas que ve la clienta** (el modo clienta): ya sale en el ticket y
  en los documentos que firma.

Del flujo de la cita y del modo clienta:

- **En la agenda de la semana**, lo que se apunta sin conexión no se ve hasta que se envía
  (en la del día, sí), y los bloqueos se llevan desde el día. La semana no tiene vista por
  espacio.
- **Varias sedes en un centro (cadenas).** Hoy todo trabaja con la sede principal. Falta
  elegir sede en cada tablet (ya queda vinculada a una), agenda y caja por sede, una
  profesional en dos sedes e informes por sede y del conjunto. Lleva antes su diseño y
  decidir el negocio: si una clienta reserva en cualquier sede, si los precios cambian por
  sede y si cada sede tiene su caja y su RUC. Ver el pendiente del back.
- **El modo clienta en la tablet de verdad.** Sus tres pantallas se han visto en la versión
  web y en el emulador de Android, con el teclado y la firma a dedo, también las de una
  menor con quien la acompaña (sus datos y las dos firmas); falta la tablet, con la firma
  a lápiz.
- **La cámara en la tablet de verdad.** Está probada en el emulador de Android, con su
  cámara simulada; falta verla en la Galaxy Tab (enfoque, giro y tamaño real de las fotos).
- **Retrasos en la rejilla.** «Mi día» ya dice lo que va con retraso (quien no llega,
  lo que se alarga; `MyService.delayAt`, con diez minutos de margen); la rejilla de la
  agenda sigue pintando la hora prevista de cada servicio, no la real.

Del acceso y generales:

1. **Desde dónde se instala la versión nueva de la app.** La app comprueba al abrirse si su
   versión sigue admitida y, si no, solo deja actualizar; la versión mínima ya se cambia
   desde el panel. Falta decidir de dónde se baja la nueva (tienda, enlace propio).
2. **Aspecto de la pantalla de Keycloak.** Es la de Keycloak por defecto; el tema se hace
   en Keycloak.
3. **Probar en la tablet real.** El acceso completo está probado en un emulador de Android
   17 con el tamaño de la tablet (identificación en Keycloak, vuelta a la app, vinculación,
   PIN y almacén cifrado). Falta la tablet: su tamaño de pantalla real y el S Pen.
4. **Orientación.** El manifiesto fija la app en horizontal, pero desde Android 16 el
   sistema lo ignora en pantallas grandes (ancho mínimo de 600 dp o más) para las apps que
   apuntan a la API 36 o superior. Por eso la app pide girar la tablet si está en
   vertical (`lib/app/landscape_only.dart`). Fijarla del todo es cosa del modo quiosco de
   la tablet, que va con la guía de instalación.

Sin empezar:

- **Del modo sin conexión**: guardar la agenda del día en la tablet para abrir la app sin
  red; y entrar con el PIN sin red: hoy, si la sesión se bloquea por inactividad mientras
  no hay conexión, no se puede volver a entrar hasta que vuelva, porque el PIN lo comprueba
  el servidor.
- **Del panel de plataforma** está hecho todo lo que su API ofrece; lo que queda lo dice
  [Panel de plataforma](#panel-de-plataforma).
- **Del registro de actividad**: ya se filtra por persona y dice el nombre de lo que se
  tocó cuando el cambio lo dejó apuntado; el resto del detalle de cada cambio (qué valía
  antes y después) el servidor lo guarda con claves internas y no lo da.
