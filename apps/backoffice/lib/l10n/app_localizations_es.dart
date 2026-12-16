// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Panel de plataforma';

  @override
  String get brand => 'EMBED · PLATAFORMA';

  @override
  String get cancel => 'Cancelar';

  @override
  String get retry => 'Reintentar';

  @override
  String get errorUnreachable =>
      'No hay conexión con el servidor. Comprueba la red y vuelve a intentarlo.';

  @override
  String get errorUnexpected => 'Algo no ha ido bien. Vuelve a intentarlo.';

  @override
  String get signInAbout =>
      'Para dar de alta centros y llevar lo que la plataforma les ofrece. Se entra con la cuenta de la plataforma.';

  @override
  String get signIn => 'Entrar';

  @override
  String get signingIn => 'Entrando…';

  @override
  String get signInIdentityFailed =>
      'No se ha completado la identificación. Vuelve a intentarlo.';

  @override
  String get signInNotPanelUser =>
      'Esa cuenta no es de nadie del equipo de la plataforma.';

  @override
  String get signInExpired => 'La sesión ha caducado. Vuelve a entrar.';

  @override
  String get signOut => 'Salir';

  @override
  String get roleSuperadmin => 'Superadmin';

  @override
  String get roleSupport => 'Soporte';

  @override
  String get sectionCenters => 'Centros';

  @override
  String get statusTrial => 'En prueba';

  @override
  String get statusActive => 'Activo';

  @override
  String get statusSuspended => 'Suspendido';

  @override
  String get statusBlocked => 'Bloqueado';

  @override
  String get centersSearch =>
      'Buscar por nombre o por el correo de quien lo lleva';

  @override
  String get centersAll => 'Todos';

  @override
  String get centersTrial => 'En prueba';

  @override
  String get centersActive => 'Activos';

  @override
  String get centersSuspended => 'Suspendidos';

  @override
  String get centersBlocked => 'Bloqueados';

  @override
  String get centersColumnCenter => 'Centro';

  @override
  String get centersColumnStatus => 'Estado';

  @override
  String get centersColumnUntil => 'Hasta cuándo';

  @override
  String get centersColumnOwner => 'Quién lo lleva';

  @override
  String centersOwner(String name, String email) {
    return '$name · $email';
  }

  @override
  String get centersMore => 'Ver más';

  @override
  String centersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count centros',
      one: '1 centro',
    );
    return '$_temp0';
  }

  @override
  String get centersNone => 'Todavía no hay ningún centro.';

  @override
  String get centersNoneFound => 'Ningún centro con eso.';

  @override
  String get centersLoadError => 'No se han podido cargar los centros.';

  @override
  String untilTrial(String day) {
    return 'En prueba hasta el $day';
  }

  @override
  String untilPaid(String day) {
    return 'Pagado hasta el $day';
  }

  @override
  String get untilTagTrialEnded => 'Prueba acabada';

  @override
  String get untilTagPaidOverdue => 'Pago vencido';

  @override
  String get untilTagToday => 'Vence hoy';

  @override
  String untilTagSoon(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Vence en $days días',
      one: 'Vence mañana',
    );
    return '$_temp0';
  }

  @override
  String get untilNoPayment => 'Sin fecha de pago';

  @override
  String get centerNew => 'Nuevo centro';

  @override
  String get centerNewAbout =>
      'Lo mínimo para que exista. La razón social, a qué se dedica y todo lo demás lo pone el propio centro en su puesta en marcha.';

  @override
  String get centerTradeName => 'Nombre comercial';

  @override
  String get centerCountry => 'PAÍS';

  @override
  String centerCountryOption(String name, String currency) {
    return '$name · $currency';
  }

  @override
  String get centerCountriesError => 'No se han podido cargar los países.';

  @override
  String get centerOwner => 'QUIÉN LO LLEVA';

  @override
  String get centerOwnerName => 'Nombre y apellidos';

  @override
  String get centerOwnerEmail => 'Correo';

  @override
  String get centerOwnerPhone => 'Teléfono, con prefijo (opcional)';

  @override
  String get centerOwnerHint =>
      'Será quien administre el centro. A ese correo le llega la invitación para poner su contraseña y entrar.';

  @override
  String get centerTrial => 'PRUEBA';

  @override
  String get centerTrialDefault => 'Los días de prueba de siempre';

  @override
  String centerTrialUntil(String day) {
    return 'Hasta el $day';
  }

  @override
  String get centerTrialEnds => 'Fin de la prueba';

  @override
  String get datePick => 'Poner una fecha';

  @override
  String get dateClear => 'Quitarla';

  @override
  String get centerNotes => 'Notas del panel (el centro no las ve)';

  @override
  String get centerCreate => 'Dar de alta';

  @override
  String get centerCreateError => 'No se ha podido dar de alta el centro.';

  @override
  String centerCreated(String email) {
    return 'Centro dado de alta. A $email le llega la invitación para entrar.';
  }

  @override
  String get centerEmailTaken =>
      'Ese correo ya es el de quien administra otro centro. Usa otro correo.';

  @override
  String get centerCountryUnknown =>
      'Ese país ya no está en uso en la plataforma.';

  @override
  String get centerForbidden => 'Eso solo lo puede hacer un superadmin.';

  @override
  String get centerInvalid =>
      'El servidor no acepta esos datos. Revisa el correo y el teléfono.';

  @override
  String get save => 'Guardar';

  @override
  String centerSummary(String country, String currency, String day) {
    return '$country · $currency · Alta el $day';
  }

  @override
  String get centerLoadError => 'No se ha podido cargar el centro.';

  @override
  String get centerStateTitle => 'ESTADO';

  @override
  String get centerStateFull => 'Puede hacer todo.';

  @override
  String get centerStateSuspended =>
      'Solo puede consultar: ve la agenda y las fichas, pero no crea citas, ventas ni cambios.';

  @override
  String get centerStateBlocked =>
      'No puede entrar: su equipo solo ve cómo contactar con soporte.';

  @override
  String get centerPaidUntil => 'Pagado hasta';

  @override
  String get centerNoDate => 'Sin fecha';

  @override
  String get dateChange => 'Cambiar';

  @override
  String get centerDateError => 'No se ha podido cambiar la fecha.';

  @override
  String get centerActivate => 'Activar';

  @override
  String get centerSuspend => 'Suspender';

  @override
  String get centerBlock => 'Bloquear';

  @override
  String get centerBackToTrial => 'Volver a prueba';

  @override
  String centerActivateAsk(String name) {
    return 'Activar $name';
  }

  @override
  String centerSuspendAsk(String name) {
    return 'Suspender $name';
  }

  @override
  String centerBlockAsk(String name) {
    return 'Bloquear $name';
  }

  @override
  String centerBackToTrialAsk(String name) {
    return 'Poner $name otra vez en prueba';
  }

  @override
  String get centerActivateAbout =>
      'Podrá hacer todo. La prueba deja de contar: desde ahora lo que se mira es hasta cuándo ha pagado.';

  @override
  String get centerSuspendAbout =>
      'Su equipo seguirá viendo la agenda y las fichas, pero no podrá crear citas, ventas ni cambios. Verá el aviso de cuenta suspendida.';

  @override
  String get centerBlockAbout =>
      'Nadie del centro podrá entrar: solo verán cómo contactar con soporte. Es para casos excepcionales; ante un impago, lo normal es suspender.';

  @override
  String centerBackToTrialAbout(String day) {
    return 'Podrá hacer todo, y vuelve a contar el fin de su prueba: $day.';
  }

  @override
  String get centerStateError => 'No se ha podido cambiar el estado.';

  @override
  String get centerStateSuperadminOnly =>
      'Cambiar el estado es cosa de superadmin.';

  @override
  String get centerDataTitle => 'DATOS DEL CENTRO';

  @override
  String get centerEdit => 'Editar';

  @override
  String get centerContactEmail => 'Correo de contacto';

  @override
  String get centerPhone => 'Teléfono';

  @override
  String get centerNotesLabel => 'Notas del panel';

  @override
  String get centerEditTitle => 'Datos del centro';

  @override
  String get centerEditOwnerHint =>
      'Es el contacto del centro. Con qué correo entra cada quien se cambia en «Quién entra a administrarlo».';

  @override
  String get centerSaveError => 'No se han podido guardar los datos.';

  @override
  String get centerBusinessTitle => 'LO QUE HA PUESTO EL CENTRO';

  @override
  String get centerLegalName => 'Razón social';

  @override
  String get centerTaxId => 'Nº fiscal';

  @override
  String get centerTypes => 'A qué se dedica';

  @override
  String get centerBilling => 'Comprobantes';

  @override
  String get centerNotNoted => 'Sin anotar';

  @override
  String get centerTypesError =>
      'No se han podido cargar los nombres de sus tipos.';

  @override
  String get centerNotSet => 'Todavía no lo ha puesto';

  @override
  String get centerBillingExternal =>
      'Los emite por su cuenta y anota el número';

  @override
  String get centerBillingManaged => 'Los emite la plataforma';

  @override
  String get centerBillingOwnProvider => 'Los emite su proveedor';

  @override
  String get centerUsage => 'USO';

  @override
  String centerUsageOf(String month) {
    return 'USO · $month';
  }

  @override
  String centerUsageStaff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'personas en el equipo',
      one: 'persona en el equipo',
    );
    return '$_temp0';
  }

  @override
  String centerUsageDevices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dispositivos vinculados',
      one: 'dispositivo vinculado',
    );
    return '$_temp0';
  }

  @override
  String centerUsageAppointments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'citas',
      one: 'cita',
    );
    return '$_temp0';
  }

  @override
  String centerUsageSales(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ventas · $amount',
      one: 'venta · $amount',
    );
    return '$_temp0';
  }

  @override
  String get centerUsageError => 'No se ha podido cargar el uso.';

  @override
  String get centerModulesTitle => 'MÓDULOS';

  @override
  String get moduleClinicalRecord => 'Ficha clínica';

  @override
  String get moduleClinicalPhotos => 'Fotos clínicas';

  @override
  String get moduleClinicalRecordAbout =>
      'Cuestionario de salud, alertas, pruebas de alergia y notas de sesión. Los consentimientos no dependen de él.';

  @override
  String get moduleClinicalPhotosAbout =>
      'Fotos de antes y después de cada servicio, y su autorización. Se guardan en la ficha clínica.';

  @override
  String get modulePhotosNeedRecord =>
      'Sin efecto mientras la ficha clínica esté apagada.';

  @override
  String get centerModuleOffPhotosToo =>
      'Las fotos clínicas se quedan sin efecto, porque se guardan en la ficha. Vuelven solas al encenderla.';

  @override
  String get centerTypePhotosNeedRecord =>
      'Las fotos clínicas no tienen efecto en un centro sin ficha clínica: propón también la ficha, salvo que la reciba de otro de sus tipos.';

  @override
  String centerModuleOffAsk(String module) {
    return 'Apagar «$module»';
  }

  @override
  String get centerModuleOffAbout =>
      'El centro dejará de verlo. Lo que ya tiene guardado no se borra: lo vuelve a ver si se enciende otra vez.';

  @override
  String get centerModuleOff => 'Apagar';

  @override
  String get centerModuleError => 'No se ha podido cambiar el módulo.';

  @override
  String get centerModulesSuperadminOnly =>
      'Encender o apagar módulos es cosa de superadmin.';

  @override
  String get centerAccessTitle => 'QUIÉN ENTRA A ADMINISTRARLO';

  @override
  String get centerAccessNever => 'Todavía no ha entrado';

  @override
  String centerAccessLast(String when) {
    return 'Entró por última vez el $when';
  }

  @override
  String get centerAccessDisabled => 'Desactivada';

  @override
  String get centerAccessInactive =>
      'Su ficha está desactivada en el centro: no puede entrar.';

  @override
  String get centerAccessReissue => 'Reenviar la invitación';

  @override
  String get centerAccessChange => 'Cambiar el correo';

  @override
  String get centerAccessNewEmail => 'Correo nuevo';

  @override
  String get centerAccessAlsoContact =>
      'Cambiar también el correo de contacto del centro';

  @override
  String get centerAccessChangeHint =>
      'Pasará a entrar con este correo, y ahí le llega la invitación para poner su contraseña.';

  @override
  String get centerAccessChangeSubmit => 'Cambiar y enviar la invitación';

  @override
  String centerAccessReissued(String email) {
    return 'Invitación enviada a $email.';
  }

  @override
  String centerAccessChanged(String email) {
    return 'Ahora entra con $email. Ahí le llega la invitación para poner su contraseña.';
  }

  @override
  String get centerAccessContactKept =>
      'El correo de contacto del centro no se ha podido cambiar. Cámbialo en «Datos del centro».';

  @override
  String get centerAccessGone => 'Esa persona ya no administra el centro.';

  @override
  String get centerAccessPendingEmail =>
      'Todavía no ha entrado con este correo';

  @override
  String get centerAccessAlreadyIn =>
      'Ya ha entrado con su correo: no hace falta invitarla. Si olvida la contraseña, la recupera desde el acceso.';

  @override
  String get centerAccessReissueError =>
      'No se ha podido enviar la invitación.';

  @override
  String get centerAccessChangeError => 'No se ha podido cambiar el correo.';

  @override
  String get centerAccessLoadError =>
      'No se ha podido cargar quién lo administra.';

  @override
  String get centerDelete => 'Eliminar centro';

  @override
  String centerDeleteAsk(String name) {
    return 'Eliminar $name';
  }

  @override
  String get centerDeleteAbout =>
      'Se borra todo lo suyo y no se puede deshacer: la agenda, los clientes con sus fichas, firmas y fotos, las ventas, el equipo y los archivos. Sus dispositivos vuelven a la pantalla de vincular.';

  @override
  String get centerDeleteHas => 'LO QUE TIENE';

  @override
  String centerDeleteClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'clientes',
      one: 'cliente',
    );
    return '$_temp0';
  }

  @override
  String centerDeleteSales(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ventas cobradas',
      one: 'venta cobrada',
    );
    return '$_temp0';
  }

  @override
  String centerDeleteSignedDocuments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'documentos firmados',
      one: 'documento firmado',
    );
    return '$_temp0';
  }

  @override
  String centerDeletePhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'fotos',
      one: 'foto',
    );
    return '$_temp0';
  }

  @override
  String get centerDeleteAccounts => 'CUENTAS CON LAS QUE ENTRAN';

  @override
  String get centerDeleteNoAccounts => 'Nadie entra con correo a este centro.';

  @override
  String get centerDeleteAccountRemoved => 'Se elimina';

  @override
  String get centerDeleteAccountKept =>
      'Se conserva: con ella se entra también al panel';

  @override
  String get centerDeleteNeverExported =>
      'Este centro nunca se ha llevado la copia de sus datos. Si la quiere, tiene que pedirla en su app, en Ajustes › Copia de los datos, antes de eliminarlo.';

  @override
  String centerDeleteExported(String day) {
    return 'Se llevó la copia de sus datos por última vez el $day.';
  }

  @override
  String get centerDeleteConfirmLabel => 'Escribe el nombre del centro';

  @override
  String get centerDeleteConfirm => 'Eliminar definitivamente';

  @override
  String get centerDeleting => 'Eliminando… puede tardar unos segundos.';

  @override
  String get centerDeleteError =>
      'No se ha podido eliminar. Si se ha quedado a medias, el centro está bloqueado y conserva sus datos: vuelve a intentarlo.';

  @override
  String get centerDeletePreviewError =>
      'No se ha podido cargar lo que tiene el centro.';

  @override
  String get centerDeleteNameMismatch => 'Ese no es el nombre del centro.';

  @override
  String centerDeleted(String name) {
    return '$name se ha eliminado, con todo lo suyo.';
  }

  @override
  String get centerGone => 'Ese centro ya no existe.';

  @override
  String get centerAccessSuperadminOnly =>
      'Reenviar la invitación o cambiar el correo es cosa de superadmin.';

  @override
  String get navOffered => 'LO QUE SE OFRECE A LOS CENTROS';

  @override
  String get sectionCenterTypes => 'Tipos de centro';

  @override
  String get sectionVocabulary => 'Vocabulario';

  @override
  String get offeredRetired => 'Retirado';

  @override
  String get offeredUp => 'Subir';

  @override
  String get offeredDown => 'Bajar';

  @override
  String get offeredSwitch => 'Se ofrece a los centros';

  @override
  String get offeredSwitchHint =>
      'Retirado deja de ofrecerse; los centros que ya lo tienen lo conservan.';

  @override
  String get offeredLoadError => 'No se ha podido cargar la lista.';

  @override
  String get offeredSaveError => 'No se ha podido guardar.';

  @override
  String get offeredMoveError => 'No se ha podido cambiar el orden.';

  @override
  String get offeredInvalid => 'El servidor no acepta esos datos.';

  @override
  String get centerTypesAbout =>
      'A qué se dedica un centro. Lo elige cada centro en sus ajustes, y de ahí salen los módulos que se le proponen y su catálogo base.';

  @override
  String get centerTypeNew => 'Nuevo tipo';

  @override
  String get centerTypeName => 'Nombre';

  @override
  String get centerTypesNone => 'Todavía no hay ningún tipo de centro.';

  @override
  String get centerTypeProposes => 'PROPONE A LOS CENTROS QUE LO ELIGEN';

  @override
  String get centerTypeProposesHint =>
      'El centro que elige este tipo los recibe encendidos, salvo que la plataforma ya se los haya encendido o apagado a mano. A los centros que ya lo eligieron no les cambia nada.';

  @override
  String get centerTypeProposesNone => 'No propone ningún módulo';

  @override
  String get centerTypeProposesRecord => 'Propone ficha clínica';

  @override
  String get centerTypeProposesPhotos => 'Propone fotos clínicas';

  @override
  String get centerTypeProposesBoth => 'Propone ficha clínica y fotos clínicas';

  @override
  String get centerTypeNameTaken => 'Ya hay un tipo de centro con ese nombre.';

  @override
  String get vocabularyAbout =>
      'Cómo llama cada centro a quien atiende. Lo elige en sus ajustes, y la app le escribe con esa palabra.';

  @override
  String get termNew => 'Nuevo término';

  @override
  String get termsNone => 'Todavía no hay ningún término.';

  @override
  String termRow(String singular, String plural) {
    return '$singular · $plural';
  }

  @override
  String get termSingular => 'Singular, en minúsculas';

  @override
  String get termPlural => 'Plural, en minúsculas';

  @override
  String get termAgreement => 'CÓMO CONCUERDA';

  @override
  String get termFeminine => 'la · una · nueva';

  @override
  String get termMasculine => 'el · un · nuevo';

  @override
  String get termPreview => 'ASÍ ESCRIBIRÁ LA APP';

  @override
  String get termTaken => 'Ya hay un término con ese singular.';

  @override
  String termThe(String gender, String term) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'f': 'la $term',
      'other': 'el $term',
    });
    return '$_temp0';
  }

  @override
  String termThePlural(String gender, String term) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'f': 'las $term',
      'other': 'los $term',
    });
    return '$_temp0';
  }

  @override
  String termA(String gender, String term) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'f': 'una $term',
      'other': 'un $term',
    });
    return '$_temp0';
  }

  @override
  String termNewOne(String gender, String term) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'f': 'Nueva $term',
      'other': 'Nuevo $term',
    });
    return '$_temp0';
  }

  @override
  String termNoOne(String gender, String term) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'f': 'ninguna $term',
      'other': 'ningún $term',
    });
    return '$_temp0';
  }

  @override
  String get sectionBaseCatalog => 'Catálogo base';

  @override
  String get baseCatalogAbout =>
      'Los servicios típicos que se le proponen a un centro al empezar, según a qué se dedica. Cada centro los copia y les pone su precio.';

  @override
  String baseCatalogServices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servicios',
      one: '1 servicio',
    );
    return '$_temp0';
  }

  @override
  String baseCatalogCategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorías',
      one: '1 categoría',
    );
    return '$_temp0';
  }

  @override
  String baseCatalogSummary(String services, String categories) {
    return '$services en $categories';
  }

  @override
  String get baseCatalogNone => 'Sin catálogo';

  @override
  String get baseCatalogNoneAbout => 'A un centro así no se le propone nada';

  @override
  String get baseCatalogInactive => 'No se ofrece';

  @override
  String get baseCatalogLoadError => 'No se ha podido cargar el catálogo base.';

  @override
  String get baseCatalogNoTypes =>
      'Todavía no hay ningún tipo de centro al que ponerle catálogo.';

  @override
  String baseCatalogEditorAbout(String country) {
    return '$country · Lo que se le propone a un centro de este tipo. Sin precios: los pone cada centro.';
  }

  @override
  String get baseCatalogOfferedHint =>
      'Si no, los centros dejan de verlo en su puesta en marcha. Lo que ya copiaron no cambia.';

  @override
  String get catalogCategory => 'Categoría';

  @override
  String get catalogService => 'Servicio';

  @override
  String get catalogMinutes => 'Minutos';

  @override
  String get catalogMin => 'min';

  @override
  String get catalogAddService => 'Añadir servicio';

  @override
  String get catalogAddCategory => 'Añadir categoría';

  @override
  String get catalogRemoveService => 'Quitar el servicio';

  @override
  String get catalogRemoveCategory => 'Quitar la categoría';

  @override
  String get catalogMissingName =>
      'Falta el nombre de un servicio o de una categoría.';

  @override
  String get catalogBadDuration =>
      'Cada servicio necesita su duración, de 1 a 1440 minutos.';

  @override
  String get catalogRepeatedService =>
      'Hay un servicio repetido en una categoría.';

  @override
  String get catalogRepeatedCategory =>
      'Hay dos categorías con el mismo nombre.';

  @override
  String get catalogUnsaved => 'Hay cambios sin guardar.';

  @override
  String get catalogKeepEditing => 'Seguir editando';

  @override
  String get catalogLeave => 'Salir sin guardar';

  @override
  String get sectionBaseTexts => 'Textos base';

  @override
  String get sectionAppVersion => 'Versión de la app';

  @override
  String get navApp => 'LA APP';

  @override
  String get sectionPanelTeam => 'Equipo del panel';

  @override
  String get navPanel => 'EL PANEL';

  @override
  String get panelTeamAbout =>
      'Quién entra a este panel. Superadmin lo puede todo; soporte da de alta centros y edita sus datos y lo que se les ofrece, pero no cambia su estado, sus módulos ni su acceso, ni la versión de la app, ni este equipo.';

  @override
  String get panelTeamCard => 'PERSONAS';

  @override
  String get panelTeamAdd => 'Añadir persona';

  @override
  String get panelTeamYou => 'Eres tú';

  @override
  String get panelTeamNoAccess => 'Sin acceso';

  @override
  String get panelTeamNever => 'Aún no ha entrado';

  @override
  String panelTeamLast(String when) {
    return 'Última vez: $when';
  }

  @override
  String get panelTeamReissue => 'Reenviar invitación';

  @override
  String get panelTeamRemove => 'Quitar acceso';

  @override
  String panelTeamRemoveConfirm(String name) {
    return '$name dejará de entrar al panel. Se le puede devolver el acceso cuando haga falta.';
  }

  @override
  String get panelTeamRemoveYes => 'Sí, quitar acceso';

  @override
  String panelTeamRemoved(String name) {
    return '$name ya no entra al panel.';
  }

  @override
  String get panelTeamRestore => 'Devolver acceso';

  @override
  String panelTeamRestored(String name) {
    return '$name vuelve a entrar al panel.';
  }

  @override
  String panelTeamInvited(String email) {
    return 'Invitación enviada a $email.';
  }

  @override
  String panelTeamInvitedNotSent(String email) {
    return '$email ya tiene acceso, pero el correo de invitación no ha salido. Reenvíasela desde aquí.';
  }

  @override
  String get panelTeamLoadError => 'No se ha podido cargar el equipo.';

  @override
  String get panelTeamSaveError =>
      'No se ha podido guardar. Vuelve a intentarlo.';

  @override
  String get panelTeamEmailTaken => 'Ya hay alguien del equipo con ese correo.';

  @override
  String get panelTeamNotPending =>
      'Ya ha entrado alguna vez: si ha olvidado la contraseña, la recupera desde la pantalla de acceso.';

  @override
  String get panelTeamSelf =>
      'Nadie se quita el acceso a sí mismo: tiene que hacerlo otro superadmin.';

  @override
  String get panelTeamGone => 'Esa persona ya no está en el equipo.';

  @override
  String get panelTeamForbidden =>
      'Solo un superadmin lleva el equipo del panel.';

  @override
  String get panelTeamInvalid => 'Revisa el nombre y el correo.';

  @override
  String get panelTeamNew => 'Nueva persona';

  @override
  String get panelTeamNewAbout =>
      'Recibirá un correo para fijar su contraseña y entrar al panel.';

  @override
  String get panelTeamName => 'Nombre y apellidos';

  @override
  String get panelTeamEmail => 'Correo con el que entra';

  @override
  String get panelTeamRole => 'QUÉ PUEDE HACER';

  @override
  String get panelTeamRoleSupportHint =>
      'Da de alta centros y edita sus datos y lo que se les ofrece. No cambia su estado, sus módulos ni su acceso, ni la versión de la app, ni este equipo.';

  @override
  String get panelTeamRoleSuperadminHint =>
      'Lo puede todo, también dar y quitar el acceso a este panel.';

  @override
  String get panelTeamInvite => 'Dar acceso';

  @override
  String get appVersionAbout =>
      'La versión mínima que la plataforma admite. Una app por debajo de la suya no deja hacer nada hasta que se actualiza.';

  @override
  String get appVersionTablet => 'APP DE LA TABLET';

  @override
  String get appVersionWeb => 'VERSIÓN WEB';

  @override
  String appVersionCurrent(String version) {
    return 'Se admite desde la $version.';
  }

  @override
  String get appVersionMinimum => 'Versión mínima';

  @override
  String get appVersionChange => 'Cambiar la versión mínima';

  @override
  String get appVersionInvalid =>
      'Escríbela con tres números separados por puntos: 1.4.0.';

  @override
  String appVersionConfirm(String version) {
    return 'Las apps anteriores a la $version dejarán de funcionar hasta que se actualicen. Asegúrate de que esa versión ya se puede instalar.';
  }

  @override
  String appVersionConfirmYes(String version) {
    return 'Sí, exigir la $version';
  }

  @override
  String get appVersionSupport => 'Solo un superadmin puede cambiarla.';

  @override
  String get appVersionSaveError => 'No se ha podido cambiar la versión.';

  @override
  String get appVersionLoadError =>
      'No se ha podido cargar la versión de la app.';

  @override
  String get baseTextsAbout =>
      'Los documentos de los que parte un centro: lo que su clientela acepta, firma o responde. Cada centro copia los que quiere y los hace suyos.';

  @override
  String get baseTextNew => 'Nuevo texto';

  @override
  String get baseTextsNone => 'Todavía no hay ningún texto base.';

  @override
  String get baseTextsLoadError => 'No se han podido cargar los textos base.';

  @override
  String baseTextVersion(int number, String day) {
    return 'Versión $number · $day';
  }

  @override
  String baseTextVersionQuestions(int count, int number, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Versión $number · $day · $count preguntas',
      one: 'Versión $number · $day · 1 pregunta',
    );
    return '$_temp0';
  }

  @override
  String baseTextSummary(String kind, String country, int number, String day) {
    return '$kind · $country · Versión $number, publicada el $day';
  }

  @override
  String get baseTextKindCard => 'QUÉ ES';

  @override
  String get baseTextName => 'Nombre';

  @override
  String get baseTextContentCard => 'LO QUE DICE';

  @override
  String get baseTextPreview => 'ASÍ SE LEERÁ';

  @override
  String baseTextPublishHint(int number) {
    return 'Publicar deja esta como la versión $number. Las anteriores no cambian.';
  }

  @override
  String get baseTextUndo => 'Deshacer';

  @override
  String baseTextPublish(int number) {
    return 'Publicar la versión $number';
  }

  @override
  String baseTextPublishAsk(int number, String name) {
    return 'Publicar la versión $number de «$name»';
  }

  @override
  String get baseTextPublishAbout =>
      'Los centros que lo copiaron reciben el aviso y cada uno decide si adopta la nueva. Lo que ya ha firmado su clientela no cambia. Aquí no hay borradores: lo que se publica, se publica.';

  @override
  String get baseTextPublishConfirm => 'Publicar';

  @override
  String baseTextPublished(int number) {
    return 'Versión $number publicada.';
  }

  @override
  String get baseTextCreate => 'Crear y publicar la versión 1';

  @override
  String get baseTextUseCard => 'NOMBRE Y USO';

  @override
  String get baseTextOfferedHint =>
      'Retirado deja de ofrecerse; las copias que los centros ya tienen no cambian.';

  @override
  String get baseTextSaved => 'Guardado.';

  @override
  String get baseTextNameTaken =>
      'Ya hay otro texto de esa clase con ese nombre en ese país.';

  @override
  String get baseTextPublishError => 'No se ha podido publicar.';

  @override
  String get baseTextUnsaved => 'Hay cambios sin publicar ni guardar.';

  @override
  String get templatePrivacyPolicy => 'Política de privacidad';

  @override
  String get templatePhotoAuthorization => 'Fotos clínicas';

  @override
  String get templateMarketingConsent => 'Comunicaciones comerciales';

  @override
  String get templatePhotoPublicity => 'Fotos en publicidad';

  @override
  String get templateConsent => 'Consentimiento';

  @override
  String get templateHealthQuestionnaire => 'Cuestionario de salud';

  @override
  String get templateTreatmentQuestions => 'Preguntas de un tratamiento';

  @override
  String get templateFieldClientName => 'Nombre completo';

  @override
  String get templateFieldClientDocument => 'Documento';

  @override
  String get templateFieldServiceName => 'Servicio';

  @override
  String get templateFieldDate => 'Fecha';

  @override
  String get templateFieldProfessionalName => 'Profesional';

  @override
  String get templateFieldProfessionalLicense => 'N.º de colegiatura';

  @override
  String get templateFieldCenterName => 'Nombre del centro';

  @override
  String get answerYesNo => 'Sí o no';

  @override
  String get answerChoice => 'Elegir una opción';

  @override
  String get answerText => 'Texto libre';

  @override
  String get answerYes => 'Sí';

  @override
  String get answerNo => 'No';

  @override
  String answerChoiceOf(String options) {
    return 'Elegir una opción: $options';
  }

  @override
  String get questionRequiredShort => 'Obligatoria';

  @override
  String questionAlertSummary(String answers) {
    return 'Avisa si responde: $answers';
  }

  @override
  String get questionFlawText => 'Le falta el texto.';

  @override
  String get questionFlawOptions =>
      'Necesita al menos dos opciones, escritas y distintas.';

  @override
  String questionLabel(int number) {
    return 'Pregunta $number';
  }

  @override
  String get questionRequired => 'Hay que responderla para seguir';

  @override
  String get questionAlertHint => 'Avisa en su ficha si responde:';

  @override
  String get questionAdd => 'Añadir una pregunta';

  @override
  String get questionUnwritten => 'Pregunta sin escribir';

  @override
  String get questionChange => 'Cambiar';

  @override
  String get questionRemove => 'Quitar';

  @override
  String get questionDone => 'Listo';

  @override
  String get questionAddOption => 'Añadir opción';

  @override
  String questionOption(int number) {
    return 'Opción $number';
  }

  @override
  String get documentBody => 'Texto';

  @override
  String get documentIntro => 'Introducción (opcional)';

  @override
  String get documentFieldsHint =>
      'Se rellenan solos al enseñarlo. Toca uno para ponerlo donde está el cursor:';
}
