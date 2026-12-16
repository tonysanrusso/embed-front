import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('es')];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'Panel de plataforma'**
  String get appTitle;

  /// No description provided for @brand.
  ///
  /// In es, this message translates to:
  /// **'EMBED · PLATAFORMA'**
  String get brand;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @errorUnreachable.
  ///
  /// In es, this message translates to:
  /// **'No hay conexión con el servidor. Comprueba la red y vuelve a intentarlo.'**
  String get errorUnreachable;

  /// No description provided for @errorUnexpected.
  ///
  /// In es, this message translates to:
  /// **'Algo no ha ido bien. Vuelve a intentarlo.'**
  String get errorUnexpected;

  /// No description provided for @signInAbout.
  ///
  /// In es, this message translates to:
  /// **'Para dar de alta centros y llevar lo que la plataforma les ofrece. Se entra con la cuenta de la plataforma.'**
  String get signInAbout;

  /// No description provided for @signIn.
  ///
  /// In es, this message translates to:
  /// **'Entrar'**
  String get signIn;

  /// No description provided for @signingIn.
  ///
  /// In es, this message translates to:
  /// **'Entrando…'**
  String get signingIn;

  /// No description provided for @signInIdentityFailed.
  ///
  /// In es, this message translates to:
  /// **'No se ha completado la identificación. Vuelve a intentarlo.'**
  String get signInIdentityFailed;

  /// No description provided for @signInNotPanelUser.
  ///
  /// In es, this message translates to:
  /// **'Esa cuenta no es de nadie del equipo de la plataforma.'**
  String get signInNotPanelUser;

  /// No description provided for @signInExpired.
  ///
  /// In es, this message translates to:
  /// **'La sesión ha caducado. Vuelve a entrar.'**
  String get signInExpired;

  /// No description provided for @signOut.
  ///
  /// In es, this message translates to:
  /// **'Salir'**
  String get signOut;

  /// No description provided for @roleSuperadmin.
  ///
  /// In es, this message translates to:
  /// **'Superadmin'**
  String get roleSuperadmin;

  /// No description provided for @roleSupport.
  ///
  /// In es, this message translates to:
  /// **'Soporte'**
  String get roleSupport;

  /// No description provided for @sectionCenters.
  ///
  /// In es, this message translates to:
  /// **'Centros'**
  String get sectionCenters;

  /// No description provided for @statusTrial.
  ///
  /// In es, this message translates to:
  /// **'En prueba'**
  String get statusTrial;

  /// No description provided for @statusActive.
  ///
  /// In es, this message translates to:
  /// **'Activo'**
  String get statusActive;

  /// No description provided for @statusSuspended.
  ///
  /// In es, this message translates to:
  /// **'Suspendido'**
  String get statusSuspended;

  /// No description provided for @statusBlocked.
  ///
  /// In es, this message translates to:
  /// **'Bloqueado'**
  String get statusBlocked;

  /// No description provided for @centersSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre o por el correo de quien lo lleva'**
  String get centersSearch;

  /// No description provided for @centersAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get centersAll;

  /// No description provided for @centersTrial.
  ///
  /// In es, this message translates to:
  /// **'En prueba'**
  String get centersTrial;

  /// No description provided for @centersActive.
  ///
  /// In es, this message translates to:
  /// **'Activos'**
  String get centersActive;

  /// No description provided for @centersSuspended.
  ///
  /// In es, this message translates to:
  /// **'Suspendidos'**
  String get centersSuspended;

  /// No description provided for @centersBlocked.
  ///
  /// In es, this message translates to:
  /// **'Bloqueados'**
  String get centersBlocked;

  /// No description provided for @centersColumnCenter.
  ///
  /// In es, this message translates to:
  /// **'Centro'**
  String get centersColumnCenter;

  /// No description provided for @centersColumnStatus.
  ///
  /// In es, this message translates to:
  /// **'Estado'**
  String get centersColumnStatus;

  /// No description provided for @centersColumnUntil.
  ///
  /// In es, this message translates to:
  /// **'Hasta cuándo'**
  String get centersColumnUntil;

  /// No description provided for @centersColumnOwner.
  ///
  /// In es, this message translates to:
  /// **'Quién lo lleva'**
  String get centersColumnOwner;

  /// No description provided for @centersOwner.
  ///
  /// In es, this message translates to:
  /// **'{name} · {email}'**
  String centersOwner(String name, String email);

  /// No description provided for @centersMore.
  ///
  /// In es, this message translates to:
  /// **'Ver más'**
  String get centersMore;

  /// No description provided for @centersCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{1 centro} other{{count} centros}}'**
  String centersCount(int count);

  /// No description provided for @centersNone.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay ningún centro.'**
  String get centersNone;

  /// No description provided for @centersNoneFound.
  ///
  /// In es, this message translates to:
  /// **'Ningún centro con eso.'**
  String get centersNoneFound;

  /// No description provided for @centersLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se han podido cargar los centros.'**
  String get centersLoadError;

  /// No description provided for @untilTrial.
  ///
  /// In es, this message translates to:
  /// **'En prueba hasta el {day}'**
  String untilTrial(String day);

  /// No description provided for @untilPaid.
  ///
  /// In es, this message translates to:
  /// **'Pagado hasta el {day}'**
  String untilPaid(String day);

  /// No description provided for @untilTagTrialEnded.
  ///
  /// In es, this message translates to:
  /// **'Prueba acabada'**
  String get untilTagTrialEnded;

  /// No description provided for @untilTagPaidOverdue.
  ///
  /// In es, this message translates to:
  /// **'Pago vencido'**
  String get untilTagPaidOverdue;

  /// No description provided for @untilTagToday.
  ///
  /// In es, this message translates to:
  /// **'Vence hoy'**
  String get untilTagToday;

  /// No description provided for @untilTagSoon.
  ///
  /// In es, this message translates to:
  /// **'{days, plural, one{Vence mañana} other{Vence en {days} días}}'**
  String untilTagSoon(int days);

  /// No description provided for @untilNoPayment.
  ///
  /// In es, this message translates to:
  /// **'Sin fecha de pago'**
  String get untilNoPayment;

  /// No description provided for @centerNew.
  ///
  /// In es, this message translates to:
  /// **'Nuevo centro'**
  String get centerNew;

  /// No description provided for @centerNewAbout.
  ///
  /// In es, this message translates to:
  /// **'Lo mínimo para que exista. La razón social, a qué se dedica y todo lo demás lo pone el propio centro en su puesta en marcha.'**
  String get centerNewAbout;

  /// No description provided for @centerTradeName.
  ///
  /// In es, this message translates to:
  /// **'Nombre comercial'**
  String get centerTradeName;

  /// No description provided for @centerCountry.
  ///
  /// In es, this message translates to:
  /// **'PAÍS'**
  String get centerCountry;

  /// No description provided for @centerCountryOption.
  ///
  /// In es, this message translates to:
  /// **'{name} · {currency}'**
  String centerCountryOption(String name, String currency);

  /// No description provided for @centerCountriesError.
  ///
  /// In es, this message translates to:
  /// **'No se han podido cargar los países.'**
  String get centerCountriesError;

  /// No description provided for @centerOwner.
  ///
  /// In es, this message translates to:
  /// **'QUIÉN LO LLEVA'**
  String get centerOwner;

  /// No description provided for @centerOwnerName.
  ///
  /// In es, this message translates to:
  /// **'Nombre y apellidos'**
  String get centerOwnerName;

  /// No description provided for @centerOwnerEmail.
  ///
  /// In es, this message translates to:
  /// **'Correo'**
  String get centerOwnerEmail;

  /// No description provided for @centerOwnerPhone.
  ///
  /// In es, this message translates to:
  /// **'Teléfono, con prefijo (opcional)'**
  String get centerOwnerPhone;

  /// No description provided for @centerOwnerHint.
  ///
  /// In es, this message translates to:
  /// **'Será quien administre el centro. A ese correo le llega la invitación para poner su contraseña y entrar.'**
  String get centerOwnerHint;

  /// No description provided for @centerTrial.
  ///
  /// In es, this message translates to:
  /// **'PRUEBA'**
  String get centerTrial;

  /// No description provided for @centerTrialDefault.
  ///
  /// In es, this message translates to:
  /// **'Los días de prueba de siempre'**
  String get centerTrialDefault;

  /// No description provided for @centerTrialUntil.
  ///
  /// In es, this message translates to:
  /// **'Hasta el {day}'**
  String centerTrialUntil(String day);

  /// No description provided for @centerTrialEnds.
  ///
  /// In es, this message translates to:
  /// **'Fin de la prueba'**
  String get centerTrialEnds;

  /// No description provided for @datePick.
  ///
  /// In es, this message translates to:
  /// **'Poner una fecha'**
  String get datePick;

  /// No description provided for @dateClear.
  ///
  /// In es, this message translates to:
  /// **'Quitarla'**
  String get dateClear;

  /// No description provided for @centerNotes.
  ///
  /// In es, this message translates to:
  /// **'Notas del panel (el centro no las ve)'**
  String get centerNotes;

  /// No description provided for @centerCreate.
  ///
  /// In es, this message translates to:
  /// **'Dar de alta'**
  String get centerCreate;

  /// No description provided for @centerCreateError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido dar de alta el centro.'**
  String get centerCreateError;

  /// No description provided for @centerCreated.
  ///
  /// In es, this message translates to:
  /// **'Centro dado de alta. A {email} le llega la invitación para entrar.'**
  String centerCreated(String email);

  /// No description provided for @centerEmailTaken.
  ///
  /// In es, this message translates to:
  /// **'Ese correo ya es el de quien administra otro centro. Usa otro correo.'**
  String get centerEmailTaken;

  /// No description provided for @centerCountryUnknown.
  ///
  /// In es, this message translates to:
  /// **'Ese país ya no está en uso en la plataforma.'**
  String get centerCountryUnknown;

  /// No description provided for @centerForbidden.
  ///
  /// In es, this message translates to:
  /// **'Eso solo lo puede hacer un superadmin.'**
  String get centerForbidden;

  /// No description provided for @centerInvalid.
  ///
  /// In es, this message translates to:
  /// **'El servidor no acepta esos datos. Revisa el correo y el teléfono.'**
  String get centerInvalid;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @centerSummary.
  ///
  /// In es, this message translates to:
  /// **'{country} · {currency} · Alta el {day}'**
  String centerSummary(String country, String currency, String day);

  /// No description provided for @centerLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cargar el centro.'**
  String get centerLoadError;

  /// No description provided for @centerStateTitle.
  ///
  /// In es, this message translates to:
  /// **'ESTADO'**
  String get centerStateTitle;

  /// No description provided for @centerStateFull.
  ///
  /// In es, this message translates to:
  /// **'Puede hacer todo.'**
  String get centerStateFull;

  /// No description provided for @centerStateSuspended.
  ///
  /// In es, this message translates to:
  /// **'Solo puede consultar: ve la agenda y las fichas, pero no crea citas, ventas ni cambios.'**
  String get centerStateSuspended;

  /// No description provided for @centerStateBlocked.
  ///
  /// In es, this message translates to:
  /// **'No puede entrar: su equipo solo ve cómo contactar con soporte.'**
  String get centerStateBlocked;

  /// No description provided for @centerPaidUntil.
  ///
  /// In es, this message translates to:
  /// **'Pagado hasta'**
  String get centerPaidUntil;

  /// No description provided for @centerNoDate.
  ///
  /// In es, this message translates to:
  /// **'Sin fecha'**
  String get centerNoDate;

  /// No description provided for @dateChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get dateChange;

  /// No description provided for @centerDateError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cambiar la fecha.'**
  String get centerDateError;

  /// No description provided for @centerActivate.
  ///
  /// In es, this message translates to:
  /// **'Activar'**
  String get centerActivate;

  /// No description provided for @centerSuspend.
  ///
  /// In es, this message translates to:
  /// **'Suspender'**
  String get centerSuspend;

  /// No description provided for @centerBlock.
  ///
  /// In es, this message translates to:
  /// **'Bloquear'**
  String get centerBlock;

  /// No description provided for @centerBackToTrial.
  ///
  /// In es, this message translates to:
  /// **'Volver a prueba'**
  String get centerBackToTrial;

  /// No description provided for @centerActivateAsk.
  ///
  /// In es, this message translates to:
  /// **'Activar {name}'**
  String centerActivateAsk(String name);

  /// No description provided for @centerSuspendAsk.
  ///
  /// In es, this message translates to:
  /// **'Suspender {name}'**
  String centerSuspendAsk(String name);

  /// No description provided for @centerBlockAsk.
  ///
  /// In es, this message translates to:
  /// **'Bloquear {name}'**
  String centerBlockAsk(String name);

  /// No description provided for @centerBackToTrialAsk.
  ///
  /// In es, this message translates to:
  /// **'Poner {name} otra vez en prueba'**
  String centerBackToTrialAsk(String name);

  /// No description provided for @centerActivateAbout.
  ///
  /// In es, this message translates to:
  /// **'Podrá hacer todo. La prueba deja de contar: desde ahora lo que se mira es hasta cuándo ha pagado.'**
  String get centerActivateAbout;

  /// No description provided for @centerSuspendAbout.
  ///
  /// In es, this message translates to:
  /// **'Su equipo seguirá viendo la agenda y las fichas, pero no podrá crear citas, ventas ni cambios. Verá el aviso de cuenta suspendida.'**
  String get centerSuspendAbout;

  /// No description provided for @centerBlockAbout.
  ///
  /// In es, this message translates to:
  /// **'Nadie del centro podrá entrar: solo verán cómo contactar con soporte. Es para casos excepcionales; ante un impago, lo normal es suspender.'**
  String get centerBlockAbout;

  /// No description provided for @centerBackToTrialAbout.
  ///
  /// In es, this message translates to:
  /// **'Podrá hacer todo, y vuelve a contar el fin de su prueba: {day}.'**
  String centerBackToTrialAbout(String day);

  /// No description provided for @centerStateError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cambiar el estado.'**
  String get centerStateError;

  /// No description provided for @centerStateSuperadminOnly.
  ///
  /// In es, this message translates to:
  /// **'Cambiar el estado es cosa de superadmin.'**
  String get centerStateSuperadminOnly;

  /// No description provided for @centerDataTitle.
  ///
  /// In es, this message translates to:
  /// **'DATOS DEL CENTRO'**
  String get centerDataTitle;

  /// No description provided for @centerEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get centerEdit;

  /// No description provided for @centerContactEmail.
  ///
  /// In es, this message translates to:
  /// **'Correo de contacto'**
  String get centerContactEmail;

  /// No description provided for @centerPhone.
  ///
  /// In es, this message translates to:
  /// **'Teléfono'**
  String get centerPhone;

  /// No description provided for @centerNotesLabel.
  ///
  /// In es, this message translates to:
  /// **'Notas del panel'**
  String get centerNotesLabel;

  /// No description provided for @centerEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Datos del centro'**
  String get centerEditTitle;

  /// No description provided for @centerEditOwnerHint.
  ///
  /// In es, this message translates to:
  /// **'Es el contacto del centro. Con qué correo entra cada quien se cambia en «Quién entra a administrarlo».'**
  String get centerEditOwnerHint;

  /// No description provided for @centerSaveError.
  ///
  /// In es, this message translates to:
  /// **'No se han podido guardar los datos.'**
  String get centerSaveError;

  /// No description provided for @centerBusinessTitle.
  ///
  /// In es, this message translates to:
  /// **'LO QUE HA PUESTO EL CENTRO'**
  String get centerBusinessTitle;

  /// No description provided for @centerLegalName.
  ///
  /// In es, this message translates to:
  /// **'Razón social'**
  String get centerLegalName;

  /// No description provided for @centerTaxId.
  ///
  /// In es, this message translates to:
  /// **'Nº fiscal'**
  String get centerTaxId;

  /// No description provided for @centerTypes.
  ///
  /// In es, this message translates to:
  /// **'A qué se dedica'**
  String get centerTypes;

  /// No description provided for @centerBilling.
  ///
  /// In es, this message translates to:
  /// **'Comprobantes'**
  String get centerBilling;

  /// No description provided for @centerNotNoted.
  ///
  /// In es, this message translates to:
  /// **'Sin anotar'**
  String get centerNotNoted;

  /// No description provided for @centerTypesError.
  ///
  /// In es, this message translates to:
  /// **'No se han podido cargar los nombres de sus tipos.'**
  String get centerTypesError;

  /// No description provided for @centerNotSet.
  ///
  /// In es, this message translates to:
  /// **'Todavía no lo ha puesto'**
  String get centerNotSet;

  /// No description provided for @centerBillingExternal.
  ///
  /// In es, this message translates to:
  /// **'Los emite por su cuenta y anota el número'**
  String get centerBillingExternal;

  /// No description provided for @centerBillingManaged.
  ///
  /// In es, this message translates to:
  /// **'Los emite la plataforma'**
  String get centerBillingManaged;

  /// No description provided for @centerBillingOwnProvider.
  ///
  /// In es, this message translates to:
  /// **'Los emite su proveedor'**
  String get centerBillingOwnProvider;

  /// No description provided for @centerUsage.
  ///
  /// In es, this message translates to:
  /// **'USO'**
  String get centerUsage;

  /// No description provided for @centerUsageOf.
  ///
  /// In es, this message translates to:
  /// **'USO · {month}'**
  String centerUsageOf(String month);

  /// No description provided for @centerUsageStaff.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{persona en el equipo} other{personas en el equipo}}'**
  String centerUsageStaff(int count);

  /// No description provided for @centerUsageDevices.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{dispositivo vinculado} other{dispositivos vinculados}}'**
  String centerUsageDevices(int count);

  /// No description provided for @centerUsageAppointments.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{cita} other{citas}}'**
  String centerUsageAppointments(int count);

  /// No description provided for @centerUsageSales.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{venta · {amount}} other{ventas · {amount}}}'**
  String centerUsageSales(int count, String amount);

  /// No description provided for @centerUsageError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cargar el uso.'**
  String get centerUsageError;

  /// No description provided for @centerModulesTitle.
  ///
  /// In es, this message translates to:
  /// **'MÓDULOS'**
  String get centerModulesTitle;

  /// No description provided for @moduleClinicalRecord.
  ///
  /// In es, this message translates to:
  /// **'Ficha clínica'**
  String get moduleClinicalRecord;

  /// No description provided for @moduleClinicalPhotos.
  ///
  /// In es, this message translates to:
  /// **'Fotos clínicas'**
  String get moduleClinicalPhotos;

  /// No description provided for @moduleClinicalRecordAbout.
  ///
  /// In es, this message translates to:
  /// **'Cuestionario de salud, alertas, pruebas de alergia y notas de sesión. Los consentimientos no dependen de él.'**
  String get moduleClinicalRecordAbout;

  /// No description provided for @moduleClinicalPhotosAbout.
  ///
  /// In es, this message translates to:
  /// **'Fotos de antes y después de cada servicio, y su autorización. Se guardan en la ficha clínica.'**
  String get moduleClinicalPhotosAbout;

  /// No description provided for @modulePhotosNeedRecord.
  ///
  /// In es, this message translates to:
  /// **'Sin efecto mientras la ficha clínica esté apagada.'**
  String get modulePhotosNeedRecord;

  /// No description provided for @centerModuleOffPhotosToo.
  ///
  /// In es, this message translates to:
  /// **'Las fotos clínicas se quedan sin efecto, porque se guardan en la ficha. Vuelven solas al encenderla.'**
  String get centerModuleOffPhotosToo;

  /// No description provided for @centerTypePhotosNeedRecord.
  ///
  /// In es, this message translates to:
  /// **'Las fotos clínicas no tienen efecto en un centro sin ficha clínica: propón también la ficha, salvo que la reciba de otro de sus tipos.'**
  String get centerTypePhotosNeedRecord;

  /// No description provided for @centerModuleOffAsk.
  ///
  /// In es, this message translates to:
  /// **'Apagar «{module}»'**
  String centerModuleOffAsk(String module);

  /// No description provided for @centerModuleOffAbout.
  ///
  /// In es, this message translates to:
  /// **'El centro dejará de verlo. Lo que ya tiene guardado no se borra: lo vuelve a ver si se enciende otra vez.'**
  String get centerModuleOffAbout;

  /// No description provided for @centerModuleOff.
  ///
  /// In es, this message translates to:
  /// **'Apagar'**
  String get centerModuleOff;

  /// No description provided for @centerModuleError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cambiar el módulo.'**
  String get centerModuleError;

  /// No description provided for @centerModulesSuperadminOnly.
  ///
  /// In es, this message translates to:
  /// **'Encender o apagar módulos es cosa de superadmin.'**
  String get centerModulesSuperadminOnly;

  /// No description provided for @centerAccessTitle.
  ///
  /// In es, this message translates to:
  /// **'QUIÉN ENTRA A ADMINISTRARLO'**
  String get centerAccessTitle;

  /// No description provided for @centerAccessNever.
  ///
  /// In es, this message translates to:
  /// **'Todavía no ha entrado'**
  String get centerAccessNever;

  /// No description provided for @centerAccessLast.
  ///
  /// In es, this message translates to:
  /// **'Entró por última vez el {when}'**
  String centerAccessLast(String when);

  /// No description provided for @centerAccessDisabled.
  ///
  /// In es, this message translates to:
  /// **'Desactivada'**
  String get centerAccessDisabled;

  /// No description provided for @centerAccessInactive.
  ///
  /// In es, this message translates to:
  /// **'Su ficha está desactivada en el centro: no puede entrar.'**
  String get centerAccessInactive;

  /// No description provided for @centerAccessReissue.
  ///
  /// In es, this message translates to:
  /// **'Reenviar la invitación'**
  String get centerAccessReissue;

  /// No description provided for @centerAccessChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar el correo'**
  String get centerAccessChange;

  /// No description provided for @centerAccessNewEmail.
  ///
  /// In es, this message translates to:
  /// **'Correo nuevo'**
  String get centerAccessNewEmail;

  /// No description provided for @centerAccessAlsoContact.
  ///
  /// In es, this message translates to:
  /// **'Cambiar también el correo de contacto del centro'**
  String get centerAccessAlsoContact;

  /// No description provided for @centerAccessChangeHint.
  ///
  /// In es, this message translates to:
  /// **'Pasará a entrar con este correo, y ahí le llega la invitación para poner su contraseña.'**
  String get centerAccessChangeHint;

  /// No description provided for @centerAccessChangeSubmit.
  ///
  /// In es, this message translates to:
  /// **'Cambiar y enviar la invitación'**
  String get centerAccessChangeSubmit;

  /// No description provided for @centerAccessReissued.
  ///
  /// In es, this message translates to:
  /// **'Invitación enviada a {email}.'**
  String centerAccessReissued(String email);

  /// No description provided for @centerAccessChanged.
  ///
  /// In es, this message translates to:
  /// **'Ahora entra con {email}. Ahí le llega la invitación para poner su contraseña.'**
  String centerAccessChanged(String email);

  /// No description provided for @centerAccessContactKept.
  ///
  /// In es, this message translates to:
  /// **'El correo de contacto del centro no se ha podido cambiar. Cámbialo en «Datos del centro».'**
  String get centerAccessContactKept;

  /// No description provided for @centerAccessGone.
  ///
  /// In es, this message translates to:
  /// **'Esa persona ya no administra el centro.'**
  String get centerAccessGone;

  /// No description provided for @centerAccessPendingEmail.
  ///
  /// In es, this message translates to:
  /// **'Todavía no ha entrado con este correo'**
  String get centerAccessPendingEmail;

  /// No description provided for @centerAccessAlreadyIn.
  ///
  /// In es, this message translates to:
  /// **'Ya ha entrado con su correo: no hace falta invitarla. Si olvida la contraseña, la recupera desde el acceso.'**
  String get centerAccessAlreadyIn;

  /// No description provided for @centerAccessReissueError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido enviar la invitación.'**
  String get centerAccessReissueError;

  /// No description provided for @centerAccessChangeError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cambiar el correo.'**
  String get centerAccessChangeError;

  /// No description provided for @centerAccessLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cargar quién lo administra.'**
  String get centerAccessLoadError;

  /// No description provided for @centerDelete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar centro'**
  String get centerDelete;

  /// No description provided for @centerDeleteAsk.
  ///
  /// In es, this message translates to:
  /// **'Eliminar {name}'**
  String centerDeleteAsk(String name);

  /// No description provided for @centerDeleteAbout.
  ///
  /// In es, this message translates to:
  /// **'Se borra todo lo suyo y no se puede deshacer: la agenda, los clientes con sus fichas, firmas y fotos, las ventas, el equipo y los archivos. Sus dispositivos vuelven a la pantalla de vincular.'**
  String get centerDeleteAbout;

  /// No description provided for @centerDeleteHas.
  ///
  /// In es, this message translates to:
  /// **'LO QUE TIENE'**
  String get centerDeleteHas;

  /// No description provided for @centerDeleteClients.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{cliente} other{clientes}}'**
  String centerDeleteClients(int count);

  /// No description provided for @centerDeleteSales.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{venta cobrada} other{ventas cobradas}}'**
  String centerDeleteSales(int count);

  /// No description provided for @centerDeleteSignedDocuments.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{documento firmado} other{documentos firmados}}'**
  String centerDeleteSignedDocuments(int count);

  /// No description provided for @centerDeletePhotos.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{foto} other{fotos}}'**
  String centerDeletePhotos(int count);

  /// No description provided for @centerDeleteAccounts.
  ///
  /// In es, this message translates to:
  /// **'CUENTAS CON LAS QUE ENTRAN'**
  String get centerDeleteAccounts;

  /// No description provided for @centerDeleteNoAccounts.
  ///
  /// In es, this message translates to:
  /// **'Nadie entra con correo a este centro.'**
  String get centerDeleteNoAccounts;

  /// No description provided for @centerDeleteAccountRemoved.
  ///
  /// In es, this message translates to:
  /// **'Se elimina'**
  String get centerDeleteAccountRemoved;

  /// No description provided for @centerDeleteAccountKept.
  ///
  /// In es, this message translates to:
  /// **'Se conserva: con ella se entra también al panel'**
  String get centerDeleteAccountKept;

  /// No description provided for @centerDeleteNeverExported.
  ///
  /// In es, this message translates to:
  /// **'Este centro nunca se ha llevado la copia de sus datos. Si la quiere, tiene que pedirla en su app, en Ajustes › Copia de los datos, antes de eliminarlo.'**
  String get centerDeleteNeverExported;

  /// No description provided for @centerDeleteExported.
  ///
  /// In es, this message translates to:
  /// **'Se llevó la copia de sus datos por última vez el {day}.'**
  String centerDeleteExported(String day);

  /// No description provided for @centerDeleteConfirmLabel.
  ///
  /// In es, this message translates to:
  /// **'Escribe el nombre del centro'**
  String get centerDeleteConfirmLabel;

  /// No description provided for @centerDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'Eliminar definitivamente'**
  String get centerDeleteConfirm;

  /// No description provided for @centerDeleting.
  ///
  /// In es, this message translates to:
  /// **'Eliminando… puede tardar unos segundos.'**
  String get centerDeleting;

  /// No description provided for @centerDeleteError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido eliminar. Si se ha quedado a medias, el centro está bloqueado y conserva sus datos: vuelve a intentarlo.'**
  String get centerDeleteError;

  /// No description provided for @centerDeletePreviewError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cargar lo que tiene el centro.'**
  String get centerDeletePreviewError;

  /// No description provided for @centerDeleteNameMismatch.
  ///
  /// In es, this message translates to:
  /// **'Ese no es el nombre del centro.'**
  String get centerDeleteNameMismatch;

  /// No description provided for @centerDeleted.
  ///
  /// In es, this message translates to:
  /// **'{name} se ha eliminado, con todo lo suyo.'**
  String centerDeleted(String name);

  /// No description provided for @centerGone.
  ///
  /// In es, this message translates to:
  /// **'Ese centro ya no existe.'**
  String get centerGone;

  /// No description provided for @centerAccessSuperadminOnly.
  ///
  /// In es, this message translates to:
  /// **'Reenviar la invitación o cambiar el correo es cosa de superadmin.'**
  String get centerAccessSuperadminOnly;

  /// No description provided for @navOffered.
  ///
  /// In es, this message translates to:
  /// **'LO QUE SE OFRECE A LOS CENTROS'**
  String get navOffered;

  /// No description provided for @sectionCenterTypes.
  ///
  /// In es, this message translates to:
  /// **'Tipos de centro'**
  String get sectionCenterTypes;

  /// No description provided for @sectionVocabulary.
  ///
  /// In es, this message translates to:
  /// **'Vocabulario'**
  String get sectionVocabulary;

  /// No description provided for @offeredRetired.
  ///
  /// In es, this message translates to:
  /// **'Retirado'**
  String get offeredRetired;

  /// No description provided for @offeredUp.
  ///
  /// In es, this message translates to:
  /// **'Subir'**
  String get offeredUp;

  /// No description provided for @offeredDown.
  ///
  /// In es, this message translates to:
  /// **'Bajar'**
  String get offeredDown;

  /// No description provided for @offeredSwitch.
  ///
  /// In es, this message translates to:
  /// **'Se ofrece a los centros'**
  String get offeredSwitch;

  /// No description provided for @offeredSwitchHint.
  ///
  /// In es, this message translates to:
  /// **'Retirado deja de ofrecerse; los centros que ya lo tienen lo conservan.'**
  String get offeredSwitchHint;

  /// No description provided for @offeredLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cargar la lista.'**
  String get offeredLoadError;

  /// No description provided for @offeredSaveError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido guardar.'**
  String get offeredSaveError;

  /// No description provided for @offeredMoveError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cambiar el orden.'**
  String get offeredMoveError;

  /// No description provided for @offeredInvalid.
  ///
  /// In es, this message translates to:
  /// **'El servidor no acepta esos datos.'**
  String get offeredInvalid;

  /// No description provided for @centerTypesAbout.
  ///
  /// In es, this message translates to:
  /// **'A qué se dedica un centro. Lo elige cada centro en sus ajustes, y de ahí salen los módulos que se le proponen y su catálogo base.'**
  String get centerTypesAbout;

  /// No description provided for @centerTypeNew.
  ///
  /// In es, this message translates to:
  /// **'Nuevo tipo'**
  String get centerTypeNew;

  /// No description provided for @centerTypeName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get centerTypeName;

  /// No description provided for @centerTypesNone.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay ningún tipo de centro.'**
  String get centerTypesNone;

  /// No description provided for @centerTypeProposes.
  ///
  /// In es, this message translates to:
  /// **'PROPONE A LOS CENTROS QUE LO ELIGEN'**
  String get centerTypeProposes;

  /// No description provided for @centerTypeProposesHint.
  ///
  /// In es, this message translates to:
  /// **'El centro que elige este tipo los recibe encendidos, salvo que la plataforma ya se los haya encendido o apagado a mano. A los centros que ya lo eligieron no les cambia nada.'**
  String get centerTypeProposesHint;

  /// No description provided for @centerTypeProposesNone.
  ///
  /// In es, this message translates to:
  /// **'No propone ningún módulo'**
  String get centerTypeProposesNone;

  /// No description provided for @centerTypeProposesRecord.
  ///
  /// In es, this message translates to:
  /// **'Propone ficha clínica'**
  String get centerTypeProposesRecord;

  /// No description provided for @centerTypeProposesPhotos.
  ///
  /// In es, this message translates to:
  /// **'Propone fotos clínicas'**
  String get centerTypeProposesPhotos;

  /// No description provided for @centerTypeProposesBoth.
  ///
  /// In es, this message translates to:
  /// **'Propone ficha clínica y fotos clínicas'**
  String get centerTypeProposesBoth;

  /// No description provided for @centerTypeNameTaken.
  ///
  /// In es, this message translates to:
  /// **'Ya hay un tipo de centro con ese nombre.'**
  String get centerTypeNameTaken;

  /// No description provided for @vocabularyAbout.
  ///
  /// In es, this message translates to:
  /// **'Cómo llama cada centro a quien atiende. Lo elige en sus ajustes, y la app le escribe con esa palabra.'**
  String get vocabularyAbout;

  /// No description provided for @termNew.
  ///
  /// In es, this message translates to:
  /// **'Nuevo término'**
  String get termNew;

  /// No description provided for @termsNone.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay ningún término.'**
  String get termsNone;

  /// No description provided for @termRow.
  ///
  /// In es, this message translates to:
  /// **'{singular} · {plural}'**
  String termRow(String singular, String plural);

  /// No description provided for @termSingular.
  ///
  /// In es, this message translates to:
  /// **'Singular, en minúsculas'**
  String get termSingular;

  /// No description provided for @termPlural.
  ///
  /// In es, this message translates to:
  /// **'Plural, en minúsculas'**
  String get termPlural;

  /// No description provided for @termAgreement.
  ///
  /// In es, this message translates to:
  /// **'CÓMO CONCUERDA'**
  String get termAgreement;

  /// No description provided for @termFeminine.
  ///
  /// In es, this message translates to:
  /// **'la · una · nueva'**
  String get termFeminine;

  /// No description provided for @termMasculine.
  ///
  /// In es, this message translates to:
  /// **'el · un · nuevo'**
  String get termMasculine;

  /// No description provided for @termPreview.
  ///
  /// In es, this message translates to:
  /// **'ASÍ ESCRIBIRÁ LA APP'**
  String get termPreview;

  /// No description provided for @termTaken.
  ///
  /// In es, this message translates to:
  /// **'Ya hay un término con ese singular.'**
  String get termTaken;

  /// No description provided for @termThe.
  ///
  /// In es, this message translates to:
  /// **'{gender, select, f{la {term}} other{el {term}}}'**
  String termThe(String gender, String term);

  /// No description provided for @termThePlural.
  ///
  /// In es, this message translates to:
  /// **'{gender, select, f{las {term}} other{los {term}}}'**
  String termThePlural(String gender, String term);

  /// No description provided for @termA.
  ///
  /// In es, this message translates to:
  /// **'{gender, select, f{una {term}} other{un {term}}}'**
  String termA(String gender, String term);

  /// No description provided for @termNewOne.
  ///
  /// In es, this message translates to:
  /// **'{gender, select, f{Nueva {term}} other{Nuevo {term}}}'**
  String termNewOne(String gender, String term);

  /// No description provided for @termNoOne.
  ///
  /// In es, this message translates to:
  /// **'{gender, select, f{ninguna {term}} other{ningún {term}}}'**
  String termNoOne(String gender, String term);

  /// No description provided for @sectionBaseCatalog.
  ///
  /// In es, this message translates to:
  /// **'Catálogo base'**
  String get sectionBaseCatalog;

  /// No description provided for @baseCatalogAbout.
  ///
  /// In es, this message translates to:
  /// **'Los servicios típicos que se le proponen a un centro al empezar, según a qué se dedica. Cada centro los copia y les pone su precio.'**
  String get baseCatalogAbout;

  /// No description provided for @baseCatalogServices.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{1 servicio} other{{count} servicios}}'**
  String baseCatalogServices(int count);

  /// No description provided for @baseCatalogCategories.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{1 categoría} other{{count} categorías}}'**
  String baseCatalogCategories(int count);

  /// No description provided for @baseCatalogSummary.
  ///
  /// In es, this message translates to:
  /// **'{services} en {categories}'**
  String baseCatalogSummary(String services, String categories);

  /// No description provided for @baseCatalogNone.
  ///
  /// In es, this message translates to:
  /// **'Sin catálogo'**
  String get baseCatalogNone;

  /// No description provided for @baseCatalogNoneAbout.
  ///
  /// In es, this message translates to:
  /// **'A un centro así no se le propone nada'**
  String get baseCatalogNoneAbout;

  /// No description provided for @baseCatalogInactive.
  ///
  /// In es, this message translates to:
  /// **'No se ofrece'**
  String get baseCatalogInactive;

  /// No description provided for @baseCatalogLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cargar el catálogo base.'**
  String get baseCatalogLoadError;

  /// No description provided for @baseCatalogNoTypes.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay ningún tipo de centro al que ponerle catálogo.'**
  String get baseCatalogNoTypes;

  /// No description provided for @baseCatalogEditorAbout.
  ///
  /// In es, this message translates to:
  /// **'{country} · Lo que se le propone a un centro de este tipo. Sin precios: los pone cada centro.'**
  String baseCatalogEditorAbout(String country);

  /// No description provided for @baseCatalogOfferedHint.
  ///
  /// In es, this message translates to:
  /// **'Si no, los centros dejan de verlo en su puesta en marcha. Lo que ya copiaron no cambia.'**
  String get baseCatalogOfferedHint;

  /// No description provided for @catalogCategory.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get catalogCategory;

  /// No description provided for @catalogService.
  ///
  /// In es, this message translates to:
  /// **'Servicio'**
  String get catalogService;

  /// No description provided for @catalogMinutes.
  ///
  /// In es, this message translates to:
  /// **'Minutos'**
  String get catalogMinutes;

  /// No description provided for @catalogMin.
  ///
  /// In es, this message translates to:
  /// **'min'**
  String get catalogMin;

  /// No description provided for @catalogAddService.
  ///
  /// In es, this message translates to:
  /// **'Añadir servicio'**
  String get catalogAddService;

  /// No description provided for @catalogAddCategory.
  ///
  /// In es, this message translates to:
  /// **'Añadir categoría'**
  String get catalogAddCategory;

  /// No description provided for @catalogRemoveService.
  ///
  /// In es, this message translates to:
  /// **'Quitar el servicio'**
  String get catalogRemoveService;

  /// No description provided for @catalogRemoveCategory.
  ///
  /// In es, this message translates to:
  /// **'Quitar la categoría'**
  String get catalogRemoveCategory;

  /// No description provided for @catalogMissingName.
  ///
  /// In es, this message translates to:
  /// **'Falta el nombre de un servicio o de una categoría.'**
  String get catalogMissingName;

  /// No description provided for @catalogBadDuration.
  ///
  /// In es, this message translates to:
  /// **'Cada servicio necesita su duración, de 1 a 1440 minutos.'**
  String get catalogBadDuration;

  /// No description provided for @catalogRepeatedService.
  ///
  /// In es, this message translates to:
  /// **'Hay un servicio repetido en una categoría.'**
  String get catalogRepeatedService;

  /// No description provided for @catalogRepeatedCategory.
  ///
  /// In es, this message translates to:
  /// **'Hay dos categorías con el mismo nombre.'**
  String get catalogRepeatedCategory;

  /// No description provided for @catalogUnsaved.
  ///
  /// In es, this message translates to:
  /// **'Hay cambios sin guardar.'**
  String get catalogUnsaved;

  /// No description provided for @catalogKeepEditing.
  ///
  /// In es, this message translates to:
  /// **'Seguir editando'**
  String get catalogKeepEditing;

  /// No description provided for @catalogLeave.
  ///
  /// In es, this message translates to:
  /// **'Salir sin guardar'**
  String get catalogLeave;

  /// No description provided for @sectionBaseTexts.
  ///
  /// In es, this message translates to:
  /// **'Textos base'**
  String get sectionBaseTexts;

  /// No description provided for @sectionAppVersion.
  ///
  /// In es, this message translates to:
  /// **'Versión de la app'**
  String get sectionAppVersion;

  /// No description provided for @navApp.
  ///
  /// In es, this message translates to:
  /// **'LA APP'**
  String get navApp;

  /// No description provided for @sectionPanelTeam.
  ///
  /// In es, this message translates to:
  /// **'Equipo del panel'**
  String get sectionPanelTeam;

  /// No description provided for @navPanel.
  ///
  /// In es, this message translates to:
  /// **'EL PANEL'**
  String get navPanel;

  /// No description provided for @panelTeamAbout.
  ///
  /// In es, this message translates to:
  /// **'Quién entra a este panel. Superadmin lo puede todo; soporte da de alta centros y edita sus datos y lo que se les ofrece, pero no cambia su estado, sus módulos ni su acceso, ni la versión de la app, ni este equipo.'**
  String get panelTeamAbout;

  /// No description provided for @panelTeamCard.
  ///
  /// In es, this message translates to:
  /// **'PERSONAS'**
  String get panelTeamCard;

  /// No description provided for @panelTeamAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir persona'**
  String get panelTeamAdd;

  /// No description provided for @panelTeamYou.
  ///
  /// In es, this message translates to:
  /// **'Eres tú'**
  String get panelTeamYou;

  /// No description provided for @panelTeamNoAccess.
  ///
  /// In es, this message translates to:
  /// **'Sin acceso'**
  String get panelTeamNoAccess;

  /// No description provided for @panelTeamNever.
  ///
  /// In es, this message translates to:
  /// **'Aún no ha entrado'**
  String get panelTeamNever;

  /// No description provided for @panelTeamLast.
  ///
  /// In es, this message translates to:
  /// **'Última vez: {when}'**
  String panelTeamLast(String when);

  /// No description provided for @panelTeamReissue.
  ///
  /// In es, this message translates to:
  /// **'Reenviar invitación'**
  String get panelTeamReissue;

  /// No description provided for @panelTeamRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar acceso'**
  String get panelTeamRemove;

  /// No description provided for @panelTeamRemoveConfirm.
  ///
  /// In es, this message translates to:
  /// **'{name} dejará de entrar al panel. Se le puede devolver el acceso cuando haga falta.'**
  String panelTeamRemoveConfirm(String name);

  /// No description provided for @panelTeamRemoveYes.
  ///
  /// In es, this message translates to:
  /// **'Sí, quitar acceso'**
  String get panelTeamRemoveYes;

  /// No description provided for @panelTeamRemoved.
  ///
  /// In es, this message translates to:
  /// **'{name} ya no entra al panel.'**
  String panelTeamRemoved(String name);

  /// No description provided for @panelTeamRestore.
  ///
  /// In es, this message translates to:
  /// **'Devolver acceso'**
  String get panelTeamRestore;

  /// No description provided for @panelTeamRestored.
  ///
  /// In es, this message translates to:
  /// **'{name} vuelve a entrar al panel.'**
  String panelTeamRestored(String name);

  /// No description provided for @panelTeamInvited.
  ///
  /// In es, this message translates to:
  /// **'Invitación enviada a {email}.'**
  String panelTeamInvited(String email);

  /// No description provided for @panelTeamInvitedNotSent.
  ///
  /// In es, this message translates to:
  /// **'{email} ya tiene acceso, pero el correo de invitación no ha salido. Reenvíasela desde aquí.'**
  String panelTeamInvitedNotSent(String email);

  /// No description provided for @panelTeamLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cargar el equipo.'**
  String get panelTeamLoadError;

  /// No description provided for @panelTeamSaveError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido guardar. Vuelve a intentarlo.'**
  String get panelTeamSaveError;

  /// No description provided for @panelTeamEmailTaken.
  ///
  /// In es, this message translates to:
  /// **'Ya hay alguien del equipo con ese correo.'**
  String get panelTeamEmailTaken;

  /// No description provided for @panelTeamNotPending.
  ///
  /// In es, this message translates to:
  /// **'Ya ha entrado alguna vez: si ha olvidado la contraseña, la recupera desde la pantalla de acceso.'**
  String get panelTeamNotPending;

  /// No description provided for @panelTeamSelf.
  ///
  /// In es, this message translates to:
  /// **'Nadie se quita el acceso a sí mismo: tiene que hacerlo otro superadmin.'**
  String get panelTeamSelf;

  /// No description provided for @panelTeamGone.
  ///
  /// In es, this message translates to:
  /// **'Esa persona ya no está en el equipo.'**
  String get panelTeamGone;

  /// No description provided for @panelTeamForbidden.
  ///
  /// In es, this message translates to:
  /// **'Solo un superadmin lleva el equipo del panel.'**
  String get panelTeamForbidden;

  /// No description provided for @panelTeamInvalid.
  ///
  /// In es, this message translates to:
  /// **'Revisa el nombre y el correo.'**
  String get panelTeamInvalid;

  /// No description provided for @panelTeamNew.
  ///
  /// In es, this message translates to:
  /// **'Nueva persona'**
  String get panelTeamNew;

  /// No description provided for @panelTeamNewAbout.
  ///
  /// In es, this message translates to:
  /// **'Recibirá un correo para fijar su contraseña y entrar al panel.'**
  String get panelTeamNewAbout;

  /// No description provided for @panelTeamName.
  ///
  /// In es, this message translates to:
  /// **'Nombre y apellidos'**
  String get panelTeamName;

  /// No description provided for @panelTeamEmail.
  ///
  /// In es, this message translates to:
  /// **'Correo con el que entra'**
  String get panelTeamEmail;

  /// No description provided for @panelTeamRole.
  ///
  /// In es, this message translates to:
  /// **'QUÉ PUEDE HACER'**
  String get panelTeamRole;

  /// No description provided for @panelTeamRoleSupportHint.
  ///
  /// In es, this message translates to:
  /// **'Da de alta centros y edita sus datos y lo que se les ofrece. No cambia su estado, sus módulos ni su acceso, ni la versión de la app, ni este equipo.'**
  String get panelTeamRoleSupportHint;

  /// No description provided for @panelTeamRoleSuperadminHint.
  ///
  /// In es, this message translates to:
  /// **'Lo puede todo, también dar y quitar el acceso a este panel.'**
  String get panelTeamRoleSuperadminHint;

  /// No description provided for @panelTeamInvite.
  ///
  /// In es, this message translates to:
  /// **'Dar acceso'**
  String get panelTeamInvite;

  /// No description provided for @appVersionAbout.
  ///
  /// In es, this message translates to:
  /// **'La versión mínima que la plataforma admite. Una app por debajo de la suya no deja hacer nada hasta que se actualiza.'**
  String get appVersionAbout;

  /// No description provided for @appVersionTablet.
  ///
  /// In es, this message translates to:
  /// **'APP DE LA TABLET'**
  String get appVersionTablet;

  /// No description provided for @appVersionWeb.
  ///
  /// In es, this message translates to:
  /// **'VERSIÓN WEB'**
  String get appVersionWeb;

  /// No description provided for @appVersionCurrent.
  ///
  /// In es, this message translates to:
  /// **'Se admite desde la {version}.'**
  String appVersionCurrent(String version);

  /// No description provided for @appVersionMinimum.
  ///
  /// In es, this message translates to:
  /// **'Versión mínima'**
  String get appVersionMinimum;

  /// No description provided for @appVersionChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar la versión mínima'**
  String get appVersionChange;

  /// No description provided for @appVersionInvalid.
  ///
  /// In es, this message translates to:
  /// **'Escríbela con tres números separados por puntos: 1.4.0.'**
  String get appVersionInvalid;

  /// No description provided for @appVersionConfirm.
  ///
  /// In es, this message translates to:
  /// **'Las apps anteriores a la {version} dejarán de funcionar hasta que se actualicen. Asegúrate de que esa versión ya se puede instalar.'**
  String appVersionConfirm(String version);

  /// No description provided for @appVersionConfirmYes.
  ///
  /// In es, this message translates to:
  /// **'Sí, exigir la {version}'**
  String appVersionConfirmYes(String version);

  /// No description provided for @appVersionSupport.
  ///
  /// In es, this message translates to:
  /// **'Solo un superadmin puede cambiarla.'**
  String get appVersionSupport;

  /// No description provided for @appVersionSaveError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cambiar la versión.'**
  String get appVersionSaveError;

  /// No description provided for @appVersionLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cargar la versión de la app.'**
  String get appVersionLoadError;

  /// No description provided for @baseTextsAbout.
  ///
  /// In es, this message translates to:
  /// **'Los documentos de los que parte un centro: lo que su clientela acepta, firma o responde. Cada centro copia los que quiere y los hace suyos.'**
  String get baseTextsAbout;

  /// No description provided for @baseTextNew.
  ///
  /// In es, this message translates to:
  /// **'Nuevo texto'**
  String get baseTextNew;

  /// No description provided for @baseTextsNone.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay ningún texto base.'**
  String get baseTextsNone;

  /// No description provided for @baseTextsLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se han podido cargar los textos base.'**
  String get baseTextsLoadError;

  /// No description provided for @baseTextVersion.
  ///
  /// In es, this message translates to:
  /// **'Versión {number} · {day}'**
  String baseTextVersion(int number, String day);

  /// No description provided for @baseTextVersionQuestions.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{Versión {number} · {day} · 1 pregunta} other{Versión {number} · {day} · {count} preguntas}}'**
  String baseTextVersionQuestions(int count, int number, String day);

  /// No description provided for @baseTextSummary.
  ///
  /// In es, this message translates to:
  /// **'{kind} · {country} · Versión {number}, publicada el {day}'**
  String baseTextSummary(String kind, String country, int number, String day);

  /// No description provided for @baseTextKindCard.
  ///
  /// In es, this message translates to:
  /// **'QUÉ ES'**
  String get baseTextKindCard;

  /// No description provided for @baseTextName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get baseTextName;

  /// No description provided for @baseTextContentCard.
  ///
  /// In es, this message translates to:
  /// **'LO QUE DICE'**
  String get baseTextContentCard;

  /// No description provided for @baseTextPreview.
  ///
  /// In es, this message translates to:
  /// **'ASÍ SE LEERÁ'**
  String get baseTextPreview;

  /// No description provided for @baseTextPublishHint.
  ///
  /// In es, this message translates to:
  /// **'Publicar deja esta como la versión {number}. Las anteriores no cambian.'**
  String baseTextPublishHint(int number);

  /// No description provided for @baseTextUndo.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get baseTextUndo;

  /// No description provided for @baseTextPublish.
  ///
  /// In es, this message translates to:
  /// **'Publicar la versión {number}'**
  String baseTextPublish(int number);

  /// No description provided for @baseTextPublishAsk.
  ///
  /// In es, this message translates to:
  /// **'Publicar la versión {number} de «{name}»'**
  String baseTextPublishAsk(int number, String name);

  /// No description provided for @baseTextPublishAbout.
  ///
  /// In es, this message translates to:
  /// **'Los centros que lo copiaron reciben el aviso y cada uno decide si adopta la nueva. Lo que ya ha firmado su clientela no cambia. Aquí no hay borradores: lo que se publica, se publica.'**
  String get baseTextPublishAbout;

  /// No description provided for @baseTextPublishConfirm.
  ///
  /// In es, this message translates to:
  /// **'Publicar'**
  String get baseTextPublishConfirm;

  /// No description provided for @baseTextPublished.
  ///
  /// In es, this message translates to:
  /// **'Versión {number} publicada.'**
  String baseTextPublished(int number);

  /// No description provided for @baseTextCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear y publicar la versión 1'**
  String get baseTextCreate;

  /// No description provided for @baseTextUseCard.
  ///
  /// In es, this message translates to:
  /// **'NOMBRE Y USO'**
  String get baseTextUseCard;

  /// No description provided for @baseTextOfferedHint.
  ///
  /// In es, this message translates to:
  /// **'Retirado deja de ofrecerse; las copias que los centros ya tienen no cambian.'**
  String get baseTextOfferedHint;

  /// No description provided for @baseTextSaved.
  ///
  /// In es, this message translates to:
  /// **'Guardado.'**
  String get baseTextSaved;

  /// No description provided for @baseTextNameTaken.
  ///
  /// In es, this message translates to:
  /// **'Ya hay otro texto de esa clase con ese nombre en ese país.'**
  String get baseTextNameTaken;

  /// No description provided for @baseTextPublishError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido publicar.'**
  String get baseTextPublishError;

  /// No description provided for @baseTextUnsaved.
  ///
  /// In es, this message translates to:
  /// **'Hay cambios sin publicar ni guardar.'**
  String get baseTextUnsaved;

  /// No description provided for @templatePrivacyPolicy.
  ///
  /// In es, this message translates to:
  /// **'Política de privacidad'**
  String get templatePrivacyPolicy;

  /// No description provided for @templatePhotoAuthorization.
  ///
  /// In es, this message translates to:
  /// **'Fotos clínicas'**
  String get templatePhotoAuthorization;

  /// No description provided for @templateMarketingConsent.
  ///
  /// In es, this message translates to:
  /// **'Comunicaciones comerciales'**
  String get templateMarketingConsent;

  /// No description provided for @templatePhotoPublicity.
  ///
  /// In es, this message translates to:
  /// **'Fotos en publicidad'**
  String get templatePhotoPublicity;

  /// No description provided for @templateConsent.
  ///
  /// In es, this message translates to:
  /// **'Consentimiento'**
  String get templateConsent;

  /// No description provided for @templateHealthQuestionnaire.
  ///
  /// In es, this message translates to:
  /// **'Cuestionario de salud'**
  String get templateHealthQuestionnaire;

  /// No description provided for @templateTreatmentQuestions.
  ///
  /// In es, this message translates to:
  /// **'Preguntas de un tratamiento'**
  String get templateTreatmentQuestions;

  /// No description provided for @templateFieldClientName.
  ///
  /// In es, this message translates to:
  /// **'Nombre completo'**
  String get templateFieldClientName;

  /// No description provided for @templateFieldClientDocument.
  ///
  /// In es, this message translates to:
  /// **'Documento'**
  String get templateFieldClientDocument;

  /// No description provided for @templateFieldServiceName.
  ///
  /// In es, this message translates to:
  /// **'Servicio'**
  String get templateFieldServiceName;

  /// No description provided for @templateFieldDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get templateFieldDate;

  /// No description provided for @templateFieldProfessionalName.
  ///
  /// In es, this message translates to:
  /// **'Profesional'**
  String get templateFieldProfessionalName;

  /// No description provided for @templateFieldProfessionalLicense.
  ///
  /// In es, this message translates to:
  /// **'N.º de colegiatura'**
  String get templateFieldProfessionalLicense;

  /// No description provided for @templateFieldCenterName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del centro'**
  String get templateFieldCenterName;

  /// No description provided for @answerYesNo.
  ///
  /// In es, this message translates to:
  /// **'Sí o no'**
  String get answerYesNo;

  /// No description provided for @answerChoice.
  ///
  /// In es, this message translates to:
  /// **'Elegir una opción'**
  String get answerChoice;

  /// No description provided for @answerText.
  ///
  /// In es, this message translates to:
  /// **'Texto libre'**
  String get answerText;

  /// No description provided for @answerYes.
  ///
  /// In es, this message translates to:
  /// **'Sí'**
  String get answerYes;

  /// No description provided for @answerNo.
  ///
  /// In es, this message translates to:
  /// **'No'**
  String get answerNo;

  /// No description provided for @answerChoiceOf.
  ///
  /// In es, this message translates to:
  /// **'Elegir una opción: {options}'**
  String answerChoiceOf(String options);

  /// No description provided for @questionRequiredShort.
  ///
  /// In es, this message translates to:
  /// **'Obligatoria'**
  String get questionRequiredShort;

  /// No description provided for @questionAlertSummary.
  ///
  /// In es, this message translates to:
  /// **'Avisa si responde: {answers}'**
  String questionAlertSummary(String answers);

  /// No description provided for @questionFlawText.
  ///
  /// In es, this message translates to:
  /// **'Le falta el texto.'**
  String get questionFlawText;

  /// No description provided for @questionFlawOptions.
  ///
  /// In es, this message translates to:
  /// **'Necesita al menos dos opciones, escritas y distintas.'**
  String get questionFlawOptions;

  /// No description provided for @questionLabel.
  ///
  /// In es, this message translates to:
  /// **'Pregunta {number}'**
  String questionLabel(int number);

  /// No description provided for @questionRequired.
  ///
  /// In es, this message translates to:
  /// **'Hay que responderla para seguir'**
  String get questionRequired;

  /// No description provided for @questionAlertHint.
  ///
  /// In es, this message translates to:
  /// **'Avisa en su ficha si responde:'**
  String get questionAlertHint;

  /// No description provided for @questionAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir una pregunta'**
  String get questionAdd;

  /// No description provided for @questionUnwritten.
  ///
  /// In es, this message translates to:
  /// **'Pregunta sin escribir'**
  String get questionUnwritten;

  /// No description provided for @questionChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get questionChange;

  /// No description provided for @questionRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get questionRemove;

  /// No description provided for @questionDone.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get questionDone;

  /// No description provided for @questionAddOption.
  ///
  /// In es, this message translates to:
  /// **'Añadir opción'**
  String get questionAddOption;

  /// No description provided for @questionOption.
  ///
  /// In es, this message translates to:
  /// **'Opción {number}'**
  String questionOption(int number);

  /// No description provided for @documentBody.
  ///
  /// In es, this message translates to:
  /// **'Texto'**
  String get documentBody;

  /// No description provided for @documentIntro.
  ///
  /// In es, this message translates to:
  /// **'Introducción (opcional)'**
  String get documentIntro;

  /// No description provided for @documentFieldsHint.
  ///
  /// In es, this message translates to:
  /// **'Se rellenan solos al enseñarlo. Toca uno para ponerlo donde está el cursor:'**
  String get documentFieldsHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
