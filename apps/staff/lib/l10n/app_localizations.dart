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
  /// **'Embed'**
  String get appTitle;

  /// No description provided for @rotateDevice.
  ///
  /// In es, this message translates to:
  /// **'Gira la tablet para usarla en horizontal.'**
  String get rotateDevice;

  /// No description provided for @updateTitle.
  ///
  /// In es, this message translates to:
  /// **'Actualiza la app'**
  String get updateTitle;

  /// No description provided for @updateBody.
  ///
  /// In es, this message translates to:
  /// **'Esta versión ya no es compatible con el servidor. Instala la última versión para continuar.'**
  String get updateBody;

  /// No description provided for @linkTitle.
  ///
  /// In es, this message translates to:
  /// **'{device, select, computer{Vincula este ordenador} other{Vincula esta tablet}}'**
  String linkTitle(String device);

  /// No description provided for @linkBody.
  ///
  /// In es, this message translates to:
  /// **'{device, select, computer{Solo hace falta una vez. Ponle un nombre para reconocerlo y entra con tu cuenta de administración.} other{Solo hace falta una vez. Ponle un nombre para reconocerla y entra con tu cuenta de administración.}}'**
  String linkBody(String device);

  /// No description provided for @linkDeviceNameLabel.
  ///
  /// In es, this message translates to:
  /// **'{device, select, computer{Nombre del ordenador} other{Nombre de la tablet}}'**
  String linkDeviceNameLabel(String device);

  /// No description provided for @linkDeviceNameHint.
  ///
  /// In es, this message translates to:
  /// **'{device, select, computer{Ordenador de recepción} other{Tablet de recepción}}'**
  String linkDeviceNameHint(String device);

  /// No description provided for @linkDeviceNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe un nombre de hasta 80 caracteres.'**
  String get linkDeviceNameRequired;

  /// No description provided for @linkAction.
  ///
  /// In es, this message translates to:
  /// **'Entrar con mi cuenta'**
  String get linkAction;

  /// No description provided for @pinWhoAreYou.
  ///
  /// In es, this message translates to:
  /// **'¿QUIÉN ERES?'**
  String get pinWhoAreYou;

  /// No description provided for @pinEnter.
  ///
  /// In es, this message translates to:
  /// **'Introduce tu PIN'**
  String get pinEnter;

  /// No description provided for @pinChooseName.
  ///
  /// In es, this message translates to:
  /// **'Toca tu nombre para entrar'**
  String get pinChooseName;

  /// No description provided for @pinWithoutPin.
  ///
  /// In es, this message translates to:
  /// **'Sin PIN. Pídeselo a administración.'**
  String get pinWithoutPin;

  /// No description provided for @pinSubmit.
  ///
  /// In es, this message translates to:
  /// **'Entrar'**
  String get pinSubmit;

  /// No description provided for @pinDelete.
  ///
  /// In es, this message translates to:
  /// **'Borrar el último dígito'**
  String get pinDelete;

  /// No description provided for @pinForgotten.
  ///
  /// In es, this message translates to:
  /// **'Si has olvidado tu PIN, pídeselo a administración.'**
  String get pinForgotten;

  /// No description provided for @pinAdministratorAccess.
  ///
  /// In es, this message translates to:
  /// **'Soy de administración y no tengo PIN'**
  String get pinAdministratorAccess;

  /// No description provided for @pinEmployeesError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cargar el equipo.'**
  String get pinEmployeesError;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @noticeDeviceUnlinked.
  ///
  /// In es, this message translates to:
  /// **'{device, select, computer{Este ordenador se ha desvinculado del centro. Administración tiene que vincularlo de nuevo.} other{Esta tablet se ha desvinculado del centro. Administración tiene que vincularla de nuevo.}}'**
  String noticeDeviceUnlinked(String device);

  /// No description provided for @noticeEmployeeChanged.
  ///
  /// In es, this message translates to:
  /// **'Tu sesión se ha cerrado porque tus permisos han cambiado. Vuelve a entrar.'**
  String get noticeEmployeeChanged;

  /// No description provided for @noticeSessionExpired.
  ///
  /// In es, this message translates to:
  /// **'La sesión ha caducado. Vuelve a entrar.'**
  String get noticeSessionExpired;

  /// No description provided for @errorWrongPin.
  ///
  /// In es, this message translates to:
  /// **'PIN incorrecto.'**
  String get errorWrongPin;

  /// No description provided for @errorPinLocked.
  ///
  /// In es, this message translates to:
  /// **'Demasiados intentos. Vuelve a probar dentro de 5 minutos o pide a administración que te cambie el PIN.'**
  String get errorPinLocked;

  /// No description provided for @errorNotAdministrator.
  ///
  /// In es, this message translates to:
  /// **'Esa cuenta no administra ningún centro activo.'**
  String get errorNotAdministrator;

  /// No description provided for @errorIdentityFailed.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido completar la identificación. Inténtalo de nuevo.'**
  String get errorIdentityFailed;

  /// No description provided for @errorCurrentPinWrong.
  ///
  /// In es, this message translates to:
  /// **'El PIN actual no es correcto.'**
  String get errorCurrentPinWrong;

  /// No description provided for @errorPinInUse.
  ///
  /// In es, this message translates to:
  /// **'Ese PIN ya lo usa otra persona del centro. Elige otro.'**
  String get errorPinInUse;

  /// No description provided for @errorCenterSuspended.
  ///
  /// In es, this message translates to:
  /// **'El centro está suspendido: no se pueden hacer cambios.'**
  String get errorCenterSuspended;

  /// No description provided for @errorUnreachable.
  ///
  /// In es, this message translates to:
  /// **'No hay conexión con el servidor. Comprueba el wifi e inténtalo de nuevo.'**
  String get errorUnreachable;

  /// No description provided for @errorUnexpected.
  ///
  /// In es, this message translates to:
  /// **'Algo ha fallado. Inténtalo de nuevo.'**
  String get errorUnexpected;

  /// No description provided for @blockedTitle.
  ///
  /// In es, this message translates to:
  /// **'Centro bloqueado'**
  String get blockedTitle;

  /// No description provided for @blockedBody.
  ///
  /// In es, this message translates to:
  /// **'Este centro no puede usar la app en este momento. Contacta con soporte.'**
  String get blockedBody;

  /// No description provided for @suspendedBanner.
  ///
  /// In es, this message translates to:
  /// **'Cuenta suspendida, regulariza tu pago. Mientras tanto la app es solo de consulta.'**
  String get suspendedBanner;

  /// No description provided for @sectionAgenda.
  ///
  /// In es, this message translates to:
  /// **'Agenda'**
  String get sectionAgenda;

  /// No description provided for @sectionMyDay.
  ///
  /// In es, this message translates to:
  /// **'Mi día'**
  String get sectionMyDay;

  /// No description provided for @sectionCash.
  ///
  /// In es, this message translates to:
  /// **'Caja'**
  String get sectionCash;

  /// No description provided for @cashOpenSince.
  ///
  /// In es, this message translates to:
  /// **'desde las {time}'**
  String cashOpenSince(String time);

  /// No description provided for @cashLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cargar la caja.'**
  String get cashLoadError;

  /// No description provided for @cashClosedTitle.
  ///
  /// In es, this message translates to:
  /// **'La caja está cerrada.'**
  String get cashClosedTitle;

  /// No description provided for @cashClosedBody.
  ///
  /// In es, this message translates to:
  /// **'Para cobrar hay que abrirla. Cuenta el efectivo que hay de fondo y apúntalo.'**
  String get cashClosedBody;

  /// No description provided for @cashOpeningFloat.
  ///
  /// In es, this message translates to:
  /// **'Efectivo de fondo'**
  String get cashOpeningFloat;

  /// No description provided for @cashOpen.
  ///
  /// In es, this message translates to:
  /// **'Abrir la caja'**
  String get cashOpen;

  /// No description provided for @cashOpenError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido abrir la caja. Inténtalo de nuevo.'**
  String get cashOpenError;

  /// No description provided for @cashPending.
  ///
  /// In es, this message translates to:
  /// **'POR COBRAR'**
  String get cashPending;

  /// No description provided for @cashNothingPending.
  ///
  /// In es, this message translates to:
  /// **'Nada por cobrar ahora.'**
  String get cashNothingPending;

  /// No description provided for @cashDepositsUndecided.
  ///
  /// In es, this message translates to:
  /// **'ADELANTOS POR DECIDIR'**
  String get cashDepositsUndecided;

  /// No description provided for @cashDepositOf.
  ///
  /// In es, this message translates to:
  /// **'Cita del {day}, que no se hizo · adelanto de {amount}'**
  String cashDepositOf(String day, String amount);

  /// No description provided for @cashDepositDecide.
  ///
  /// In es, this message translates to:
  /// **'Decidir'**
  String get cashDepositDecide;

  /// No description provided for @cashDepositPending.
  ///
  /// In es, this message translates to:
  /// **'Por decidir'**
  String get cashDepositPending;

  /// No description provided for @cashPendingError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cargar lo que hay por cobrar.'**
  String get cashPendingError;

  /// No description provided for @cashAllFinished.
  ///
  /// In es, this message translates to:
  /// **'Finalizada'**
  String get cashAllFinished;

  /// No description provided for @cashStillOpen.
  ///
  /// In es, this message translates to:
  /// **'En curso'**
  String get cashStillOpen;

  /// No description provided for @cashDepositPaid.
  ///
  /// In es, this message translates to:
  /// **'adelanto de {amount} ya pagado'**
  String cashDepositPaid(String amount);

  /// No description provided for @cashCharge.
  ///
  /// In es, this message translates to:
  /// **'Cobrar'**
  String get cashCharge;

  /// No description provided for @cashInDrawer.
  ///
  /// In es, this message translates to:
  /// **'EN CAJA'**
  String get cashInDrawer;

  /// No description provided for @cashExpectedWithFloat.
  ///
  /// In es, this message translates to:
  /// **'en efectivo, con el fondo de {amount}'**
  String cashExpectedWithFloat(String amount);

  /// No description provided for @cashMovementAction.
  ///
  /// In es, this message translates to:
  /// **'Entrada o salida de efectivo'**
  String get cashMovementAction;

  /// No description provided for @cashCloseAction.
  ///
  /// In es, this message translates to:
  /// **'Cerrar la caja'**
  String get cashCloseAction;

  /// No description provided for @cashBack.
  ///
  /// In es, this message translates to:
  /// **'Volver a la caja'**
  String get cashBack;

  /// No description provided for @cashMovementTitle.
  ///
  /// In es, this message translates to:
  /// **'Entrada o salida de efectivo'**
  String get cashMovementTitle;

  /// No description provided for @cashMovementOut.
  ///
  /// In es, this message translates to:
  /// **'Sale de la caja'**
  String get cashMovementOut;

  /// No description provided for @cashMovementIn.
  ///
  /// In es, this message translates to:
  /// **'Entra en la caja'**
  String get cashMovementIn;

  /// No description provided for @cashAmount.
  ///
  /// In es, this message translates to:
  /// **'Importe'**
  String get cashAmount;

  /// No description provided for @cashMovementReason.
  ///
  /// In es, this message translates to:
  /// **'Motivo'**
  String get cashMovementReason;

  /// No description provided for @cashMovementSave.
  ///
  /// In es, this message translates to:
  /// **'Anotar'**
  String get cashMovementSave;

  /// No description provided for @cashSaveError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido guardar. Inténtalo de nuevo.'**
  String get cashSaveError;

  /// No description provided for @cashCloseTitle.
  ///
  /// In es, this message translates to:
  /// **'Cerrar la caja'**
  String get cashCloseTitle;

  /// No description provided for @cashCloseBody.
  ///
  /// In es, this message translates to:
  /// **'Cuenta el efectivo del cajón y apunta lo que hay. Si no cuadra con lo esperado, la diferencia queda anotada: no se ajusta nada.'**
  String get cashCloseBody;

  /// No description provided for @cashExpected.
  ///
  /// In es, this message translates to:
  /// **'Debería haber'**
  String get cashExpected;

  /// No description provided for @cashBreakdownCharged.
  ///
  /// In es, this message translates to:
  /// **'Cobrado en efectivo'**
  String get cashBreakdownCharged;

  /// No description provided for @cashBreakdownIn.
  ///
  /// In es, this message translates to:
  /// **'Entradas'**
  String get cashBreakdownIn;

  /// No description provided for @cashBreakdownOut.
  ///
  /// In es, this message translates to:
  /// **'Salidas'**
  String get cashBreakdownOut;

  /// No description provided for @cashBreakdownRefunded.
  ///
  /// In es, this message translates to:
  /// **'Devuelto en efectivo'**
  String get cashBreakdownRefunded;

  /// No description provided for @cashCounted.
  ///
  /// In es, this message translates to:
  /// **'Efectivo contado'**
  String get cashCounted;

  /// No description provided for @cashCloseConfirm.
  ///
  /// In es, this message translates to:
  /// **'Cerrar la caja'**
  String get cashCloseConfirm;

  /// No description provided for @cashClosedDone.
  ///
  /// In es, this message translates to:
  /// **'Caja cerrada'**
  String get cashClosedDone;

  /// No description provided for @cashBalanced.
  ///
  /// In es, this message translates to:
  /// **'Cuadra: no sobra ni falta nada.'**
  String get cashBalanced;

  /// No description provided for @cashOver.
  ///
  /// In es, this message translates to:
  /// **'Sobran {amount}.'**
  String cashOver(String amount);

  /// No description provided for @cashShort.
  ///
  /// In es, this message translates to:
  /// **'Faltan {amount}.'**
  String cashShort(String amount);

  /// No description provided for @cashDone.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get cashDone;

  /// No description provided for @cashFailureClosed.
  ///
  /// In es, this message translates to:
  /// **'La caja está cerrada. Hay que abrirla para seguir.'**
  String get cashFailureClosed;

  /// No description provided for @cashFailureAlreadyOpen.
  ///
  /// In es, this message translates to:
  /// **'La caja ya estaba abierta desde otra tablet.'**
  String get cashFailureAlreadyOpen;

  /// No description provided for @cashFailureAmount.
  ///
  /// In es, this message translates to:
  /// **'Ese importe no vale: no puede salir más efectivo del que hay.'**
  String get cashFailureAmount;

  /// No description provided for @cashFailurePayment.
  ///
  /// In es, this message translates to:
  /// **'El pago no cuadra con lo que se debe. Revisa el importe.'**
  String get cashFailurePayment;

  /// No description provided for @cashFailureOutdated.
  ///
  /// In es, this message translates to:
  /// **'La venta ha cambiado desde otra tablet. Aquí la ves como está ahora.'**
  String get cashFailureOutdated;

  /// No description provided for @cashFailureDiscount.
  ///
  /// In es, this message translates to:
  /// **'Ese descuento no vale: no puede pasar del importe de la venta.'**
  String get cashFailureDiscount;

  /// No description provided for @cashFailureApproval.
  ///
  /// In es, this message translates to:
  /// **'Ese PIN no es de administración.'**
  String get cashFailureApproval;

  /// No description provided for @cashFailureBuyer.
  ///
  /// In es, this message translates to:
  /// **'Los datos de quien compra no valen para ese comprobante. Revisa el número de su documento.'**
  String get cashFailureBuyer;

  /// No description provided for @saleTitle.
  ///
  /// In es, this message translates to:
  /// **'Cobrar'**
  String get saleTitle;

  /// No description provided for @saleViewTitle.
  ///
  /// In es, this message translates to:
  /// **'Venta'**
  String get saleViewTitle;

  /// No description provided for @saleLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido preparar la venta.'**
  String get saleLoadError;

  /// No description provided for @saleLines.
  ///
  /// In es, this message translates to:
  /// **'LO QUE SE COBRA'**
  String get saleLines;

  /// No description provided for @saleTaxBase.
  ///
  /// In es, this message translates to:
  /// **'Base'**
  String get saleTaxBase;

  /// No description provided for @saleTax.
  ///
  /// In es, this message translates to:
  /// **'Impuesto'**
  String get saleTax;

  /// No description provided for @saleTotal.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get saleTotal;

  /// No description provided for @saleDeposit.
  ///
  /// In es, this message translates to:
  /// **'Adelanto ya pagado'**
  String get saleDeposit;

  /// No description provided for @saleCredit.
  ///
  /// In es, this message translates to:
  /// **'Saldo a favor'**
  String get saleCredit;

  /// No description provided for @saleDue.
  ///
  /// In es, this message translates to:
  /// **'A cobrar'**
  String get saleDue;

  /// No description provided for @salePayWith.
  ///
  /// In es, this message translates to:
  /// **'CÓMO PAGA'**
  String get salePayWith;

  /// No description provided for @saleCashReceived.
  ///
  /// In es, this message translates to:
  /// **'Entrega en efectivo'**
  String get saleCashReceived;

  /// No description provided for @saleCashExactHint.
  ///
  /// In es, this message translates to:
  /// **'Déjalo vacío si entrega justo.'**
  String get saleCashExactHint;

  /// No description provided for @saleCashShort.
  ///
  /// In es, this message translates to:
  /// **'No alcanza para lo que se debe.'**
  String get saleCashShort;

  /// No description provided for @saleSeveral.
  ///
  /// In es, this message translates to:
  /// **'Pagar con varios métodos'**
  String get saleSeveral;

  /// No description provided for @saleSingle.
  ///
  /// In es, this message translates to:
  /// **'Pagar con uno solo'**
  String get saleSingle;

  /// No description provided for @saleSplitHint.
  ///
  /// In es, this message translates to:
  /// **'Marca los métodos con los que paga. Escribe lo de cada uno y el último se lleva el resto.'**
  String get saleSplitHint;

  /// No description provided for @salePartAmount.
  ///
  /// In es, this message translates to:
  /// **'Importe'**
  String get salePartAmount;

  /// No description provided for @saleRest.
  ///
  /// In es, this message translates to:
  /// **'el resto'**
  String get saleRest;

  /// No description provided for @saleSplitOver.
  ///
  /// In es, this message translates to:
  /// **'Los importes pasan de lo que se debe.'**
  String get saleSplitOver;

  /// No description provided for @saleCreditAvailable.
  ///
  /// In es, this message translates to:
  /// **'Tiene {amount} de saldo a favor'**
  String saleCreditAvailable(String amount);

  /// No description provided for @saleCreditUsing.
  ///
  /// In es, this message translates to:
  /// **'Usando {amount} de su saldo a favor'**
  String saleCreditUsing(String amount);

  /// No description provided for @saleCreditUse.
  ///
  /// In es, this message translates to:
  /// **'Usarlo todo'**
  String get saleCreditUse;

  /// No description provided for @saleCreditDrop.
  ///
  /// In es, this message translates to:
  /// **'No usarlo'**
  String get saleCreditDrop;

  /// No description provided for @saleCreditPart.
  ///
  /// In es, this message translates to:
  /// **'Usar una parte'**
  String get saleCreditPart;

  /// No description provided for @saleCreditChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get saleCreditChange;

  /// No description provided for @saleCreditAmount.
  ///
  /// In es, this message translates to:
  /// **'Cuánto se usa'**
  String get saleCreditAmount;

  /// No description provided for @saleCreditUsePart.
  ///
  /// In es, this message translates to:
  /// **'Usar'**
  String get saleCreditUsePart;

  /// No description provided for @saleCreditUseAmount.
  ///
  /// In es, this message translates to:
  /// **'Usar {amount}'**
  String saleCreditUseAmount(String amount);

  /// No description provided for @saleCreditFits.
  ///
  /// In es, this message translates to:
  /// **'En esta venta caben hasta {amount}.'**
  String saleCreditFits(String amount);

  /// No description provided for @saleCreditTooMuch.
  ///
  /// In es, this message translates to:
  /// **'No puede pasar de {amount}.'**
  String saleCreditTooMuch(String amount);

  /// No description provided for @saleCreditError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cambiar el saldo a favor. Inténtalo de nuevo.'**
  String get saleCreditError;

  /// No description provided for @depositTitle.
  ///
  /// In es, this message translates to:
  /// **'Su adelanto'**
  String get depositTitle;

  /// No description provided for @depositBack.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get depositBack;

  /// No description provided for @depositLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido consultar su adelanto.'**
  String get depositLoadError;

  /// No description provided for @depositNone.
  ///
  /// In es, this message translates to:
  /// **'No hay ningún adelanto que resolver.'**
  String get depositNone;

  /// No description provided for @depositHeld.
  ///
  /// In es, this message translates to:
  /// **'Tenía pagado un adelanto de {amount}'**
  String depositHeld(String amount);

  /// No description provided for @depositAskCancelled.
  ///
  /// In es, this message translates to:
  /// **'Canceló la cita. ¿Qué hacemos con él?'**
  String get depositAskCancelled;

  /// No description provided for @depositAskByCenter.
  ///
  /// In es, this message translates to:
  /// **'La cita la canceló el centro. ¿Qué hacemos con él?'**
  String get depositAskByCenter;

  /// No description provided for @depositAskNoShow.
  ///
  /// In es, this message translates to:
  /// **'No se presentó a la cita. ¿Qué hacemos con él?'**
  String get depositAskNoShow;

  /// No description provided for @depositAskNotPerformed.
  ///
  /// In es, this message translates to:
  /// **'Vino, pero no se le hizo nada. ¿Qué hacemos con él?'**
  String get depositAskNotPerformed;

  /// No description provided for @depositToCredit.
  ///
  /// In es, this message translates to:
  /// **'Dejarlo como saldo a favor'**
  String get depositToCredit;

  /// No description provided for @depositRefundWith.
  ///
  /// In es, this message translates to:
  /// **'O DEVOLVÉRSELO CON'**
  String get depositRefundWith;

  /// No description provided for @depositRefund.
  ///
  /// In es, this message translates to:
  /// **'Devolver {amount}'**
  String depositRefund(String amount);

  /// No description provided for @depositRefundAdminOnly.
  ///
  /// In es, this message translates to:
  /// **'Devolverlo en dinero es cosa de administración.'**
  String get depositRefundAdminOnly;

  /// No description provided for @depositCredited.
  ///
  /// In es, this message translates to:
  /// **'Su adelanto de {amount} queda como saldo a favor.'**
  String depositCredited(String amount);

  /// No description provided for @depositRefunded.
  ///
  /// In es, this message translates to:
  /// **'Su adelanto de {amount} se ha devuelto.'**
  String depositRefunded(String amount);

  /// No description provided for @depositRetained.
  ///
  /// In es, this message translates to:
  /// **'Su adelanto de {amount} se ha retenido, según las reglas del centro.'**
  String depositRetained(String amount);

  /// No description provided for @depositResolveError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido resolver. Inténtalo de nuevo.'**
  String get depositResolveError;

  /// No description provided for @cashOpenSinceDay.
  ///
  /// In es, this message translates to:
  /// **'desde el {day} a las {time}'**
  String cashOpenSinceDay(String day, String time);

  /// No description provided for @cashHistory.
  ///
  /// In es, this message translates to:
  /// **'Cajas anteriores'**
  String get cashHistory;

  /// No description provided for @historyPeriod.
  ///
  /// In es, this message translates to:
  /// **'ÚLTIMOS 30 DÍAS'**
  String get historyPeriod;

  /// No description provided for @historyNone.
  ///
  /// In es, this message translates to:
  /// **'No hay cajas en los últimos 30 días.'**
  String get historyNone;

  /// No description provided for @historyLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se han podido cargar las cajas.'**
  String get historyLoadError;

  /// No description provided for @historySince.
  ///
  /// In es, this message translates to:
  /// **'Desde las {time}'**
  String historySince(String time);

  /// No description provided for @historyFromToDays.
  ///
  /// In es, this message translates to:
  /// **'Del {fromDay} a las {from} al {toDay} a las {to}'**
  String historyFromToDays(
    String fromDay,
    String from,
    String toDay,
    String to,
  );

  /// No description provided for @historyFromTo.
  ///
  /// In es, this message translates to:
  /// **'De {from} a {to}'**
  String historyFromTo(String from, String to);

  /// No description provided for @historyBalanced.
  ///
  /// In es, this message translates to:
  /// **'Cuadró'**
  String get historyBalanced;

  /// No description provided for @historyOver.
  ///
  /// In es, this message translates to:
  /// **'Sobraron {amount}'**
  String historyOver(String amount);

  /// No description provided for @historyShort.
  ///
  /// In es, this message translates to:
  /// **'Faltaron {amount}'**
  String historyShort(String amount);

  /// No description provided for @historyFloat.
  ///
  /// In es, this message translates to:
  /// **'Fondo'**
  String get historyFloat;

  /// No description provided for @historyExpected.
  ///
  /// In es, this message translates to:
  /// **'Debía haber'**
  String get historyExpected;

  /// No description provided for @historyCounted.
  ///
  /// In es, this message translates to:
  /// **'Se contó'**
  String get historyCounted;

  /// No description provided for @historyDifference.
  ///
  /// In es, this message translates to:
  /// **'Diferencia'**
  String get historyDifference;

  /// No description provided for @historyByMethod.
  ///
  /// In es, this message translates to:
  /// **'POR MÉTODO'**
  String get historyByMethod;

  /// No description provided for @historyMethodFee.
  ///
  /// In es, this message translates to:
  /// **'Comisión estimada {fee} · te llegan {received}'**
  String historyMethodFee(String fee, String received);

  /// No description provided for @historyMovements.
  ///
  /// In es, this message translates to:
  /// **'ENTRADAS Y SALIDAS'**
  String get historyMovements;

  /// No description provided for @historySales.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin ventas} =1{Ver su venta} other{Ver sus {count} ventas}}'**
  String historySales(int count);

  /// No description provided for @cashSales.
  ///
  /// In es, this message translates to:
  /// **'Ventas de la caja'**
  String get cashSales;

  /// No description provided for @salesCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 VENTA} other{{count} VENTAS}}'**
  String salesCount(int count);

  /// No description provided for @salesNone.
  ///
  /// In es, this message translates to:
  /// **'Aún no se ha cobrado nada en esta caja.'**
  String get salesNone;

  /// No description provided for @salesLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se han podido cargar las ventas.'**
  String get salesLoadError;

  /// No description provided for @salesVoided.
  ///
  /// In es, this message translates to:
  /// **'Anulada'**
  String get salesVoided;

  /// No description provided for @salesTicket.
  ///
  /// In es, this message translates to:
  /// **'Ticket {number}'**
  String salesTicket(String number);

  /// No description provided for @salesSoldBy.
  ///
  /// In es, this message translates to:
  /// **'cobró {name}'**
  String salesSoldBy(String name);

  /// No description provided for @salesMoreItems.
  ///
  /// In es, this message translates to:
  /// **'{items} y {count} más'**
  String salesMoreItems(String items, int count);

  /// No description provided for @salesForAppointmentAt.
  ///
  /// In es, this message translates to:
  /// **'cita de las {time}'**
  String salesForAppointmentAt(String time);

  /// No description provided for @salesForAppointmentDay.
  ///
  /// In es, this message translates to:
  /// **'cita del {day} a las {time}'**
  String salesForAppointmentDay(String day, String time);

  /// No description provided for @salesForWalkIn.
  ///
  /// In es, this message translates to:
  /// **'atención sin cita de las {time}'**
  String salesForWalkIn(String time);

  /// No description provided for @salesForDepositAt.
  ///
  /// In es, this message translates to:
  /// **'Adelanto de la cita de las {time}'**
  String salesForDepositAt(String time);

  /// No description provided for @salesForDepositDay.
  ///
  /// In es, this message translates to:
  /// **'Adelanto de la cita del {day} a las {time}'**
  String salesForDepositDay(String day, String time);

  /// No description provided for @saleVoidWhich.
  ///
  /// In es, this message translates to:
  /// **'Ticket {number} · {items} · {amount}'**
  String saleVoidWhich(String number, String items, String amount);

  /// No description provided for @saleRefunded.
  ///
  /// In es, this message translates to:
  /// **'Devuelto'**
  String get saleRefunded;

  /// No description provided for @saleRefundAction.
  ///
  /// In es, this message translates to:
  /// **'Devolver una parte'**
  String get saleRefundAction;

  /// No description provided for @saleRefundWhat.
  ///
  /// In es, this message translates to:
  /// **'QUÉ SE DEVUELVE'**
  String get saleRefundWhat;

  /// No description provided for @saleRefundNotAll.
  ///
  /// In es, this message translates to:
  /// **'Para devolverlo todo, la venta se anula.'**
  String get saleRefundNotAll;

  /// No description provided for @saleRefundWay.
  ///
  /// In es, this message translates to:
  /// **'CÓMO VUELVE EL DINERO'**
  String get saleRefundWay;

  /// No description provided for @saleRefundConfirm.
  ///
  /// In es, this message translates to:
  /// **'Devolver'**
  String get saleRefundConfirm;

  /// No description provided for @saleRefunding.
  ///
  /// In es, this message translates to:
  /// **'Devolviendo…'**
  String get saleRefunding;

  /// No description provided for @saleRefundCancel.
  ///
  /// In es, this message translates to:
  /// **'No devolver nada'**
  String get saleRefundCancel;

  /// No description provided for @saleRefundError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido devolver. Inténtalo de nuevo.'**
  String get saleRefundError;

  /// No description provided for @saleRefundDone.
  ///
  /// In es, this message translates to:
  /// **'Devuelto.'**
  String get saleRefundDone;

  /// No description provided for @saleRefundMoney.
  ///
  /// In es, this message translates to:
  /// **'{amount} vuelven en dinero.'**
  String saleRefundMoney(String amount);

  /// No description provided for @saleRefundCredit.
  ///
  /// In es, this message translates to:
  /// **'{amount} pasan a su saldo a favor.'**
  String saleRefundCredit(String amount);

  /// No description provided for @saleVoided.
  ///
  /// In es, this message translates to:
  /// **'Esta venta está anulada.'**
  String get saleVoided;

  /// No description provided for @saleVoidAction.
  ///
  /// In es, this message translates to:
  /// **'Anular la venta'**
  String get saleVoidAction;

  /// No description provided for @saleVoidReason.
  ///
  /// In es, this message translates to:
  /// **'Motivo'**
  String get saleVoidReason;

  /// No description provided for @saleVoidRefund.
  ///
  /// In es, this message translates to:
  /// **'CÓMO VUELVEN LOS {amount}'**
  String saleVoidRefund(String amount);

  /// No description provided for @saleVoidToCredit.
  ///
  /// In es, this message translates to:
  /// **'Saldo a favor'**
  String get saleVoidToCredit;

  /// No description provided for @saleVoiding.
  ///
  /// In es, this message translates to:
  /// **'Anulando…'**
  String get saleVoiding;

  /// No description provided for @saleVoidCancel.
  ///
  /// In es, this message translates to:
  /// **'No anular'**
  String get saleVoidCancel;

  /// No description provided for @saleVoidError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido anular. Inténtalo de nuevo.'**
  String get saleVoidError;

  /// No description provided for @cashQuickSale.
  ///
  /// In es, this message translates to:
  /// **'Venta rápida'**
  String get cashQuickSale;

  /// No description provided for @cashQuickSaleError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido abrir la venta. Inténtalo de nuevo.'**
  String get cashQuickSaleError;

  /// No description provided for @cashQuickSaleNoProducts.
  ///
  /// In es, this message translates to:
  /// **'Para vender productos sin cita, dalos de alta en Ajustes → Catálogo → Productos.'**
  String get cashQuickSaleNoProducts;

  /// No description provided for @saleEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no lleva nada.'**
  String get saleEmpty;

  /// No description provided for @saleEmptyHint.
  ///
  /// In es, this message translates to:
  /// **'Añade lo que se lleva para poder cobrar.'**
  String get saleEmptyHint;

  /// No description provided for @saleProductAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir producto'**
  String get saleProductAdd;

  /// No description provided for @saleProducts.
  ///
  /// In es, this message translates to:
  /// **'PRODUCTOS'**
  String get saleProducts;

  /// No description provided for @saleProductsClose.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get saleProductsClose;

  /// No description provided for @saleProductSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar producto'**
  String get saleProductSearch;

  /// No description provided for @saleProductSearchNone.
  ///
  /// In es, this message translates to:
  /// **'Ningún producto se llama así.'**
  String get saleProductSearchNone;

  /// No description provided for @saleProductLess.
  ///
  /// In es, this message translates to:
  /// **'Uno menos'**
  String get saleProductLess;

  /// No description provided for @saleProductMore.
  ///
  /// In es, this message translates to:
  /// **'Uno más'**
  String get saleProductMore;

  /// No description provided for @saleProductError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cambiar el producto. Inténtalo de nuevo.'**
  String get saleProductError;

  /// No description provided for @saleDiscount.
  ///
  /// In es, this message translates to:
  /// **'Descuento'**
  String get saleDiscount;

  /// No description provided for @saleDiscountRowPercent.
  ///
  /// In es, this message translates to:
  /// **'Descuento ({percent} %)'**
  String saleDiscountRowPercent(String percent);

  /// No description provided for @saleDiscountAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir descuento'**
  String get saleDiscountAdd;

  /// No description provided for @saleLineDiscountAdd.
  ///
  /// In es, this message translates to:
  /// **'Descuento'**
  String get saleLineDiscountAdd;

  /// No description provided for @saleDiscountPercent.
  ///
  /// In es, this message translates to:
  /// **'Porcentaje'**
  String get saleDiscountPercent;

  /// No description provided for @saleDiscountAmount.
  ///
  /// In es, this message translates to:
  /// **'Importe'**
  String get saleDiscountAmount;

  /// No description provided for @saleDiscountValue.
  ///
  /// In es, this message translates to:
  /// **'Cuánto'**
  String get saleDiscountValue;

  /// No description provided for @saleDiscountApply.
  ///
  /// In es, this message translates to:
  /// **'Aplicar'**
  String get saleDiscountApply;

  /// No description provided for @saleDiscountRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get saleDiscountRemove;

  /// No description provided for @saleDiscountOfPercent.
  ///
  /// In es, this message translates to:
  /// **'Descuento del {percent} %'**
  String saleDiscountOfPercent(String percent);

  /// No description provided for @saleDiscountOfAmount.
  ///
  /// In es, this message translates to:
  /// **'Descuento de {amount}'**
  String saleDiscountOfAmount(String amount);

  /// No description provided for @saleDiscountError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cambiar el descuento. Inténtalo de nuevo.'**
  String get saleDiscountError;

  /// No description provided for @saleApprovalNeeded.
  ///
  /// In es, this message translates to:
  /// **'Este descuento pasa del límite del centro. Lo aprueba administración con su PIN.'**
  String get saleApprovalNeeded;

  /// No description provided for @saleApprovalPin.
  ///
  /// In es, this message translates to:
  /// **'PIN de administración'**
  String get saleApprovalPin;

  /// No description provided for @saleApprove.
  ///
  /// In es, this message translates to:
  /// **'Aprobar el descuento'**
  String get saleApprove;

  /// No description provided for @saleApprovalError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido aprobar. Inténtalo de nuevo.'**
  String get saleApprovalError;

  /// No description provided for @saleDocument.
  ///
  /// In es, this message translates to:
  /// **'COMPROBANTE'**
  String get saleDocument;

  /// No description provided for @saleBuyerNone.
  ///
  /// In es, this message translates to:
  /// **'Sin datos de quien compra.'**
  String get saleBuyerNone;

  /// No description provided for @salePaidDocumentPending.
  ///
  /// In es, this message translates to:
  /// **'Se emite fuera de la app y se entrega aparte: el ticket no lo sustituye.'**
  String get salePaidDocumentPending;

  /// No description provided for @saleBuyerAdd.
  ///
  /// In es, this message translates to:
  /// **'Poner sus datos'**
  String get saleBuyerAdd;

  /// No description provided for @saleBuyerRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar sus datos'**
  String get saleBuyerRemove;

  /// No description provided for @saleBuyerTaxpayerHint.
  ///
  /// In es, this message translates to:
  /// **'{document}: hace falta el documento de contribuyente y la razón social de quien compra.'**
  String saleBuyerTaxpayerHint(String document);

  /// No description provided for @saleBuyerIdentityHint.
  ///
  /// In es, this message translates to:
  /// **'{document} de más de {amount}: hace falta el documento de quien compra.'**
  String saleBuyerIdentityHint(String document, String amount);

  /// No description provided for @saleBuyerNumber.
  ///
  /// In es, this message translates to:
  /// **'Número de {type}'**
  String saleBuyerNumber(String type);

  /// No description provided for @saleBuyerName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get saleBuyerName;

  /// No description provided for @saleBuyerFor.
  ///
  /// In es, this message translates to:
  /// **'A nombre de {who}'**
  String saleBuyerFor(String who);

  /// No description provided for @saleBuyerNumberOptional.
  ///
  /// In es, this message translates to:
  /// **'{type} (opcional)'**
  String saleBuyerNumberOptional(String type);

  /// No description provided for @saleBuyerOtherDocument.
  ///
  /// In es, this message translates to:
  /// **'Otro documento'**
  String get saleBuyerOtherDocument;

  /// No description provided for @saleBuyerLegalName.
  ///
  /// In es, this message translates to:
  /// **'Razón social'**
  String get saleBuyerLegalName;

  /// No description provided for @saleBuyerAddress.
  ///
  /// In es, this message translates to:
  /// **'Dirección (opcional)'**
  String get saleBuyerAddress;

  /// No description provided for @saleChange.
  ///
  /// In es, this message translates to:
  /// **'Vuelto'**
  String get saleChange;

  /// No description provided for @salePay.
  ///
  /// In es, this message translates to:
  /// **'Cobrar {amount}'**
  String salePay(String amount);

  /// No description provided for @salePaying.
  ///
  /// In es, this message translates to:
  /// **'Cobrando…'**
  String get salePaying;

  /// No description provided for @salePayError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cobrar. Inténtalo de nuevo.'**
  String get salePayError;

  /// No description provided for @saleNothingDue.
  ///
  /// In es, this message translates to:
  /// **'Lo ya pagado y el saldo a favor lo cubren todo: no hay nada que cobrar.'**
  String get saleNothingDue;

  /// No description provided for @saleCloseSettled.
  ///
  /// In es, this message translates to:
  /// **'Dar por cobrada'**
  String get saleCloseSettled;

  /// No description provided for @salePaid.
  ///
  /// In es, this message translates to:
  /// **'Cobrado.'**
  String get salePaid;

  /// No description provided for @saleTicketPrint.
  ///
  /// In es, this message translates to:
  /// **'Imprimir el ticket'**
  String get saleTicketPrint;

  /// No description provided for @ticketPrinting.
  ///
  /// In es, this message translates to:
  /// **'Imprimiendo…'**
  String get ticketPrinting;

  /// No description provided for @saleTicketPrintError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido imprimir el ticket. Comprueba que la impresora está encendida y conectada, y vuelve a intentarlo.'**
  String get saleTicketPrintError;

  /// No description provided for @saleTicketView.
  ///
  /// In es, this message translates to:
  /// **'Ver el ticket'**
  String get saleTicketView;

  /// No description provided for @saleTicketTitle.
  ///
  /// In es, this message translates to:
  /// **'Ticket'**
  String get saleTicketTitle;

  /// No description provided for @saleTicketBack.
  ///
  /// In es, this message translates to:
  /// **'Volver al cobro'**
  String get saleTicketBack;

  /// No description provided for @saleTicketLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido abrir el ticket.'**
  String get saleTicketLoadError;

  /// No description provided for @saleTicketEmail.
  ///
  /// In es, this message translates to:
  /// **'Email para enviar el ticket'**
  String get saleTicketEmail;

  /// No description provided for @saleTicketSend.
  ///
  /// In es, this message translates to:
  /// **'Enviar el ticket'**
  String get saleTicketSend;

  /// No description provided for @saleTicketWhatsapp.
  ///
  /// In es, this message translates to:
  /// **'Pasar el ticket por WhatsApp'**
  String get saleTicketWhatsapp;

  /// No description provided for @saleTicketWhatsappPhone.
  ///
  /// In es, this message translates to:
  /// **'WhatsApp, con el prefijo (+51…)'**
  String get saleTicketWhatsappPhone;

  /// No description provided for @saleTicketWhatsappOpened.
  ///
  /// In es, this message translates to:
  /// **'WhatsApp se ha abierto con el mensaje y el enlace al ticket: solo falta enviarlo.'**
  String get saleTicketWhatsappOpened;

  /// No description provided for @saleTicketWhatsappError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido abrir WhatsApp en este dispositivo.'**
  String get saleTicketWhatsappError;

  /// No description provided for @cashFailurePhone.
  ///
  /// In es, this message translates to:
  /// **'Falta el número de WhatsApp, con el prefijo del país.'**
  String get cashFailurePhone;

  /// No description provided for @saleTicketSending.
  ///
  /// In es, this message translates to:
  /// **'Enviando…'**
  String get saleTicketSending;

  /// No description provided for @saleTicketSent.
  ///
  /// In es, this message translates to:
  /// **'Enviado a {email}.'**
  String saleTicketSent(String email);

  /// No description provided for @saleTicketNotSent.
  ///
  /// In es, this message translates to:
  /// **'El correo a {email} no ha salido. Puedes reintentarlo.'**
  String saleTicketNotSent(String email);

  /// No description provided for @saleTicketError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido enviar. Inténtalo de nuevo.'**
  String get saleTicketError;

  /// No description provided for @cashFailureEmail.
  ///
  /// In es, this message translates to:
  /// **'Falta un email válido al que enviarlo.'**
  String get cashFailureEmail;

  /// No description provided for @clientsSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Nombre, teléfono o documento'**
  String get clientsSearchHint;

  /// No description provided for @clientsCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 {singular}} other{{count} {plural}}}'**
  String clientsCount(int count, String singular, String plural);

  /// No description provided for @clientsNone.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay {clients}.'**
  String clientsNone(String clients);

  /// No description provided for @clientsNotFound.
  ///
  /// In es, this message translates to:
  /// **'{none} con ese nombre, teléfono o documento.'**
  String clientsNotFound(String none);

  /// No description provided for @clientsMissingData.
  ///
  /// In es, this message translates to:
  /// **'Faltan datos'**
  String get clientsMissingData;

  /// No description provided for @clientsNextAppointment.
  ///
  /// In es, this message translates to:
  /// **'PRÓXIMA CITA'**
  String get clientsNextAppointment;

  /// No description provided for @clientsLastVisit.
  ///
  /// In es, this message translates to:
  /// **'ÚLTIMA VISITA'**
  String get clientsLastVisit;

  /// No description provided for @clientsNeverCame.
  ///
  /// In es, this message translates to:
  /// **'Aún no ha venido'**
  String get clientsNeverCame;

  /// No description provided for @clientsLoadMore.
  ///
  /// In es, this message translates to:
  /// **'Ver más'**
  String get clientsLoadMore;

  /// No description provided for @clientsLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se han podido cargar {theClients}.'**
  String clientsLoadError(String theClients);

  /// No description provided for @clientBack.
  ///
  /// In es, this message translates to:
  /// **'Volver a {clients}'**
  String clientBack(String clients);

  /// No description provided for @clientTabSummary.
  ///
  /// In es, this message translates to:
  /// **'Resumen'**
  String get clientTabSummary;

  /// No description provided for @clientTabClinical.
  ///
  /// In es, this message translates to:
  /// **'Ficha clínica'**
  String get clientTabClinical;

  /// No description provided for @clientTabPhotos.
  ///
  /// In es, this message translates to:
  /// **'Fotos'**
  String get clientTabPhotos;

  /// No description provided for @clientTabDocuments.
  ///
  /// In es, this message translates to:
  /// **'Documentos'**
  String get clientTabDocuments;

  /// No description provided for @clinicalAlerts.
  ///
  /// In es, this message translates to:
  /// **'ALERTAS'**
  String get clinicalAlerts;

  /// No description provided for @alertKindAllergy.
  ///
  /// In es, this message translates to:
  /// **'Alergia'**
  String get alertKindAllergy;

  /// No description provided for @alertKindContraindication.
  ///
  /// In es, this message translates to:
  /// **'Contraindicación'**
  String get alertKindContraindication;

  /// No description provided for @alertKindQuestionnaire.
  ///
  /// In es, this message translates to:
  /// **'De su cuestionario de salud'**
  String get alertKindQuestionnaire;

  /// No description provided for @alertAdd.
  ///
  /// In es, this message translates to:
  /// **'Anotar una alerta'**
  String get alertAdd;

  /// No description provided for @alertDescription.
  ///
  /// In es, this message translates to:
  /// **'Qué hay que tener en cuenta'**
  String get alertDescription;

  /// No description provided for @alertRemove.
  ///
  /// In es, this message translates to:
  /// **'Retirar'**
  String get alertRemove;

  /// No description provided for @alertRemoveAsk.
  ///
  /// In es, this message translates to:
  /// **'¿Retirarla? Deja de avisar, pero no se borra.'**
  String get alertRemoveAsk;

  /// No description provided for @clinicalSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get clinicalSave;

  /// No description provided for @clinicalSaveError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido guardar. Inténtalo de nuevo.'**
  String get clinicalSaveError;

  /// No description provided for @allergyAdd.
  ///
  /// In es, this message translates to:
  /// **'Anotar una prueba'**
  String get allergyAdd;

  /// No description provided for @allergyDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get allergyDate;

  /// No description provided for @allergySubstance.
  ///
  /// In es, this message translates to:
  /// **'Producto o sustancia'**
  String get allergySubstance;

  /// No description provided for @allergyResult.
  ///
  /// In es, this message translates to:
  /// **'Resultado'**
  String get allergyResult;

  /// No description provided for @clinicalQuestionnaire.
  ///
  /// In es, this message translates to:
  /// **'CUESTIONARIO DE SALUD'**
  String get clinicalQuestionnaire;

  /// No description provided for @questionnaireValid.
  ///
  /// In es, this message translates to:
  /// **'Vigente'**
  String get questionnaireValid;

  /// No description provided for @questionnaireValidUntil.
  ///
  /// In es, this message translates to:
  /// **'Vigente hasta el {date}'**
  String questionnaireValidUntil(String date);

  /// No description provided for @questionnaireExpired.
  ///
  /// In es, this message translates to:
  /// **'Caducado'**
  String get questionnaireExpired;

  /// No description provided for @questionnaireMissing.
  ///
  /// In es, this message translates to:
  /// **'Sin rellenar'**
  String get questionnaireMissing;

  /// No description provided for @clinicalNoAnswers.
  ///
  /// In es, this message translates to:
  /// **'Sin respuestas todavía.'**
  String get clinicalNoAnswers;

  /// No description provided for @clinicalNotes.
  ///
  /// In es, this message translates to:
  /// **'NOTAS DE SESIÓN'**
  String get clinicalNotes;

  /// No description provided for @clinicalNoNotes.
  ///
  /// In es, this message translates to:
  /// **'Ninguna todavía.'**
  String get clinicalNoNotes;

  /// No description provided for @noteUnfinished.
  ///
  /// In es, this message translates to:
  /// **'Sin terminar'**
  String get noteUnfinished;

  /// No description provided for @clinicalDocuments.
  ///
  /// In es, this message translates to:
  /// **'DOCUMENTOS FIRMADOS'**
  String get clinicalDocuments;

  /// No description provided for @clinicalNoDocuments.
  ///
  /// In es, this message translates to:
  /// **'Ninguno todavía.'**
  String get clinicalNoDocuments;

  /// No description provided for @documentOpen.
  ///
  /// In es, this message translates to:
  /// **'Ver'**
  String get documentOpen;

  /// No description provided for @documentUnsealed.
  ///
  /// In es, this message translates to:
  /// **'Sin cerrar'**
  String get documentUnsealed;

  /// No description provided for @documentValidUntil.
  ///
  /// In es, this message translates to:
  /// **'Vale hasta el {day}'**
  String documentValidUntil(String day);

  /// No description provided for @documentExpiredOn.
  ///
  /// In es, this message translates to:
  /// **'Caducó el {day}'**
  String documentExpiredOn(String day);

  /// No description provided for @visitConsentCovered.
  ///
  /// In es, this message translates to:
  /// **'No firmó en esta cita: seguía vigente el del {day}.'**
  String visitConsentCovered(String day);

  /// No description provided for @visitTitle.
  ///
  /// In es, this message translates to:
  /// **'Cita'**
  String get visitTitle;

  /// No description provided for @visitBack.
  ///
  /// In es, this message translates to:
  /// **'Volver a la ficha'**
  String get visitBack;

  /// No description provided for @visitGoTo.
  ///
  /// In es, this message translates to:
  /// **'Ir a la cita'**
  String get visitGoTo;

  /// No description provided for @visitLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cargar la cita.'**
  String get visitLoadError;

  /// No description provided for @visitWith.
  ///
  /// In es, this message translates to:
  /// **'con {name}'**
  String visitWith(String name);

  /// No description provided for @visitServiceNotDone.
  ///
  /// In es, this message translates to:
  /// **'No realizado'**
  String get visitServiceNotDone;

  /// No description provided for @visitReason.
  ///
  /// In es, this message translates to:
  /// **'«{reason}»'**
  String visitReason(String reason);

  /// No description provided for @visitClosedBy.
  ///
  /// In es, this message translates to:
  /// **'lo apuntó {name}, {when}'**
  String visitClosedBy(String name, String when);

  /// No description provided for @visitClosedAt.
  ///
  /// In es, this message translates to:
  /// **'apuntado el {when}'**
  String visitClosedAt(String when);

  /// No description provided for @visitServiceNothing.
  ///
  /// In es, this message translates to:
  /// **'De este servicio no hay nada apuntado.'**
  String get visitServiceNothing;

  /// No description provided for @visitConsent.
  ///
  /// In es, this message translates to:
  /// **'CONSENTIMIENTO'**
  String get visitConsent;

  /// No description provided for @visitConsentSigned.
  ///
  /// In es, this message translates to:
  /// **'Firmado el {day}'**
  String visitConsentSigned(String day);

  /// No description provided for @visitTreatmentAnswers.
  ///
  /// In es, this message translates to:
  /// **'PREGUNTAS DEL TRATAMIENTO'**
  String get visitTreatmentAnswers;

  /// No description provided for @visitNote.
  ///
  /// In es, this message translates to:
  /// **'NOTA DE SESIÓN'**
  String get visitNote;

  /// No description provided for @visitQuestionnaire.
  ///
  /// In es, this message translates to:
  /// **'CUESTIONARIO DE SALUD'**
  String get visitQuestionnaire;

  /// No description provided for @visitQuestionnaireFull.
  ///
  /// In es, this message translates to:
  /// **'Lo rellenó entero en esta cita.'**
  String get visitQuestionnaireFull;

  /// No description provided for @visitQuestionnaireNoChange.
  ///
  /// In es, this message translates to:
  /// **'Confirmó que nada había cambiado desde su último cuestionario.'**
  String get visitQuestionnaireNoChange;

  /// No description provided for @visitQuestionnaireNone.
  ///
  /// In es, this message translates to:
  /// **'En esta cita no se le pidió.'**
  String get visitQuestionnaireNone;

  /// No description provided for @visitCharge.
  ///
  /// In es, this message translates to:
  /// **'COBRO'**
  String get visitCharge;

  /// No description provided for @visitChargeNone.
  ///
  /// In es, this message translates to:
  /// **'No se ha cobrado nada de esta cita.'**
  String get visitChargeNone;

  /// No description provided for @visitChargeDeposit.
  ///
  /// In es, this message translates to:
  /// **'Adelanto'**
  String get visitChargeDeposit;

  /// No description provided for @documentClose.
  ///
  /// In es, this message translates to:
  /// **'Cerrar el documento'**
  String get documentClose;

  /// No description provided for @documentLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cargar el documento.'**
  String get documentLoadError;

  /// No description provided for @documentConsent.
  ///
  /// In es, this message translates to:
  /// **'Consentimiento'**
  String get documentConsent;

  /// No description provided for @documentQuestionnaire.
  ///
  /// In es, this message translates to:
  /// **'Cuestionario de salud'**
  String get documentQuestionnaire;

  /// No description provided for @documentWithGuardian.
  ///
  /// In es, this message translates to:
  /// **'firma también {name}'**
  String documentWithGuardian(String name);

  /// No description provided for @clinicalAllergies.
  ///
  /// In es, this message translates to:
  /// **'PRUEBAS DE ALERGIA'**
  String get clinicalAllergies;

  /// No description provided for @clinicalNoAllergies.
  ///
  /// In es, this message translates to:
  /// **'Ninguna anotada.'**
  String get clinicalNoAllergies;

  /// No description provided for @clientPhotosNone.
  ///
  /// In es, this message translates to:
  /// **'Aún no tiene fotos de sus sesiones.'**
  String get clientPhotosNone;

  /// No description provided for @clientPhotosNoneThen.
  ///
  /// In es, this message translates to:
  /// **'No se hicieron.'**
  String get clientPhotosNoneThen;

  /// No description provided for @clientPhotoClose.
  ///
  /// In es, this message translates to:
  /// **'Cerrar la foto'**
  String get clientPhotoClose;

  /// No description provided for @clientPhotoLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cargar la foto.'**
  String get clientPhotoLoadError;

  /// No description provided for @completeDataAction.
  ///
  /// In es, this message translates to:
  /// **'Completar sus datos'**
  String get completeDataAction;

  /// No description provided for @completeDataFirst.
  ///
  /// In es, this message translates to:
  /// **'Antes de que firme, completa su documento y su fecha de nacimiento.'**
  String get completeDataFirst;

  /// No description provided for @completeDataByReception.
  ///
  /// In es, this message translates to:
  /// **'Antes de que firme hay que completar su documento y su fecha de nacimiento. Lo hace recepción o quien la atiende.'**
  String get completeDataByReception;

  /// No description provided for @completeDataStillMissing.
  ///
  /// In es, this message translates to:
  /// **'Guardado. A su ficha le sigue faltando el documento o la fecha de nacimiento.'**
  String get completeDataStillMissing;

  /// No description provided for @completeDataError.
  ///
  /// In es, this message translates to:
  /// **'Sus datos están guardados, pero el paso de la cita no se ha podido cerrar. Ábrela de nuevo.'**
  String get completeDataError;

  /// No description provided for @clientEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get clientEdit;

  /// No description provided for @clientBook.
  ///
  /// In es, this message translates to:
  /// **'Nueva cita'**
  String get clientBook;

  /// No description provided for @clientBirthAge.
  ///
  /// In es, this message translates to:
  /// **'{date} · {age} años'**
  String clientBirthAge(String date, int age);

  /// No description provided for @clientMaintenanceAction.
  ///
  /// In es, this message translates to:
  /// **'Mantenimiento y derechos'**
  String get clientMaintenanceAction;

  /// No description provided for @clientMaintenanceClose.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get clientMaintenanceClose;

  /// No description provided for @clientGlanceVisits.
  ///
  /// In es, this message translates to:
  /// **'VISITAS'**
  String get clientGlanceVisits;

  /// No description provided for @clientGlanceLast.
  ///
  /// In es, this message translates to:
  /// **'ÚLTIMA VISITA'**
  String get clientGlanceLast;

  /// No description provided for @clientGlanceNever.
  ///
  /// In es, this message translates to:
  /// **'Nunca'**
  String get clientGlanceNever;

  /// No description provided for @clientGlanceNext.
  ///
  /// In es, this message translates to:
  /// **'PRÓXIMA CITA'**
  String get clientGlanceNext;

  /// No description provided for @clientGlanceNone.
  ///
  /// In es, this message translates to:
  /// **'Sin cita'**
  String get clientGlanceNone;

  /// No description provided for @clientGlanceCredit.
  ///
  /// In es, this message translates to:
  /// **'SALDO A FAVOR'**
  String get clientGlanceCredit;

  /// No description provided for @clientGlanceMissed.
  ///
  /// In es, this message translates to:
  /// **'FALTAS'**
  String get clientGlanceMissed;

  /// No description provided for @clientFormEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar sus datos'**
  String get clientFormEditTitle;

  /// No description provided for @clientFormClose.
  ///
  /// In es, this message translates to:
  /// **'Salir sin guardar'**
  String get clientFormClose;

  /// No description provided for @clientFormEssential.
  ///
  /// In es, this message translates to:
  /// **'LO IMPRESCINDIBLE'**
  String get clientFormEssential;

  /// No description provided for @clientFormName.
  ///
  /// In es, this message translates to:
  /// **'Nombre y apellidos'**
  String get clientFormName;

  /// No description provided for @clientFormNameMissing.
  ///
  /// In es, this message translates to:
  /// **'Escribe su nombre.'**
  String get clientFormNameMissing;

  /// No description provided for @clientFormPhone.
  ///
  /// In es, this message translates to:
  /// **'Teléfono'**
  String get clientFormPhone;

  /// No description provided for @clientFormPhoneHint.
  ///
  /// In es, this message translates to:
  /// **'987 654 321'**
  String get clientFormPhoneHint;

  /// No description provided for @clientFormPhoneInvalid.
  ///
  /// In es, this message translates to:
  /// **'No parece un teléfono. Si es de otro país, escríbelo con su prefijo: +34 600 000 000.'**
  String get clientFormPhoneInvalid;

  /// No description provided for @clientFormForServices.
  ///
  /// In es, this message translates to:
  /// **'PARA LOS SERVICIOS QUE LO PIDEN'**
  String get clientFormForServices;

  /// No description provided for @clientFormNumber.
  ///
  /// In es, this message translates to:
  /// **'Número de documento'**
  String get clientFormNumber;

  /// No description provided for @clientFormDocumentInvalid.
  ///
  /// In es, this message translates to:
  /// **'Ese número no vale para ese tipo de documento.'**
  String get clientFormDocumentInvalid;

  /// No description provided for @clientFormBirth.
  ///
  /// In es, this message translates to:
  /// **'Fecha de nacimiento'**
  String get clientFormBirth;

  /// No description provided for @clientFormBirthHint.
  ///
  /// In es, this message translates to:
  /// **'14/05/1994'**
  String get clientFormBirthHint;

  /// No description provided for @clientFormBirthInvalid.
  ///
  /// In es, this message translates to:
  /// **'Escríbela así: 14/05/1994.'**
  String get clientFormBirthInvalid;

  /// No description provided for @dayNotReal.
  ///
  /// In es, this message translates to:
  /// **'Esa fecha no existe.'**
  String get dayNotReal;

  /// No description provided for @dayFuture.
  ///
  /// In es, this message translates to:
  /// **'Esa fecha todavía no ha llegado.'**
  String get dayFuture;

  /// No description provided for @clientFormOptional.
  ///
  /// In es, this message translates to:
  /// **'SI QUIERES'**
  String get clientFormOptional;

  /// No description provided for @clientFormEmail.
  ///
  /// In es, this message translates to:
  /// **'Correo'**
  String get clientFormEmail;

  /// No description provided for @clientFormEmailInvalid.
  ///
  /// In es, this message translates to:
  /// **'Ese correo no parece válido.'**
  String get clientFormEmailInvalid;

  /// No description provided for @clientFormNotes.
  ///
  /// In es, this message translates to:
  /// **'Nota interna (no es clínica)'**
  String get clientFormNotes;

  /// No description provided for @clientFormTags.
  ///
  /// In es, this message translates to:
  /// **'ETIQUETAS'**
  String get clientFormTags;

  /// No description provided for @clientCreditTitle.
  ///
  /// In es, this message translates to:
  /// **'SALDO A FAVOR'**
  String get clientCreditTitle;

  /// No description provided for @clientNoCredit.
  ///
  /// In es, this message translates to:
  /// **'No tiene saldo a favor.'**
  String get clientNoCredit;

  /// No description provided for @clientCreditInvalid.
  ///
  /// In es, this message translates to:
  /// **'Ese importe no vale: no puede pasar del saldo que tiene.'**
  String get clientCreditInvalid;

  /// No description provided for @creditFromDeposit.
  ///
  /// In es, this message translates to:
  /// **'De un adelanto'**
  String get creditFromDeposit;

  /// No description provided for @creditFromUnperformed.
  ///
  /// In es, this message translates to:
  /// **'De un servicio que no se realizó'**
  String get creditFromUnperformed;

  /// No description provided for @creditFromVoid.
  ///
  /// In es, this message translates to:
  /// **'De una venta anulada o devuelta'**
  String get creditFromVoid;

  /// No description provided for @creditUsed.
  ///
  /// In es, this message translates to:
  /// **'Usado en una venta'**
  String get creditUsed;

  /// No description provided for @creditRefunded.
  ///
  /// In es, this message translates to:
  /// **'Devuelto en dinero'**
  String get creditRefunded;

  /// No description provided for @creditExpired.
  ///
  /// In es, this message translates to:
  /// **'Caducado'**
  String get creditExpired;

  /// No description provided for @creditRefundAction.
  ///
  /// In es, this message translates to:
  /// **'Devolver en dinero'**
  String get creditRefundAction;

  /// No description provided for @creditRefundAmount.
  ///
  /// In es, this message translates to:
  /// **'Importe'**
  String get creditRefundAmount;

  /// No description provided for @creditRefundTooMuch.
  ///
  /// In es, this message translates to:
  /// **'Más de lo que tiene'**
  String get creditRefundTooMuch;

  /// No description provided for @creditRefundConfirm.
  ///
  /// In es, this message translates to:
  /// **'Devolver'**
  String get creditRefundConfirm;

  /// No description provided for @creditRefundError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido devolver. Inténtalo de nuevo.'**
  String get creditRefundError;

  /// No description provided for @clientFormSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar {client}'**
  String clientFormSave(String client);

  /// No description provided for @clientFormSaveChanges.
  ///
  /// In es, this message translates to:
  /// **'Guardar los cambios'**
  String get clientFormSaveChanges;

  /// No description provided for @clientFormSaving.
  ///
  /// In es, this message translates to:
  /// **'Guardando…'**
  String get clientFormSaving;

  /// No description provided for @clientFormEnough.
  ///
  /// In es, this message translates to:
  /// **'Con el nombre y el teléfono basta.'**
  String get clientFormEnough;

  /// No description provided for @clientFormSaveError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido guardar. Inténtalo de nuevo.'**
  String get clientFormSaveError;

  /// No description provided for @clientFormDuplicatesTitle.
  ///
  /// In es, this message translates to:
  /// **'¿YA TIENE FICHA?'**
  String get clientFormDuplicatesTitle;

  /// No description provided for @clientFormDuplicatesBody.
  ///
  /// In es, this message translates to:
  /// **'Ya hay alguien con ese teléfono. Si es la misma persona, abre su ficha en vez de crear otra.'**
  String get clientFormDuplicatesBody;

  /// No description provided for @clientFormDuplicateOpen.
  ///
  /// In es, this message translates to:
  /// **'Es la misma persona: abrir su ficha'**
  String get clientFormDuplicateOpen;

  /// No description provided for @clientFormDuplicatesNote.
  ///
  /// In es, this message translates to:
  /// **'Dos personas pueden compartir teléfono: es un aviso, no impide guardar.'**
  String get clientFormDuplicatesNote;

  /// No description provided for @clientSince.
  ///
  /// In es, this message translates to:
  /// **'{client} desde {month}'**
  String clientSince(String client, String month);

  /// No description provided for @clientPhone.
  ///
  /// In es, this message translates to:
  /// **'TELÉFONO'**
  String get clientPhone;

  /// No description provided for @clientEmail.
  ///
  /// In es, this message translates to:
  /// **'CORREO'**
  String get clientEmail;

  /// No description provided for @clientDocument.
  ///
  /// In es, this message translates to:
  /// **'DOCUMENTO'**
  String get clientDocument;

  /// No description provided for @clientBirth.
  ///
  /// In es, this message translates to:
  /// **'NACIMIENTO'**
  String get clientBirth;

  /// No description provided for @clientNotes.
  ///
  /// In es, this message translates to:
  /// **'NOTA INTERNA'**
  String get clientNotes;

  /// No description provided for @clientMissingData.
  ///
  /// In es, this message translates to:
  /// **'A su ficha le falta el documento o la fecha de nacimiento. Se piden cuando un servicio los necesita.'**
  String get clientMissingData;

  /// No description provided for @clientGone.
  ///
  /// In es, this message translates to:
  /// **'Esta ficha ya no está disponible.'**
  String get clientGone;

  /// No description provided for @clientLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido preparar la tablet.'**
  String get clientLoadError;

  /// No description provided for @clientBlockError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cargar.'**
  String get clientBlockError;

  /// No description provided for @clientAlertsTitle.
  ///
  /// In es, this message translates to:
  /// **'ALERTAS DE SU FICHA'**
  String get clientAlertsTitle;

  /// No description provided for @clientNoAlerts.
  ///
  /// In es, this message translates to:
  /// **'Sin alertas en su ficha'**
  String get clientNoAlerts;

  /// No description provided for @clientAlertsHidden.
  ///
  /// In es, this message translates to:
  /// **'Tiene alertas en su ficha. Lo que dicen lo lee quien tiene permiso clínico.'**
  String get clientAlertsHidden;

  /// No description provided for @clientAttendanceTitle.
  ///
  /// In es, this message translates to:
  /// **'FALTAS'**
  String get clientAttendanceTitle;

  /// No description provided for @clientFaults.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Ninguna: nunca ha faltado ni cancelado tarde.} =1{1 vez no se presentó o canceló tarde.} other{{count} veces no se presentó o canceló tarde.}}'**
  String clientFaults(int count);

  /// No description provided for @clientDepositRequired.
  ///
  /// In es, this message translates to:
  /// **'Por sus faltas, su próxima cita pide adelanto.'**
  String get clientDepositRequired;

  /// No description provided for @clientAuthTitle.
  ///
  /// In es, this message translates to:
  /// **'LO QUE HA AUTORIZADO'**
  String get clientAuthTitle;

  /// No description provided for @authPrivacy.
  ///
  /// In es, this message translates to:
  /// **'Política de privacidad'**
  String get authPrivacy;

  /// No description provided for @authPhotos.
  ///
  /// In es, this message translates to:
  /// **'Fotos de sus sesiones'**
  String get authPhotos;

  /// No description provided for @authMarketing.
  ///
  /// In es, this message translates to:
  /// **'Recibir novedades y ofertas'**
  String get authMarketing;

  /// No description provided for @authPublicity.
  ///
  /// In es, this message translates to:
  /// **'Publicar su imagen'**
  String get authPublicity;

  /// No description provided for @authPrivacyInTablet.
  ///
  /// In es, this message translates to:
  /// **'Se le pide en la tablet cuando llega a una cita: la lee y la acepta ella.'**
  String get authPrivacyInTablet;

  /// No description provided for @authPhotosInTablet.
  ///
  /// In es, this message translates to:
  /// **'Se le pregunta en la tablet cuando llega a una cita con un servicio que pide fotos. Después, se puede cambiar aquí.'**
  String get authPhotosInTablet;

  /// No description provided for @authYes.
  ///
  /// In es, this message translates to:
  /// **'Sí'**
  String get authYes;

  /// No description provided for @authNo.
  ///
  /// In es, this message translates to:
  /// **'No'**
  String get authNo;

  /// No description provided for @authUnanswered.
  ///
  /// In es, this message translates to:
  /// **'Sin responder'**
  String get authUnanswered;

  /// No description provided for @myDayList.
  ///
  /// In es, this message translates to:
  /// **'TU DÍA'**
  String get myDayList;

  /// No description provided for @myDayToWrite.
  ///
  /// In es, this message translates to:
  /// **'POR ESCRIBIR'**
  String get myDayToWrite;

  /// No description provided for @myDaySchedule.
  ///
  /// In es, this message translates to:
  /// **'Mi horario'**
  String get myDaySchedule;

  /// No description provided for @ownScheduleCard.
  ///
  /// In es, this message translates to:
  /// **'TU HORARIO'**
  String get ownScheduleCard;

  /// No description provided for @ownScheduleToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy, {day}'**
  String ownScheduleToday(String day);

  /// No description provided for @ownScheduleRest.
  ///
  /// In es, this message translates to:
  /// **'Descanso'**
  String get ownScheduleRest;

  /// No description provided for @ownScheduleNone.
  ///
  /// In es, this message translates to:
  /// **'No tienes horario puesto en estos días.'**
  String get ownScheduleNone;

  /// No description provided for @ownScheduleAbout.
  ///
  /// In es, this message translates to:
  /// **'Tu horario y tus ausencias los lleva quien administra el centro.'**
  String get ownScheduleAbout;

  /// No description provided for @myDayNothingToWrite.
  ///
  /// In es, this message translates to:
  /// **'Todo al día.'**
  String get myDayNothingToWrite;

  /// No description provided for @myDayEmpty.
  ///
  /// In es, this message translates to:
  /// **'Hoy no tienes citas'**
  String get myDayEmpty;

  /// No description provided for @myDayEmptyHint.
  ///
  /// In es, this message translates to:
  /// **'En cuanto te reserven una, saldrá aquí.'**
  String get myDayEmptyHint;

  /// No description provided for @myDayNext.
  ///
  /// In es, this message translates to:
  /// **'A CONTINUACIÓN'**
  String get myDayNext;

  /// No description provided for @myDayProgress.
  ///
  /// In es, this message translates to:
  /// **'{done} de {total} hechos'**
  String myDayProgress(int done, int total);

  /// No description provided for @myDayOpen.
  ///
  /// In es, this message translates to:
  /// **'Abrir la cita'**
  String get myDayOpen;

  /// No description provided for @myDayLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cargar tu día.'**
  String get myDayLoadError;

  /// No description provided for @myMomentExpected.
  ///
  /// In es, this message translates to:
  /// **'Aún no ha llegado'**
  String get myMomentExpected;

  /// No description provided for @myMomentInReception.
  ///
  /// In es, this message translates to:
  /// **'Falta algo en recepción'**
  String get myMomentInReception;

  /// No description provided for @myMomentReady.
  ///
  /// In es, this message translates to:
  /// **'Puede pasar'**
  String get myMomentReady;

  /// No description provided for @myMomentInProgress.
  ///
  /// In es, this message translates to:
  /// **'En curso'**
  String get myMomentInProgress;

  /// No description provided for @myMomentNotesPending.
  ///
  /// In es, this message translates to:
  /// **'Faltan las notas'**
  String get myMomentNotesPending;

  /// No description provided for @myMomentPhotosPending.
  ///
  /// In es, this message translates to:
  /// **'Faltan las fotos de después'**
  String get myMomentPhotosPending;

  /// No description provided for @myMomentDone.
  ///
  /// In es, this message translates to:
  /// **'Finalizada'**
  String get myMomentDone;

  /// No description provided for @myMomentDropped.
  ///
  /// In es, this message translates to:
  /// **'No realizada'**
  String get myMomentDropped;

  /// No description provided for @sectionSettings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get sectionSettings;

  /// No description provided for @settingsGroupYou.
  ///
  /// In es, this message translates to:
  /// **'TÚ'**
  String get settingsGroupYou;

  /// No description provided for @settingsGroupCenter.
  ///
  /// In es, this message translates to:
  /// **'EL CENTRO'**
  String get settingsGroupCenter;

  /// No description provided for @settingsGroupRules.
  ///
  /// In es, this message translates to:
  /// **'REGLAS'**
  String get settingsGroupRules;

  /// No description provided for @settingsBusiness.
  ///
  /// In es, this message translates to:
  /// **'Datos del negocio'**
  String get settingsBusiness;

  /// No description provided for @settingsSchedule.
  ///
  /// In es, this message translates to:
  /// **'Horario'**
  String get settingsSchedule;

  /// No description provided for @scheduleWeek.
  ///
  /// In es, this message translates to:
  /// **'LA SEMANA'**
  String get scheduleWeek;

  /// No description provided for @scheduleDistinct.
  ///
  /// In es, this message translates to:
  /// **'DÍAS DISTINTOS'**
  String get scheduleDistinct;

  /// No description provided for @scheduleDistinctNone.
  ///
  /// In es, this message translates to:
  /// **'Ninguno por delante: el centro sigue su semana.'**
  String get scheduleDistinctNone;

  /// No description provided for @scheduleDistinctOpens.
  ///
  /// In es, this message translates to:
  /// **'Abre {hours}'**
  String scheduleDistinctOpens(String hours);

  /// No description provided for @scheduleDistinctShadowed.
  ///
  /// In es, this message translates to:
  /// **'Ese día hay un cierre, y manda el cierre.'**
  String get scheduleDistinctShadowed;

  /// No description provided for @scheduleDistinctRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get scheduleDistinctRemove;

  /// No description provided for @scheduleDistinctAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir un día distinto'**
  String get scheduleDistinctAdd;

  /// No description provided for @scheduleDistinctKindClosed.
  ///
  /// In es, this message translates to:
  /// **'Cierra'**
  String get scheduleDistinctKindClosed;

  /// No description provided for @scheduleDistinctKindHours.
  ///
  /// In es, this message translates to:
  /// **'Abre con otro horario'**
  String get scheduleDistinctKindHours;

  /// No description provided for @scheduleDistinctConfirm.
  ///
  /// In es, this message translates to:
  /// **'Añadir'**
  String get scheduleDistinctConfirm;

  /// No description provided for @scheduleFrom.
  ///
  /// In es, this message translates to:
  /// **'Desde'**
  String get scheduleFrom;

  /// No description provided for @scheduleTo.
  ///
  /// In es, this message translates to:
  /// **'Hasta'**
  String get scheduleTo;

  /// No description provided for @scheduleDay.
  ///
  /// In es, this message translates to:
  /// **'Día'**
  String get scheduleDay;

  /// No description provided for @scheduleReason.
  ///
  /// In es, this message translates to:
  /// **'Motivo (opcional)'**
  String get scheduleReason;

  /// No description provided for @scheduleHolidays.
  ///
  /// In es, this message translates to:
  /// **'FERIADOS'**
  String get scheduleHolidays;

  /// No description provided for @scheduleHolidaysNone.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay feriados cargados para {year}.'**
  String scheduleHolidaysNone(int year);

  /// No description provided for @scheduleHolidayOpen.
  ///
  /// In es, this message translates to:
  /// **'Abre como un {weekday}'**
  String scheduleHolidayOpen(String weekday);

  /// No description provided for @scheduleHolidayByClosure.
  ///
  /// In es, this message translates to:
  /// **'Cerrado por un cierre'**
  String get scheduleHolidayByClosure;

  /// No description provided for @scheduleClosed.
  ///
  /// In es, this message translates to:
  /// **'Cerrado'**
  String get scheduleClosed;

  /// No description provided for @scheduleOpensAt.
  ///
  /// In es, this message translates to:
  /// **'Hora de apertura'**
  String get scheduleOpensAt;

  /// No description provided for @scheduleClosesAt.
  ///
  /// In es, this message translates to:
  /// **'Hora de cierre'**
  String get scheduleClosesAt;

  /// No description provided for @scheduleAddSlot.
  ///
  /// In es, this message translates to:
  /// **'Añadir tramo'**
  String get scheduleAddSlot;

  /// No description provided for @scheduleRemoveSlot.
  ///
  /// In es, this message translates to:
  /// **'Quitar el tramo'**
  String get scheduleRemoveSlot;

  /// No description provided for @scheduleSlotInvalid.
  ///
  /// In es, this message translates to:
  /// **'Cada tramo cierra después de abrir, y dos tramos no pueden pisarse.'**
  String get scheduleSlotInvalid;

  /// No description provided for @scheduleCopy.
  ///
  /// In es, this message translates to:
  /// **'Copiar el {day} a los demás días abiertos'**
  String scheduleCopy(String day);

  /// No description provided for @scheduleAffectedInDays.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 cita ya reservada de esos días queda fuera del horario.} other{{count} citas ya reservadas de esos días quedan fuera del horario.}} No se cancelan solas: revísalas en la agenda.'**
  String scheduleAffectedInDays(int count);

  /// No description provided for @scheduleAffected.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 cita de las próximas dos semanas queda fuera del horario.} other{{count} citas de las próximas dos semanas quedan fuera del horario.}} No se cancelan solas: revísalas en la agenda.'**
  String scheduleAffected(int count);

  /// No description provided for @settingsTeam.
  ///
  /// In es, this message translates to:
  /// **'Equipo'**
  String get settingsTeam;

  /// No description provided for @teamCard.
  ///
  /// In es, this message translates to:
  /// **'QUIÉN TRABAJA AQUÍ'**
  String get teamCard;

  /// No description provided for @teamAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir a alguien'**
  String get teamAdd;

  /// No description provided for @teamNoPin.
  ///
  /// In es, this message translates to:
  /// **'Sin PIN'**
  String get teamNoPin;

  /// No description provided for @teamFormer.
  ///
  /// In es, this message translates to:
  /// **'Ya no trabaja aquí'**
  String get teamFormer;

  /// No description provided for @teamShowFormer.
  ///
  /// In es, this message translates to:
  /// **'Ver también a quien ya no trabaja aquí ({count})'**
  String teamShowFormer(int count);

  /// No description provided for @teamHideFormer.
  ///
  /// In es, this message translates to:
  /// **'Ocultar a quien ya no trabaja aquí'**
  String get teamHideFormer;

  /// No description provided for @teamNew.
  ///
  /// In es, this message translates to:
  /// **'NUEVA PERSONA'**
  String get teamNew;

  /// No description provided for @teamName.
  ///
  /// In es, this message translates to:
  /// **'Nombre y apellidos'**
  String get teamName;

  /// No description provided for @teamNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe su nombre.'**
  String get teamNameRequired;

  /// No description provided for @teamRoles.
  ///
  /// In es, this message translates to:
  /// **'Qué hace en el centro'**
  String get teamRoles;

  /// No description provided for @teamRolesRequired.
  ///
  /// In es, this message translates to:
  /// **'Tiene que atender o llevar algo del centro.'**
  String get teamRolesRequired;

  /// No description provided for @teamAttendsHint.
  ///
  /// In es, this message translates to:
  /// **'Hace servicios: se le pueden reservar y tiene su «Mi día».'**
  String get teamAttendsHint;

  /// No description provided for @teamDesk.
  ///
  /// In es, this message translates to:
  /// **'Qué lleva del centro'**
  String get teamDesk;

  /// No description provided for @teamDeskNone.
  ///
  /// In es, this message translates to:
  /// **'Nada'**
  String get teamDeskNone;

  /// No description provided for @teamDeskReceptionHint.
  ///
  /// In es, this message translates to:
  /// **'La agenda de todo el equipo, Preparar, las fichas y la caja.'**
  String get teamDeskReceptionHint;

  /// No description provided for @teamDeskAdminHint.
  ///
  /// In es, this message translates to:
  /// **'Todo lo de recepción y caja y, además, la configuración del centro, anular y devolver, y aprobar descuentos.'**
  String get teamDeskAdminHint;

  /// No description provided for @teamRoleProfessional.
  ///
  /// In es, this message translates to:
  /// **'Atiende'**
  String get teamRoleProfessional;

  /// No description provided for @teamRoleReception.
  ///
  /// In es, this message translates to:
  /// **'Recepción y caja'**
  String get teamRoleReception;

  /// No description provided for @teamRoleAdmin.
  ///
  /// In es, this message translates to:
  /// **'Administra'**
  String get teamRoleAdmin;

  /// No description provided for @teamAsProfessional.
  ///
  /// In es, this message translates to:
  /// **'Como profesional'**
  String get teamAsProfessional;

  /// No description provided for @teamColor.
  ///
  /// In es, this message translates to:
  /// **'Color en la agenda'**
  String get teamColor;

  /// No description provided for @teamLevel.
  ///
  /// In es, this message translates to:
  /// **'Nivel'**
  String get teamLevel;

  /// No description provided for @teamNoLevel.
  ///
  /// In es, this message translates to:
  /// **'Sin nivel'**
  String get teamNoLevel;

  /// No description provided for @teamLicense.
  ///
  /// In es, this message translates to:
  /// **'Número de colegiatura (opcional)'**
  String get teamLicense;

  /// No description provided for @teamPermissions.
  ///
  /// In es, this message translates to:
  /// **'Permisos'**
  String get teamPermissions;

  /// No description provided for @teamClinical.
  ///
  /// In es, this message translates to:
  /// **'Ve la ficha clínica'**
  String get teamClinical;

  /// No description provided for @teamClinicalHint.
  ///
  /// In es, this message translates to:
  /// **'Alergias, cuestionarios, notas de sesión, fotos y lo que firma la clienta.'**
  String get teamClinicalHint;

  /// No description provided for @teamDocuments.
  ///
  /// In es, this message translates to:
  /// **'Ve los documentos firmados'**
  String get teamDocuments;

  /// No description provided for @teamDocumentsHint.
  ///
  /// In es, this message translates to:
  /// **'Los consentimientos que firma la clienta antes de un servicio.'**
  String get teamDocumentsHint;

  /// No description provided for @teamScheduling.
  ///
  /// In es, this message translates to:
  /// **'Puede reservar y mover citas'**
  String get teamScheduling;

  /// No description provided for @teamSchedulingHint.
  ///
  /// In es, this message translates to:
  /// **'Sin esto, solo ve su agenda y atiende.'**
  String get teamSchedulingHint;

  /// No description provided for @teamData.
  ///
  /// In es, this message translates to:
  /// **'Sus datos'**
  String get teamData;

  /// No description provided for @teamPhone.
  ///
  /// In es, this message translates to:
  /// **'Teléfono'**
  String get teamPhone;

  /// No description provided for @teamEmail.
  ///
  /// In es, this message translates to:
  /// **'Correo'**
  String get teamEmail;

  /// No description provided for @teamEmailAdminHint.
  ///
  /// In es, this message translates to:
  /// **'Con él entra a administrar: ahí le llega la invitación.'**
  String get teamEmailAdminHint;

  /// No description provided for @teamEmailRequired.
  ///
  /// In es, this message translates to:
  /// **'Quien administra necesita un correo.'**
  String get teamEmailRequired;

  /// No description provided for @teamEmailInvalid.
  ///
  /// In es, this message translates to:
  /// **'Ese correo no parece válido.'**
  String get teamEmailInvalid;

  /// No description provided for @teamDocumentNumber.
  ///
  /// In es, this message translates to:
  /// **'Número de documento'**
  String get teamDocumentNumber;

  /// No description provided for @teamDocumentTypeMissing.
  ///
  /// In es, this message translates to:
  /// **'Marca qué documento es.'**
  String get teamDocumentTypeMissing;

  /// No description provided for @teamLeave.
  ///
  /// In es, this message translates to:
  /// **'Ya no trabaja aquí'**
  String get teamLeave;

  /// No description provided for @teamLeaveAsk.
  ///
  /// In es, this message translates to:
  /// **'Dejará de salir en la agenda y no podrá entrar. Su historial se queda, y se la puede volver a dar de alta.'**
  String get teamLeaveAsk;

  /// No description provided for @teamLeaveConfirm.
  ///
  /// In es, this message translates to:
  /// **'Sí, ya no trabaja aquí'**
  String get teamLeaveConfirm;

  /// No description provided for @teamRejoin.
  ///
  /// In es, this message translates to:
  /// **'Vuelve a trabajar aquí'**
  String get teamRejoin;

  /// No description provided for @teamPinCard.
  ///
  /// In es, this message translates to:
  /// **'PIN'**
  String get teamPinCard;

  /// No description provided for @teamPinMissing.
  ///
  /// In es, this message translates to:
  /// **'No puede entrar en la tablet.'**
  String get teamPinMissing;

  /// No description provided for @teamPinHas.
  ///
  /// In es, this message translates to:
  /// **'Tiene PIN'**
  String get teamPinHas;

  /// No description provided for @teamPinSet.
  ///
  /// In es, this message translates to:
  /// **'Si lo ha olvidado, ponle uno nuevo.'**
  String get teamPinSet;

  /// No description provided for @teamPinSaved.
  ///
  /// In es, this message translates to:
  /// **'PIN guardado.'**
  String get teamPinSaved;

  /// No description provided for @teamPinNew.
  ///
  /// In es, this message translates to:
  /// **'PIN nuevo'**
  String get teamPinNew;

  /// No description provided for @teamPinHint.
  ///
  /// In es, this message translates to:
  /// **'De 4 a 6 cifras.'**
  String get teamPinHint;

  /// No description provided for @teamPinSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar PIN'**
  String get teamPinSave;

  /// No description provided for @teamEmailTaken.
  ///
  /// In es, this message translates to:
  /// **'Ese correo ya lo usa otra persona para administrar un centro.'**
  String get teamEmailTaken;

  /// No description provided for @teamLastAdmin.
  ///
  /// In es, this message translates to:
  /// **'El centro no puede quedarse sin nadie que lo administre.'**
  String get teamLastAdmin;

  /// No description provided for @teamDocumentInvalid.
  ///
  /// In es, this message translates to:
  /// **'Ese número no vale para ese tipo de documento.'**
  String get teamDocumentInvalid;

  /// No description provided for @teamHasAppointments.
  ///
  /// In es, this message translates to:
  /// **'Tiene citas por delante. Muévelas a otra persona o cancélalas antes.'**
  String get teamHasAppointments;

  /// No description provided for @teamPinTaken.
  ///
  /// In es, this message translates to:
  /// **'Ese PIN ya lo tiene otra persona. Elige otro.'**
  String get teamPinTaken;

  /// No description provided for @teamLevelsCard.
  ///
  /// In es, this message translates to:
  /// **'NIVELES'**
  String get teamLevelsCard;

  /// No description provided for @teamLevelsHint.
  ///
  /// In es, this message translates to:
  /// **'Si el precio de un servicio depende de quién lo hace (junior, senior…), define aquí los niveles y dile a cada profesional el suyo. Si no, déjalo vacío.'**
  String get teamLevelsHint;

  /// No description provided for @teamLevelPeople.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Nadie lo tiene} =1{Lo tiene 1 persona} other{Lo tienen {count} personas}}'**
  String teamLevelPeople(int count);

  /// No description provided for @teamLevelRename.
  ///
  /// In es, this message translates to:
  /// **'Cambiar nombre'**
  String get teamLevelRename;

  /// No description provided for @teamLevelRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get teamLevelRemove;

  /// No description provided for @teamLevelNew.
  ///
  /// In es, this message translates to:
  /// **'Nivel nuevo'**
  String get teamLevelNew;

  /// No description provided for @teamLevelAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir'**
  String get teamLevelAdd;

  /// No description provided for @teamLevelNameTaken.
  ///
  /// In es, this message translates to:
  /// **'Ya hay un nivel con ese nombre.'**
  String get teamLevelNameTaken;

  /// No description provided for @teamLevelInUse.
  ///
  /// In es, this message translates to:
  /// **'Lo tiene alguien del equipo: cámbiale el nivel antes.'**
  String get teamLevelInUse;

  /// No description provided for @teamShiftsCard.
  ///
  /// In es, this message translates to:
  /// **'TURNOS'**
  String get teamShiftsCard;

  /// No description provided for @teamShiftsHint.
  ///
  /// In es, this message translates to:
  /// **'Si no todo el mundo trabaja todas las horas que abre el centro, define aquí los turnos («Mañana», «Tarde», «Partido»…) y arma con ellos el horario de cada profesional, en su ficha.'**
  String get teamShiftsHint;

  /// No description provided for @teamShiftChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get teamShiftChange;

  /// No description provided for @teamShiftRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get teamShiftRemove;

  /// No description provided for @teamShiftAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir un turno'**
  String get teamShiftAdd;

  /// No description provided for @teamShiftName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del turno'**
  String get teamShiftName;

  /// No description provided for @teamShiftNameTaken.
  ///
  /// In es, this message translates to:
  /// **'Ya hay un turno con ese nombre.'**
  String get teamShiftNameTaken;

  /// No description provided for @teamShiftInUse.
  ///
  /// In es, this message translates to:
  /// **'Está en el horario de alguien del equipo: cámbiaselo antes.'**
  String get teamShiftInUse;

  /// No description provided for @teamScheduleCard.
  ///
  /// In es, this message translates to:
  /// **'SU HORARIO'**
  String get teamScheduleCard;

  /// No description provided for @teamServicesCard.
  ///
  /// In es, this message translates to:
  /// **'QUÉ SERVICIOS HACE'**
  String get teamServicesCard;

  /// No description provided for @teamServicesHint.
  ///
  /// In es, this message translates to:
  /// **'Marca todos los suyos. Es lo mismo que elegirla en cada servicio del catálogo.'**
  String get teamServicesHint;

  /// No description provided for @teamServicesNone.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay servicios en el catálogo.'**
  String get teamServicesNone;

  /// No description provided for @teamScheduleNowCenter.
  ///
  /// In es, this message translates to:
  /// **'Ahora trabaja cuando abre el centro.'**
  String get teamScheduleNowCenter;

  /// No description provided for @teamScheduleNowOwn.
  ///
  /// In es, this message translates to:
  /// **'Ahora tiene un horario propio.'**
  String get teamScheduleNowOwn;

  /// No description provided for @teamScheduleNowNone.
  ///
  /// In es, this message translates to:
  /// **'Todavía no ha empezado.'**
  String get teamScheduleNowNone;

  /// No description provided for @teamScheduleNextCenter.
  ///
  /// In es, this message translates to:
  /// **'Desde el {day} trabajará cuando abra el centro.'**
  String teamScheduleNextCenter(String day);

  /// No description provided for @teamScheduleNextOwn.
  ///
  /// In es, this message translates to:
  /// **'Desde el {day} tendrá un horario propio.'**
  String teamScheduleNextOwn(String day);

  /// No description provided for @teamScheduleCenter.
  ///
  /// In es, this message translates to:
  /// **'El del centro'**
  String get teamScheduleCenter;

  /// No description provided for @teamScheduleOwn.
  ///
  /// In es, this message translates to:
  /// **'Uno propio'**
  String get teamScheduleOwn;

  /// No description provided for @teamScheduleNoShifts.
  ///
  /// In es, this message translates to:
  /// **'Para un horario propio hacen falta turnos: defínelos en «Equipo», debajo de los niveles.'**
  String get teamScheduleNoShifts;

  /// No description provided for @teamScheduleRepeats.
  ///
  /// In es, this message translates to:
  /// **'Se repite cada'**
  String get teamScheduleRepeats;

  /// No description provided for @teamScheduleWeeks.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 semana} other{{count} semanas}}'**
  String teamScheduleWeeks(int count);

  /// No description provided for @teamScheduleWeek.
  ///
  /// In es, this message translates to:
  /// **'Semana {number}'**
  String teamScheduleWeek(int number);

  /// No description provided for @teamScheduleFirstWeek.
  ///
  /// In es, this message translates to:
  /// **'Semana 1 · la del día en que empieza'**
  String get teamScheduleFirstWeek;

  /// No description provided for @teamScheduleFree.
  ///
  /// In es, this message translates to:
  /// **'Libre'**
  String get teamScheduleFree;

  /// No description provided for @teamScheduleNoDays.
  ///
  /// In es, this message translates to:
  /// **'Ponle un turno al menos a un día.'**
  String get teamScheduleNoDays;

  /// No description provided for @teamExceptionsCard.
  ///
  /// In es, this message translates to:
  /// **'AUSENCIAS Y CAMBIOS'**
  String get teamExceptionsCard;

  /// No description provided for @teamExceptionsNone.
  ///
  /// In es, this message translates to:
  /// **'Nada por delante: sigue su horario.'**
  String get teamExceptionsNone;

  /// No description provided for @teamExceptionAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir una ausencia o un cambio'**
  String get teamExceptionAdd;

  /// No description provided for @teamExceptionAway.
  ///
  /// In es, this message translates to:
  /// **'No viene'**
  String get teamExceptionAway;

  /// No description provided for @teamExceptionOtherShift.
  ///
  /// In es, this message translates to:
  /// **'Hace otro turno'**
  String get teamExceptionOtherShift;

  /// No description provided for @teamExceptionExtra.
  ///
  /// In es, this message translates to:
  /// **'Hace horas de más'**
  String get teamExceptionExtra;

  /// No description provided for @teamExceptionVacation.
  ///
  /// In es, this message translates to:
  /// **'Vacaciones'**
  String get teamExceptionVacation;

  /// No description provided for @teamExceptionLeave.
  ///
  /// In es, this message translates to:
  /// **'Permiso'**
  String get teamExceptionLeave;

  /// No description provided for @teamExceptionDayOff.
  ///
  /// In es, this message translates to:
  /// **'Día libre'**
  String get teamExceptionDayOff;

  /// No description provided for @teamExceptionShift.
  ///
  /// In es, this message translates to:
  /// **'Hace el turno {shift}'**
  String teamExceptionShift(String shift);

  /// No description provided for @teamExceptionExtraHours.
  ///
  /// In es, this message translates to:
  /// **'Horas de más: {hours}'**
  String teamExceptionExtraHours(String hours);

  /// No description provided for @teamExceptionExtraFrom.
  ///
  /// In es, this message translates to:
  /// **'De'**
  String get teamExceptionExtraFrom;

  /// No description provided for @teamExceptionExtraTo.
  ///
  /// In es, this message translates to:
  /// **'A'**
  String get teamExceptionExtraTo;

  /// No description provided for @teamExceptionExtraInvalid.
  ///
  /// In es, this message translates to:
  /// **'Tiene que acabar después de empezar.'**
  String get teamExceptionExtraInvalid;

  /// No description provided for @settingsResources.
  ///
  /// In es, this message translates to:
  /// **'Espacios y máquinas'**
  String get settingsResources;

  /// No description provided for @resourcesRoomsCard.
  ///
  /// In es, this message translates to:
  /// **'ESPACIOS'**
  String get resourcesRoomsCard;

  /// No description provided for @resourcesRoomsHint.
  ///
  /// In es, this message translates to:
  /// **'Donde se atiende: cabinas, sillones, consultorios. Un servicio que pide espacio solo se reserva si hay uno libre.'**
  String get resourcesRoomsHint;

  /// No description provided for @resourcesRoomNew.
  ///
  /// In es, this message translates to:
  /// **'Espacio nuevo'**
  String get resourcesRoomNew;

  /// No description provided for @resourcesEquipmentCard.
  ///
  /// In es, this message translates to:
  /// **'MÁQUINAS'**
  String get resourcesEquipmentCard;

  /// No description provided for @resourcesEquipmentHint.
  ///
  /// In es, this message translates to:
  /// **'Lo que se comparte entre cabinas: el láser, el HIFU. Dos citas no pueden usar la misma a la vez.'**
  String get resourcesEquipmentHint;

  /// No description provided for @resourcesEquipmentNew.
  ///
  /// In es, this message translates to:
  /// **'Máquina nueva'**
  String get resourcesEquipmentNew;

  /// No description provided for @settingsDocuments.
  ///
  /// In es, this message translates to:
  /// **'Documentos'**
  String get settingsDocuments;

  /// No description provided for @documentsEveryClientCard.
  ///
  /// In es, this message translates to:
  /// **'LO QUE ACEPTA CADA CLIENTA'**
  String get documentsEveryClientCard;

  /// No description provided for @documentsEveryClientHint.
  ///
  /// In es, this message translates to:
  /// **'Un texto de cada. Se le pregunta en la tablet la primera vez: la privacidad hay que aceptarla; a lo demás puede decir que no.'**
  String get documentsEveryClientHint;

  /// No description provided for @documentsConsentsCard.
  ///
  /// In es, this message translates to:
  /// **'CONSENTIMIENTOS'**
  String get documentsConsentsCard;

  /// No description provided for @documentsConsentsHint.
  ///
  /// In es, this message translates to:
  /// **'Lo que firma antes de un tratamiento. Cada servicio dice cuál pide.'**
  String get documentsConsentsHint;

  /// No description provided for @documentsAddConsent.
  ///
  /// In es, this message translates to:
  /// **'Añadir un consentimiento'**
  String get documentsAddConsent;

  /// No description provided for @documentsNewConsent.
  ///
  /// In es, this message translates to:
  /// **'Consentimiento nuevo'**
  String get documentsNewConsent;

  /// No description provided for @documentsOpen.
  ///
  /// In es, this message translates to:
  /// **'Abrir'**
  String get documentsOpen;

  /// No description provided for @consentValidityCard.
  ///
  /// In es, this message translates to:
  /// **'CADA CUÁNTO SE FIRMA'**
  String get consentValidityCard;

  /// No description provided for @consentEveryVisit.
  ///
  /// In es, this message translates to:
  /// **'En cada cita'**
  String get consentEveryVisit;

  /// No description provided for @consentEveryVisitDetail.
  ///
  /// In es, this message translates to:
  /// **'Se firma cada vez que viene a hacérselo.'**
  String get consentEveryVisitDetail;

  /// No description provided for @consentLasts.
  ///
  /// In es, this message translates to:
  /// **'Una vez, y vale un tiempo'**
  String get consentLasts;

  /// No description provided for @consentLastsDetail.
  ///
  /// In es, this message translates to:
  /// **'Se firma la primera vez. Mientras siga vigente no se vuelve a pedir para ese servicio.'**
  String get consentLastsDetail;

  /// No description provided for @consentLastsBefore.
  ///
  /// In es, this message translates to:
  /// **'Vale'**
  String get consentLastsBefore;

  /// No description provided for @consentMonths.
  ///
  /// In es, this message translates to:
  /// **'Meses'**
  String get consentMonths;

  /// No description provided for @consentLastsAfter.
  ///
  /// In es, this message translates to:
  /// **'desde el día en que se firma'**
  String get consentLastsAfter;

  /// No description provided for @consentMonthsRange.
  ///
  /// In es, this message translates to:
  /// **'De 1 a {max} meses.'**
  String consentMonthsRange(int max);

  /// No description provided for @consentValidityHint.
  ///
  /// In es, this message translates to:
  /// **'Lo siguen todos los servicios que piden este documento, desde la siguiente llegada.'**
  String get consentValidityHint;

  /// No description provided for @consentLastsMonths.
  ///
  /// In es, this message translates to:
  /// **'{months, plural, one{Vale 1 mes} other{Vale {months} meses}}'**
  String consentLastsMonths(int months);

  /// No description provided for @catalogConsentValidity.
  ///
  /// In es, this message translates to:
  /// **'Cada cuánto se firma lo dice su documento: {rule}. Se cambia en Ajustes › Documentos.'**
  String catalogConsentValidity(String rule);

  /// No description provided for @documentsAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir'**
  String get documentsAdd;

  /// No description provided for @documentsMissing.
  ///
  /// In es, this message translates to:
  /// **'No tienes. Sin él no se le pregunta.'**
  String get documentsMissing;

  /// No description provided for @documentsInUseVersion.
  ///
  /// In es, this message translates to:
  /// **'En uso · versión {number}'**
  String documentsInUseVersion(int number);

  /// No description provided for @documentsPublishedOn.
  ///
  /// In es, this message translates to:
  /// **'Publicada el {date}'**
  String documentsPublishedOn(String date);

  /// No description provided for @documentsUnpublishedSingle.
  ///
  /// In es, this message translates to:
  /// **'Aún no se le enseña a nadie'**
  String get documentsUnpublishedSingle;

  /// No description provided for @documentsUnpublishedConsent.
  ///
  /// In es, this message translates to:
  /// **'Aún no se puede pedir en un servicio'**
  String get documentsUnpublishedConsent;

  /// No description provided for @documentsTreatmentCard.
  ///
  /// In es, this message translates to:
  /// **'PREGUNTAS DE CADA TRATAMIENTO'**
  String get documentsTreatmentCard;

  /// No description provided for @documentsTreatmentHint.
  ///
  /// In es, this message translates to:
  /// **'Lo que se le pregunta antes de ese tratamiento. Cada servicio dice cuáles pide.'**
  String get documentsTreatmentHint;

  /// No description provided for @documentsHealthCard.
  ///
  /// In es, this message translates to:
  /// **'CUESTIONARIO DE SALUD'**
  String get documentsHealthCard;

  /// No description provided for @documentsHealthHint.
  ///
  /// In es, this message translates to:
  /// **'Su historia de salud. Lo rellena una vez y vale para todos los servicios que lo piden, hasta que toca renovarlo.'**
  String get documentsHealthHint;

  /// No description provided for @documentsAddTreatmentQuestions.
  ///
  /// In es, this message translates to:
  /// **'Añadir preguntas de un tratamiento'**
  String get documentsAddTreatmentQuestions;

  /// No description provided for @documentsNewTreatmentQuestions.
  ///
  /// In es, this message translates to:
  /// **'Preguntas de un tratamiento'**
  String get documentsNewTreatmentQuestions;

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

  /// No description provided for @documentDraftHintQuestions.
  ///
  /// In es, this message translates to:
  /// **'Cambia las preguntas con calma: la clienta no las ve hasta que lo publiques.'**
  String get documentDraftHintQuestions;

  /// No description provided for @documentIntro.
  ///
  /// In es, this message translates to:
  /// **'Introducción (opcional)'**
  String get documentIntro;

  /// No description provided for @questionLabel.
  ///
  /// In es, this message translates to:
  /// **'Pregunta {number}'**
  String questionLabel(int number);

  /// No description provided for @questionUnwritten.
  ///
  /// In es, this message translates to:
  /// **'Pregunta sin escribir'**
  String get questionUnwritten;

  /// No description provided for @questionOption.
  ///
  /// In es, this message translates to:
  /// **'Opción {number}'**
  String questionOption(int number);

  /// No description provided for @questionAddOption.
  ///
  /// In es, this message translates to:
  /// **'Añadir opción'**
  String get questionAddOption;

  /// No description provided for @questionRequired.
  ///
  /// In es, this message translates to:
  /// **'Hay que responderla para seguir'**
  String get questionRequired;

  /// No description provided for @questionRequiredShort.
  ///
  /// In es, this message translates to:
  /// **'Obligatoria'**
  String get questionRequiredShort;

  /// No description provided for @questionAlertHint.
  ///
  /// In es, this message translates to:
  /// **'Avisa en su ficha si responde:'**
  String get questionAlertHint;

  /// No description provided for @questionAlertSummary.
  ///
  /// In es, this message translates to:
  /// **'Avisa si responde: {answers}'**
  String questionAlertSummary(String answers);

  /// No description provided for @questionChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get questionChange;

  /// No description provided for @questionDone.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get questionDone;

  /// No description provided for @questionAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir una pregunta'**
  String get questionAdd;

  /// No description provided for @questionMoveUp.
  ///
  /// In es, this message translates to:
  /// **'Subir'**
  String get questionMoveUp;

  /// No description provided for @questionMoveDown.
  ///
  /// In es, this message translates to:
  /// **'Bajar'**
  String get questionMoveDown;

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

  /// No description provided for @answerChoiceOf.
  ///
  /// In es, this message translates to:
  /// **'Elegir una opción: {options}'**
  String answerChoiceOf(String options);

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

  /// No description provided for @documentsRetired.
  ///
  /// In es, this message translates to:
  /// **'Retirado'**
  String get documentsRetired;

  /// No description provided for @documentsRetiredCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 que ya no se usa} other{{count} que ya no se usan}}'**
  String documentsRetiredCount(int count);

  /// No description provided for @documentsFlagLibrary.
  ///
  /// In es, this message translates to:
  /// **'Texto nuevo de la plataforma'**
  String get documentsFlagLibrary;

  /// No description provided for @documentsFlagPending.
  ///
  /// In es, this message translates to:
  /// **'Cambios sin publicar'**
  String get documentsFlagPending;

  /// No description provided for @documentsChooseCard.
  ///
  /// In es, this message translates to:
  /// **'DE QUÉ PARTIR'**
  String get documentsChooseCard;

  /// No description provided for @documentsChooseHint.
  ///
  /// In es, this message translates to:
  /// **'Parte de un texto ya escrito y adáptalo, o empieza en blanco.'**
  String get documentsChooseHint;

  /// No description provided for @documentsUseThis.
  ///
  /// In es, this message translates to:
  /// **'Usar este'**
  String get documentsUseThis;

  /// No description provided for @documentsStartBlank.
  ///
  /// In es, this message translates to:
  /// **'Empezar en blanco'**
  String get documentsStartBlank;

  /// No description provided for @documentsNameTaken.
  ///
  /// In es, this message translates to:
  /// **'Ya hay otro documento de esa clase con ese nombre.'**
  String get documentsNameTaken;

  /// No description provided for @documentsInUseError.
  ///
  /// In es, this message translates to:
  /// **'Hay servicios que lo piden. Quítaselo en el catálogo, en «Qué pide» de cada servicio, antes de dejar de usarlo.'**
  String get documentsInUseError;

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

  /// No description provided for @templateFieldClientName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la clienta'**
  String get templateFieldClientName;

  /// No description provided for @templateFieldClientDocument.
  ///
  /// In es, this message translates to:
  /// **'Documento de la clienta'**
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

  /// No description provided for @documentLibraryUpdate.
  ///
  /// In es, this message translates to:
  /// **'La plataforma ha mejorado el texto del que partió este documento. Tráelo como borrador para revisarlo; el que está en uso no cambia hasta que publiques.'**
  String get documentLibraryUpdate;

  /// No description provided for @documentAdopt.
  ///
  /// In es, this message translates to:
  /// **'Traer el texto nuevo'**
  String get documentAdopt;

  /// No description provided for @documentAdopted.
  ///
  /// In es, this message translates to:
  /// **'Texto traído como borrador. Revísalo y publícalo cuando quieras.'**
  String get documentAdopted;

  /// No description provided for @documentCurrentCard.
  ///
  /// In es, this message translates to:
  /// **'EN USO'**
  String get documentCurrentCard;

  /// No description provided for @documentCurrentHint.
  ///
  /// In es, this message translates to:
  /// **'Versión {number}, publicada el {date}. Es la que ve la clienta.'**
  String documentCurrentHint(int number, String date);

  /// No description provided for @documentCurrentVersion.
  ///
  /// In es, this message translates to:
  /// **'Versión {number}. Es la que ve la clienta.'**
  String documentCurrentVersion(int number);

  /// No description provided for @documentDraftCard.
  ///
  /// In es, this message translates to:
  /// **'BORRADOR'**
  String get documentDraftCard;

  /// No description provided for @documentDraftHint.
  ///
  /// In es, this message translates to:
  /// **'Cambia el texto con calma: la clienta no lo ve hasta que lo publiques.'**
  String get documentDraftHint;

  /// No description provided for @documentName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del documento'**
  String get documentName;

  /// No description provided for @documentBody.
  ///
  /// In es, this message translates to:
  /// **'Texto'**
  String get documentBody;

  /// No description provided for @documentFieldsHint.
  ///
  /// In es, this message translates to:
  /// **'Se rellenan solos al enseñarlo. Toca uno para ponerlo donde está el cursor:'**
  String get documentFieldsHint;

  /// No description provided for @documentUndo.
  ///
  /// In es, this message translates to:
  /// **'Deshacer cambios'**
  String get documentUndo;

  /// No description provided for @documentSaveDraft.
  ///
  /// In es, this message translates to:
  /// **'Guardar borrador'**
  String get documentSaveDraft;

  /// No description provided for @documentDraftSaved.
  ///
  /// In es, this message translates to:
  /// **'Borrador guardado'**
  String get documentDraftSaved;

  /// No description provided for @documentValidated.
  ///
  /// In es, this message translates to:
  /// **'Lo ha validado el responsable sanitario o legal del centro.'**
  String get documentValidated;

  /// No description provided for @documentPublishHint.
  ///
  /// In es, this message translates to:
  /// **'Al publicar pasa a ser la versión {number}. Lo que ya se firmó o se respondió no cambia: guarda su versión. Queda apuntado quién lo confirmó.'**
  String documentPublishHint(int number);

  /// No description provided for @documentPublish.
  ///
  /// In es, this message translates to:
  /// **'Publicar'**
  String get documentPublish;

  /// No description provided for @documentPublished.
  ///
  /// In es, this message translates to:
  /// **'Publicado: es el que se enseña desde ahora.'**
  String get documentPublished;

  /// No description provided for @documentUseCard.
  ///
  /// In es, this message translates to:
  /// **'USO'**
  String get documentUseCard;

  /// No description provided for @documentNameAndUseCard.
  ///
  /// In es, this message translates to:
  /// **'NOMBRE Y USO'**
  String get documentNameAndUseCard;

  /// No description provided for @documentRetireHintSingle.
  ///
  /// In es, this message translates to:
  /// **'Si dejas de usarlo, ya no se le enseña a nadie. No borra nada: lo que ya se aceptó o se respondió se conserva.'**
  String get documentRetireHintSingle;

  /// No description provided for @documentRetireHintConsent.
  ///
  /// In es, this message translates to:
  /// **'Dejar de usarlo no borra nada: lo firmado se conserva. No se puede mientras un servicio lo pida.'**
  String get documentRetireHintConsent;

  /// No description provided for @documentRetiredNote.
  ///
  /// In es, this message translates to:
  /// **'Lo que se aceptó o se firmó con él se conserva.'**
  String get documentRetiredNote;

  /// No description provided for @documentRetire.
  ///
  /// In es, this message translates to:
  /// **'Dejar de usarlo'**
  String get documentRetire;

  /// No description provided for @documentRestore.
  ///
  /// In es, this message translates to:
  /// **'Volver a usarlo'**
  String get documentRestore;

  /// No description provided for @documentDiscardHint.
  ///
  /// In es, this message translates to:
  /// **'Nunca se ha publicado: nadie lo ha visto. Si no te sirve, descártalo y desaparece.'**
  String get documentDiscardHint;

  /// No description provided for @documentDiscard.
  ///
  /// In es, this message translates to:
  /// **'Descartar'**
  String get documentDiscard;

  /// No description provided for @documentDiscardAsk.
  ///
  /// In es, this message translates to:
  /// **'Se borra del todo y no se puede deshacer.'**
  String get documentDiscardAsk;

  /// No description provided for @documentDiscardConfirm.
  ///
  /// In es, this message translates to:
  /// **'Sí, descartar'**
  String get documentDiscardConfirm;

  /// No description provided for @documentPublishedError.
  ///
  /// In es, this message translates to:
  /// **'Ya se ha publicado, así que no se puede descartar: lo firmado con él se conserva. Puedes dejar de usarlo.'**
  String get documentPublishedError;

  /// No description provided for @notesCard.
  ///
  /// In es, this message translates to:
  /// **'NOTAS DE SESIÓN'**
  String get notesCard;

  /// No description provided for @notesHint.
  ///
  /// In es, this message translates to:
  /// **'Lo que la profesional apunta al terminar un servicio. Sin plantilla, la nota es un texto libre.'**
  String get notesHint;

  /// No description provided for @notesAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir una plantilla de notas'**
  String get notesAdd;

  /// No description provided for @notesNew.
  ///
  /// In es, this message translates to:
  /// **'Plantilla de notas nueva'**
  String get notesNew;

  /// No description provided for @notesFieldsCard.
  ///
  /// In es, this message translates to:
  /// **'QUÉ SE APUNTA'**
  String get notesFieldsCard;

  /// No description provided for @notesName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la plantilla'**
  String get notesName;

  /// No description provided for @notesRepeatedLabels.
  ///
  /// In es, this message translates to:
  /// **'Dos campos se llaman igual.'**
  String get notesRepeatedLabels;

  /// No description provided for @notesRetireHint.
  ///
  /// In es, this message translates to:
  /// **'Dejar de usarla no cambia las notas ya escritas. No se puede mientras un servicio la tenga.'**
  String get notesRetireHint;

  /// No description provided for @notesRetiredNote.
  ///
  /// In es, this message translates to:
  /// **'Ya no se usa. Las notas que se escribieron con ella se conservan.'**
  String get notesRetiredNote;

  /// No description provided for @notesRetire.
  ///
  /// In es, this message translates to:
  /// **'Dejar de usarla'**
  String get notesRetire;

  /// No description provided for @notesRestore.
  ///
  /// In es, this message translates to:
  /// **'Volver a usarla'**
  String get notesRestore;

  /// No description provided for @noteFieldLabel.
  ///
  /// In es, this message translates to:
  /// **'Campo {number}'**
  String noteFieldLabel(int number);

  /// No description provided for @noteFieldUnnamed.
  ///
  /// In es, this message translates to:
  /// **'Campo sin nombre'**
  String get noteFieldUnnamed;

  /// No description provided for @noteFieldAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir un campo'**
  String get noteFieldAdd;

  /// No description provided for @noteFieldText.
  ///
  /// In es, this message translates to:
  /// **'Texto'**
  String get noteFieldText;

  /// No description provided for @noteFieldNumber.
  ///
  /// In es, this message translates to:
  /// **'Número'**
  String get noteFieldNumber;

  /// No description provided for @noteFieldSelect.
  ///
  /// In es, this message translates to:
  /// **'Elegir de una lista'**
  String get noteFieldSelect;

  /// No description provided for @noteFieldSelectOf.
  ///
  /// In es, this message translates to:
  /// **'Elegir de una lista: {options}'**
  String noteFieldSelectOf(String options);

  /// No description provided for @noteFieldProductLot.
  ///
  /// In es, this message translates to:
  /// **'Producto y lote'**
  String get noteFieldProductLot;

  /// No description provided for @noteFieldRequired.
  ///
  /// In es, this message translates to:
  /// **'Hay que rellenarlo para terminar el servicio'**
  String get noteFieldRequired;

  /// No description provided for @noteFieldRequiredShort.
  ///
  /// In es, this message translates to:
  /// **'Obligatorio'**
  String get noteFieldRequiredShort;

  /// No description provided for @noteFieldFlawLabel.
  ///
  /// In es, this message translates to:
  /// **'Le falta el nombre.'**
  String get noteFieldFlawLabel;

  /// No description provided for @noteFieldFlawOptions.
  ///
  /// In es, this message translates to:
  /// **'Necesita sus opciones, escritas y distintas.'**
  String get noteFieldFlawOptions;

  /// No description provided for @skipReasonsCard.
  ///
  /// In es, this message translates to:
  /// **'CUANDO UN PASO DE LA CITA NO SE HACE'**
  String get skipReasonsCard;

  /// No description provided for @skipReasonsHint.
  ///
  /// In es, this message translates to:
  /// **'Si en una cita algo no se hace —no quiere fotos, no da tiempo a las notas—, quien atiende elige el motivo con un toque, sin escribir. Después lo ves en Informes, en «Cumplimiento».'**
  String get skipReasonsHint;

  /// No description provided for @skipReasonsAnyHint.
  ///
  /// In es, this message translates to:
  /// **'Salen siempre, sea cual sea el paso. Si ninguno encaja, se puede escribir otro.'**
  String get skipReasonsAnyHint;

  /// No description provided for @skipReasonsStepHint.
  ///
  /// In es, this message translates to:
  /// **'Salen solo al saltarse «{step}», junto a los de cualquier paso.'**
  String skipReasonsStepHint(String step);

  /// No description provided for @skipReasonNew.
  ///
  /// In es, this message translates to:
  /// **'Motivo nuevo'**
  String get skipReasonNew;

  /// No description provided for @skipReasonTaken.
  ///
  /// In es, this message translates to:
  /// **'Ese paso ya tiene un motivo con ese nombre.'**
  String get skipReasonTaken;

  /// No description provided for @skipStepAny.
  ///
  /// In es, this message translates to:
  /// **'Para cualquier paso'**
  String get skipStepAny;

  /// No description provided for @skipStepRegistration.
  ///
  /// In es, this message translates to:
  /// **'Datos de registro'**
  String get skipStepRegistration;

  /// No description provided for @skipStepPhotosBefore.
  ///
  /// In es, this message translates to:
  /// **'Fotos de antes'**
  String get skipStepPhotosBefore;

  /// No description provided for @skipStepSessionNotes.
  ///
  /// In es, this message translates to:
  /// **'Notas de sesión'**
  String get skipStepSessionNotes;

  /// No description provided for @skipStepPhotosAfter.
  ///
  /// In es, this message translates to:
  /// **'Fotos de después'**
  String get skipStepPhotosAfter;

  /// No description provided for @skipStepCount.
  ///
  /// In es, this message translates to:
  /// **'{step} · {count}'**
  String skipStepCount(String step, int count);

  /// No description provided for @skipReasonsSuggested.
  ///
  /// In es, this message translates to:
  /// **'Habituales:'**
  String get skipReasonsSuggested;

  /// No description provided for @skipSuggestDeclined.
  ///
  /// In es, this message translates to:
  /// **'Prefirió no hacerlo'**
  String get skipSuggestDeclined;

  /// No description provided for @skipSuggestNoTime.
  ///
  /// In es, this message translates to:
  /// **'No dio tiempo'**
  String get skipSuggestNoTime;

  /// No description provided for @skipSuggestNotNeeded.
  ///
  /// In es, this message translates to:
  /// **'No hacía falta esta vez'**
  String get skipSuggestNotNeeded;

  /// No description provided for @skipReasonsByStep.
  ///
  /// In es, this message translates to:
  /// **'Solo para un paso concreto'**
  String get skipReasonsByStep;

  /// No description provided for @skipReasonsByStepHint.
  ///
  /// In es, this message translates to:
  /// **'Los que solo tienen sentido al saltarse un paso en particular.'**
  String get skipReasonsByStepHint;

  /// No description provided for @skipReasonsByStepCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 motivo propio de un paso} other{{count} motivos propios de algún paso}}'**
  String skipReasonsByStepCount(int count);

  /// No description provided for @listSuggestionAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir «{name}»'**
  String listSuggestionAdd(String name);

  /// No description provided for @catalogRequiresSection.
  ///
  /// In es, this message translates to:
  /// **'Qué pide'**
  String get catalogRequiresSection;

  /// No description provided for @catalogRequiresHint.
  ///
  /// In es, this message translates to:
  /// **'Lo que hace falta de la clienta antes de empezar, y lo que se apunta al terminar.'**
  String get catalogRequiresHint;

  /// No description provided for @catalogRequiresRegistration.
  ///
  /// In es, this message translates to:
  /// **'Registro de la clienta'**
  String get catalogRequiresRegistration;

  /// No description provided for @catalogRequiresRegistrationHint.
  ///
  /// In es, this message translates to:
  /// **'Qué hay que saber de ella para reservárselo.'**
  String get catalogRequiresRegistrationHint;

  /// No description provided for @catalogRegistrationNone.
  ///
  /// In es, this message translates to:
  /// **'Sin registro'**
  String get catalogRegistrationNone;

  /// No description provided for @catalogRegistrationBasic.
  ///
  /// In es, this message translates to:
  /// **'Nombre y teléfono'**
  String get catalogRegistrationBasic;

  /// No description provided for @catalogRegistrationFull.
  ///
  /// In es, this message translates to:
  /// **'Registro completo'**
  String get catalogRegistrationFull;

  /// No description provided for @catalogRegistrationForced.
  ///
  /// In es, this message translates to:
  /// **'Con consentimiento hace falta el registro completo: documento y fecha de nacimiento.'**
  String get catalogRegistrationForced;

  /// No description provided for @catalogRequiresConsentHint.
  ///
  /// In es, this message translates to:
  /// **'Lo firma en cada cita antes de empezar.'**
  String get catalogRequiresConsentHint;

  /// No description provided for @catalogConsentNone.
  ///
  /// In es, this message translates to:
  /// **'Sin consentimiento'**
  String get catalogConsentNone;

  /// No description provided for @catalogRequiresNoConsents.
  ///
  /// In es, this message translates to:
  /// **'No tienes ningún consentimiento publicado. Se añaden en Documentos.'**
  String get catalogRequiresNoConsents;

  /// No description provided for @catalogRequiresHealthHint.
  ///
  /// In es, this message translates to:
  /// **'Responde el del centro y, si las tiene, las preguntas de este tratamiento.'**
  String get catalogRequiresHealthHint;

  /// No description provided for @catalogHealthNone.
  ///
  /// In es, this message translates to:
  /// **'No lo pide'**
  String get catalogHealthNone;

  /// No description provided for @catalogHealthOnly.
  ///
  /// In es, this message translates to:
  /// **'Solo el del centro'**
  String get catalogHealthOnly;

  /// No description provided for @catalogHealthWith.
  ///
  /// In es, this message translates to:
  /// **'El del centro + preguntas de «{name}»'**
  String catalogHealthWith(String name);

  /// No description provided for @catalogRequiresNoHealth.
  ///
  /// In es, this message translates to:
  /// **'El centro no tiene un cuestionario de salud publicado: el paso saldría vacío. Se añade en Documentos.'**
  String get catalogRequiresNoHealth;

  /// No description provided for @catalogRequiresPhotos.
  ///
  /// In es, this message translates to:
  /// **'Fotos de la sesión'**
  String get catalogRequiresPhotos;

  /// No description provided for @catalogRequiresPhotosHint.
  ///
  /// In es, this message translates to:
  /// **'De antes y de después.'**
  String get catalogRequiresPhotosHint;

  /// No description provided for @catalogPhotosNone.
  ///
  /// In es, this message translates to:
  /// **'No'**
  String get catalogPhotosNone;

  /// No description provided for @catalogPhotosRecommended.
  ///
  /// In es, this message translates to:
  /// **'Recomendadas'**
  String get catalogPhotosRecommended;

  /// No description provided for @catalogPhotosRequired.
  ///
  /// In es, this message translates to:
  /// **'Obligatorias'**
  String get catalogPhotosRequired;

  /// No description provided for @catalogRequiresNotesHint.
  ///
  /// In es, this message translates to:
  /// **'Lo que la profesional apunta al terminar.'**
  String get catalogRequiresNotesHint;

  /// No description provided for @catalogNotesFree.
  ///
  /// In es, this message translates to:
  /// **'Texto libre'**
  String get catalogNotesFree;

  /// No description provided for @settingsBookingRules.
  ///
  /// In es, this message translates to:
  /// **'Citas y reservas'**
  String get settingsBookingRules;

  /// No description provided for @bookingRulesCard.
  ///
  /// In es, this message translates to:
  /// **'RESERVAS Y FALTAS'**
  String get bookingRulesCard;

  /// No description provided for @bookingRulesSlot.
  ///
  /// In es, this message translates to:
  /// **'Cada cuánto puede empezar una cita'**
  String get bookingRulesSlot;

  /// No description provided for @bookingRulesSlotHint.
  ///
  /// In es, this message translates to:
  /// **'Los huecos que se proponen al reservar van de tanto en tanto. Las citas ya reservadas no se mueven.'**
  String get bookingRulesSlotHint;

  /// No description provided for @bookingRulesMinutes.
  ///
  /// In es, this message translates to:
  /// **'{minutes} min'**
  String bookingRulesMinutes(int minutes);

  /// No description provided for @bookingRulesLate.
  ///
  /// In es, this message translates to:
  /// **'Cancelar a tiempo'**
  String get bookingRulesLate;

  /// No description provided for @bookingRulesLateHint.
  ///
  /// In es, this message translates to:
  /// **'Cancelar o cambiar la cita con menos antelación cuenta como cancelación tardía. Con 0, nunca cuenta.'**
  String get bookingRulesLateHint;

  /// No description provided for @bookingRulesLateHours.
  ///
  /// In es, this message translates to:
  /// **'Horas de antelación'**
  String get bookingRulesLateHours;

  /// No description provided for @bookingRulesHold.
  ///
  /// In es, this message translates to:
  /// **'Citas que esperan su adelanto'**
  String get bookingRulesHold;

  /// No description provided for @bookingRulesHoldHint.
  ///
  /// In es, this message translates to:
  /// **'Cuánto se le guarda el hueco a una cita mientras no se paga su adelanto.'**
  String get bookingRulesHoldHint;

  /// No description provided for @bookingRulesHoldHours.
  ///
  /// In es, this message translates to:
  /// **'Horas que se guarda'**
  String get bookingRulesHoldHours;

  /// No description provided for @bookingRulesNoShow.
  ///
  /// In es, this message translates to:
  /// **'Pedir adelanto a quien falta'**
  String get bookingRulesNoShow;

  /// No description provided for @bookingRulesNoShowHint.
  ///
  /// In es, this message translates to:
  /// **'A la clienta que acumula faltas o cancelaciones tardías sin justificar se le pide adelanto aunque el servicio no lo pida.'**
  String get bookingRulesNoShowHint;

  /// No description provided for @bookingRulesNoShowCount.
  ///
  /// In es, this message translates to:
  /// **'Con cuántas'**
  String get bookingRulesNoShowCount;

  /// No description provided for @bookingRulesNoShowMonths.
  ///
  /// In es, this message translates to:
  /// **'En los últimos meses'**
  String get bookingRulesNoShowMonths;

  /// No description provided for @bookingRulesDepositFixed.
  ///
  /// In es, this message translates to:
  /// **'Un importe'**
  String get bookingRulesDepositFixed;

  /// No description provided for @bookingRulesDepositPercent.
  ///
  /// In es, this message translates to:
  /// **'Un porcentaje'**
  String get bookingRulesDepositPercent;

  /// No description provided for @bookingRulesDepositAmount.
  ///
  /// In es, this message translates to:
  /// **'Importe'**
  String get bookingRulesDepositAmount;

  /// No description provided for @bookingRulesDepositShare.
  ///
  /// In es, this message translates to:
  /// **'Porcentaje de la cita'**
  String get bookingRulesDepositShare;

  /// No description provided for @bookingRulesNoShowIncomplete.
  ///
  /// In es, this message translates to:
  /// **'Para encenderla hace falta decir con cuántas, en cuántos meses (hasta 60) y qué adelanto se pide.'**
  String get bookingRulesNoShowIncomplete;

  /// No description provided for @bookingRulesReminders.
  ///
  /// In es, this message translates to:
  /// **'Recordar las citas'**
  String get bookingRulesReminders;

  /// No description provided for @bookingRulesRemindersHint.
  ///
  /// In es, this message translates to:
  /// **'El día antes de la cita, a esa hora, sale el recordatorio por correo.'**
  String get bookingRulesRemindersHint;

  /// No description provided for @questionnaireRulesCard.
  ///
  /// In es, this message translates to:
  /// **'CUESTIONARIO DE SALUD'**
  String get questionnaireRulesCard;

  /// No description provided for @questionnaireRulesHint.
  ///
  /// In es, this message translates to:
  /// **'Durante ese tiempo, en cada visita la clienta solo confirma si algo ha cambiado. Pasado el plazo lo rellena entero de nuevo.'**
  String get questionnaireRulesHint;

  /// No description provided for @questionnaireRulesMonths.
  ///
  /// In es, this message translates to:
  /// **'Meses que vale'**
  String get questionnaireRulesMonths;

  /// No description provided for @resourceBlocksCard.
  ///
  /// In es, this message translates to:
  /// **'BLOQUEOS'**
  String get resourceBlocksCard;

  /// No description provided for @resourceBlocksHint.
  ///
  /// In es, this message translates to:
  /// **'Para unos días o unas horas: una cabina en obras, una máquina en revisión. Mientras dura, no se reserva nada que lo necesite.'**
  String get resourceBlocksHint;

  /// No description provided for @resourceBlockAdd.
  ///
  /// In es, this message translates to:
  /// **'Bloquear un espacio o una máquina'**
  String get resourceBlockAdd;

  /// No description provided for @resourceBlockAt.
  ///
  /// In es, this message translates to:
  /// **'A las'**
  String get resourceBlockAt;

  /// No description provided for @resourceBlockInvalid.
  ///
  /// In es, this message translates to:
  /// **'Tiene que acabar después de empezar.'**
  String get resourceBlockInvalid;

  /// No description provided for @resourceBlockConfirm.
  ///
  /// In es, this message translates to:
  /// **'Bloquear'**
  String get resourceBlockConfirm;

  /// No description provided for @resourceBlockRoomGone.
  ///
  /// In es, this message translates to:
  /// **'Un espacio que ya no está'**
  String get resourceBlockRoomGone;

  /// No description provided for @resourceBlockEquipmentGone.
  ///
  /// In es, this message translates to:
  /// **'Una máquina que ya no está'**
  String get resourceBlockEquipmentGone;

  /// No description provided for @resourceBlockAffected.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 cita ya reservada de esos días queda sobre un bloqueo o fuera de horario.} other{{count} citas ya reservadas de esos días quedan sobre un bloqueo o fuera de horario.}} No se cancelan solas: revísalas en la agenda.'**
  String resourceBlockAffected(int count);

  /// No description provided for @resourcesNameTaken.
  ///
  /// In es, this message translates to:
  /// **'Ya hay otro con ese nombre.'**
  String get resourcesNameTaken;

  /// No description provided for @resourcesInUse.
  ///
  /// In es, this message translates to:
  /// **'Lo necesita algún servicio que se ofrece: cámbialo antes en su ficha.'**
  String get resourcesInUse;

  /// No description provided for @settingsCatalog.
  ///
  /// In es, this message translates to:
  /// **'Catálogo'**
  String get settingsCatalog;

  /// No description provided for @catalogServices.
  ///
  /// In es, this message translates to:
  /// **'Servicios'**
  String get catalogServices;

  /// No description provided for @catalogProducts.
  ///
  /// In es, this message translates to:
  /// **'Productos'**
  String get catalogProducts;

  /// No description provided for @catalogBasicsCard.
  ///
  /// In es, this message translates to:
  /// **'LO ESENCIAL'**
  String get catalogBasicsCard;

  /// No description provided for @catalogNewService.
  ///
  /// In es, this message translates to:
  /// **'Nuevo servicio'**
  String get catalogNewService;

  /// No description provided for @catalogNewProduct.
  ///
  /// In es, this message translates to:
  /// **'Nuevo producto'**
  String get catalogNewProduct;

  /// No description provided for @catalogAddService.
  ///
  /// In es, this message translates to:
  /// **'Añadir un servicio'**
  String get catalogAddService;

  /// No description provided for @catalogAddProduct.
  ///
  /// In es, this message translates to:
  /// **'Añadir un producto'**
  String get catalogAddProduct;

  /// No description provided for @catalogFirstService.
  ///
  /// In es, this message translates to:
  /// **'Añadir el primer servicio'**
  String get catalogFirstService;

  /// No description provided for @catalogFirstProduct.
  ///
  /// In es, this message translates to:
  /// **'Añadir el primer producto'**
  String get catalogFirstProduct;

  /// No description provided for @catalogEmptyServicesTitle.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay servicios'**
  String get catalogEmptyServicesTitle;

  /// No description provided for @catalogEmptyServicesBody.
  ///
  /// In es, this message translates to:
  /// **'Añade lo que hace el centro, con su precio y lo que dura. En cuanto tenga quién lo haga, se puede reservar.'**
  String get catalogEmptyServicesBody;

  /// No description provided for @catalogEmptyProductsTitle.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay productos'**
  String get catalogEmptyProductsTitle;

  /// No description provided for @catalogEmptyProductsBody.
  ///
  /// In es, this message translates to:
  /// **'Añade lo que vende el centro, con su precio, para cobrarlo en la caja.'**
  String get catalogEmptyProductsBody;

  /// No description provided for @catalogServicesCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin servicios} =1{1 servicio} other{{count} servicios}}'**
  String catalogServicesCount(int count);

  /// No description provided for @catalogProductsCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin productos} =1{1 producto} other{{count} productos}}'**
  String catalogProductsCount(int count);

  /// No description provided for @catalogSearchServices.
  ///
  /// In es, this message translates to:
  /// **'Buscar un servicio'**
  String get catalogSearchServices;

  /// No description provided for @catalogSearchProducts.
  ///
  /// In es, this message translates to:
  /// **'Buscar un producto'**
  String get catalogSearchProducts;

  /// No description provided for @catalogSearchNone.
  ///
  /// In es, this message translates to:
  /// **'Nada con «{text}».'**
  String catalogSearchNone(String text);

  /// No description provided for @catalogCategoryEdit.
  ///
  /// In es, this message translates to:
  /// **'Cambiar la categoría {name}'**
  String catalogCategoryEdit(String name);

  /// No description provided for @catalogCategoryName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la categoría'**
  String get catalogCategoryName;

  /// No description provided for @catalogCategoryRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar la categoría'**
  String get catalogCategoryRemove;

  /// No description provided for @catalogCategoryKeep.
  ///
  /// In es, this message translates to:
  /// **'Para quitarla, pasa antes lo que tiene a otra categoría, o retíralo.'**
  String get catalogCategoryKeep;

  /// No description provided for @catalogCategoryAdd.
  ///
  /// In es, this message translates to:
  /// **'Nueva categoría'**
  String get catalogCategoryAdd;

  /// No description provided for @catalogCategoryCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear'**
  String get catalogCategoryCreate;

  /// No description provided for @catalogCategoryRequired.
  ///
  /// In es, this message translates to:
  /// **'Elige su categoría.'**
  String get catalogCategoryRequired;

  /// No description provided for @catalogCategoryCreateFirst.
  ///
  /// In es, this message translates to:
  /// **'Escribe su categoría y pulsa Crear.'**
  String get catalogCategoryCreateFirst;

  /// No description provided for @catalogCategoryFirstHint.
  ///
  /// In es, this message translates to:
  /// **'Las categorías ordenan el catálogo: «Faciales», «Manos y pies», «Cabello».'**
  String get catalogCategoryFirstHint;

  /// No description provided for @catalogMoreHint.
  ///
  /// In es, this message translates to:
  /// **'Guárdalo y podrás ponerle variantes, tiempos, adelanto y lo que pide.'**
  String get catalogMoreHint;

  /// No description provided for @catalogSumNoVariants.
  ///
  /// In es, this message translates to:
  /// **'Sin variantes'**
  String get catalogSumNoVariants;

  /// No description provided for @catalogSumSamePrice.
  ///
  /// In es, this message translates to:
  /// **'El mismo para todo el equipo'**
  String get catalogSumSamePrice;

  /// No description provided for @catalogSumOwnPrices.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 precio distinto} other{{count} precios distintos}}'**
  String catalogSumOwnPrices(int count);

  /// No description provided for @catalogSumPhased.
  ///
  /// In es, this message translates to:
  /// **'Por fases, {minutes} min'**
  String catalogSumPhased(int minutes);

  /// No description provided for @catalogSumCleanup.
  ///
  /// In es, this message translates to:
  /// **'limpieza de {minutes} min'**
  String catalogSumCleanup(int minutes);

  /// No description provided for @catalogSumMinDays.
  ///
  /// In es, this message translates to:
  /// **'{days, plural, =1{1 día entre sesiones} other{{days} días entre sesiones}}'**
  String catalogSumMinDays(int days);

  /// No description provided for @catalogSumDepositPercent.
  ///
  /// In es, this message translates to:
  /// **'{value} % del precio'**
  String catalogSumDepositPercent(String value);

  /// No description provided for @catalogSumNoResources.
  ///
  /// In es, this message translates to:
  /// **'No ocupa espacio ni máquinas'**
  String get catalogSumNoResources;

  /// No description provided for @catalogSumOr.
  ///
  /// In es, this message translates to:
  /// **'o'**
  String get catalogSumOr;

  /// No description provided for @catalogSumNothing.
  ///
  /// In es, this message translates to:
  /// **'No pide nada'**
  String get catalogSumNothing;

  /// No description provided for @catalogShowRetired.
  ///
  /// In es, this message translates to:
  /// **'Ver también lo que ya no se ofrece ({count})'**
  String catalogShowRetired(int count);

  /// No description provided for @catalogHideRetired.
  ///
  /// In es, this message translates to:
  /// **'Ocultar lo que ya no se ofrece'**
  String get catalogHideRetired;

  /// No description provided for @catalogRetired.
  ///
  /// In es, this message translates to:
  /// **'Retirado'**
  String get catalogRetired;

  /// No description provided for @catalogNoCategory.
  ///
  /// In es, this message translates to:
  /// **'Sin categoría'**
  String get catalogNoCategory;

  /// No description provided for @catalogCategoryNew.
  ///
  /// In es, this message translates to:
  /// **'Categoría nueva'**
  String get catalogCategoryNew;

  /// No description provided for @catalogRowMinutes.
  ///
  /// In es, this message translates to:
  /// **'{minutes} min'**
  String catalogRowMinutes(int minutes);

  /// No description provided for @catalogRowPhased.
  ///
  /// In es, this message translates to:
  /// **'Por fases'**
  String get catalogRowPhased;

  /// No description provided for @catalogRowVariants.
  ///
  /// In es, this message translates to:
  /// **'Con variantes'**
  String get catalogRowVariants;

  /// No description provided for @catalogName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get catalogName;

  /// No description provided for @catalogNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Ponle un nombre.'**
  String get catalogNameRequired;

  /// No description provided for @catalogCategory.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get catalogCategory;

  /// No description provided for @catalogPrice.
  ///
  /// In es, this message translates to:
  /// **'Precio ({symbol})'**
  String catalogPrice(String symbol);

  /// No description provided for @catalogPriceInvalid.
  ///
  /// In es, this message translates to:
  /// **'Escribe el precio: 120 o 120,50.'**
  String get catalogPriceInvalid;

  /// No description provided for @catalogDuration.
  ///
  /// In es, this message translates to:
  /// **'Duración (minutos)'**
  String get catalogDuration;

  /// No description provided for @catalogDurationInvalid.
  ///
  /// In es, this message translates to:
  /// **'Di cuánto dura, en minutos.'**
  String get catalogDurationInvalid;

  /// No description provided for @catalogPhased.
  ///
  /// In es, this message translates to:
  /// **'Va por fases: {minutes} minutos en total.'**
  String catalogPhased(int minutes);

  /// No description provided for @catalogVariants.
  ///
  /// In es, this message translates to:
  /// **'Tiene variantes: {names}.'**
  String catalogVariants(String names);

  /// No description provided for @catalogWho.
  ///
  /// In es, this message translates to:
  /// **'Quién lo hace'**
  String get catalogWho;

  /// No description provided for @catalogWhoHint.
  ///
  /// In es, this message translates to:
  /// **'Solo con quien marques se puede reservar.'**
  String get catalogWhoHint;

  /// No description provided for @catalogWhoNone.
  ///
  /// In es, this message translates to:
  /// **'Sin nadie marcado, este servicio no se puede reservar.'**
  String get catalogWhoNone;

  /// No description provided for @catalogNote.
  ///
  /// In es, this message translates to:
  /// **'Nota interna (opcional)'**
  String get catalogNote;

  /// No description provided for @catalogRetire.
  ///
  /// In es, this message translates to:
  /// **'Retirar del catálogo'**
  String get catalogRetire;

  /// No description provided for @catalogOfferAgain.
  ///
  /// In es, this message translates to:
  /// **'Volver a ofrecer'**
  String get catalogOfferAgain;

  /// No description provided for @catalogVariantsSection.
  ///
  /// In es, this message translates to:
  /// **'Variantes'**
  String get catalogVariantsSection;

  /// No description provided for @catalogVariantsHint.
  ///
  /// In es, this message translates to:
  /// **'Si el mismo servicio se hace en zonas o tamaños distintos (axilas, piernas completas; corto, largo), cada variante lleva su duración y su precio. Al reservar se elige una.'**
  String get catalogVariantsHint;

  /// No description provided for @catalogVariantAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir una variante'**
  String get catalogVariantAdd;

  /// No description provided for @catalogVariantName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la variante'**
  String get catalogVariantName;

  /// No description provided for @catalogVariantSameDuration.
  ///
  /// In es, this message translates to:
  /// **'Vacía: la del servicio.'**
  String get catalogVariantSameDuration;

  /// No description provided for @catalogVariantSamePrice.
  ///
  /// In es, this message translates to:
  /// **'Vacío: el del servicio.'**
  String get catalogVariantSamePrice;

  /// No description provided for @catalogVariantInherits.
  ///
  /// In es, this message translates to:
  /// **'Como el servicio'**
  String get catalogVariantInherits;

  /// No description provided for @catalogPricesSection.
  ///
  /// In es, this message translates to:
  /// **'Precio según quién lo hace'**
  String get catalogPricesSection;

  /// No description provided for @catalogPricesHint.
  ///
  /// In es, this message translates to:
  /// **'El precio del servicio vale para todo el mundo. Aquí se le pone otro a un nivel o a una persona concreta; el de la persona manda sobre el de su nivel.'**
  String get catalogPricesHint;

  /// No description provided for @catalogPricesByLevel.
  ///
  /// In es, this message translates to:
  /// **'Por nivel'**
  String get catalogPricesByLevel;

  /// No description provided for @catalogPricesByPerson.
  ///
  /// In es, this message translates to:
  /// **'Por persona'**
  String get catalogPricesByPerson;

  /// No description provided for @catalogPricesNoOne.
  ///
  /// In es, this message translates to:
  /// **'Marca arriba quién lo hace y guarda: saldrán aquí.'**
  String get catalogPricesNoOne;

  /// No description provided for @catalogPricesBase.
  ///
  /// In es, this message translates to:
  /// **'{price} · el del servicio'**
  String catalogPricesBase(String price);

  /// No description provided for @catalogTimingSection.
  ///
  /// In es, this message translates to:
  /// **'Tiempos'**
  String get catalogTimingSection;

  /// No description provided for @catalogTimingFlow.
  ///
  /// In es, this message translates to:
  /// **'Cómo transcurre'**
  String get catalogTimingFlow;

  /// No description provided for @catalogTimingStraight.
  ///
  /// In es, this message translates to:
  /// **'De un tirón'**
  String get catalogTimingStraight;

  /// No description provided for @catalogTimingPhased.
  ///
  /// In es, this message translates to:
  /// **'Por fases'**
  String get catalogTimingPhased;

  /// No description provided for @catalogTimingPhasedHint.
  ///
  /// In es, this message translates to:
  /// **'Mientras algo actúa (un tinte, una mascarilla), quien atiende queda libre para otra cita. Se empieza y se acaba trabajando.'**
  String get catalogTimingPhasedHint;

  /// No description provided for @catalogPhaseWork.
  ///
  /// In es, this message translates to:
  /// **'Trabajo'**
  String get catalogPhaseWork;

  /// No description provided for @catalogPhaseWait.
  ///
  /// In es, this message translates to:
  /// **'Espera'**
  String get catalogPhaseWait;

  /// No description provided for @catalogPhaseMinutes.
  ///
  /// In es, this message translates to:
  /// **'Minutos'**
  String get catalogPhaseMinutes;

  /// No description provided for @catalogPhaseAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir fase'**
  String get catalogPhaseAdd;

  /// No description provided for @catalogPhasesTotal.
  ///
  /// In es, this message translates to:
  /// **'En total: {minutes} minutos'**
  String catalogPhasesTotal(int minutes);

  /// No description provided for @catalogPhasesInvalid.
  ///
  /// In es, this message translates to:
  /// **'Cada fase necesita sus minutos, y la primera y la última son de trabajo.'**
  String get catalogPhasesInvalid;

  /// No description provided for @catalogCleanup.
  ///
  /// In es, this message translates to:
  /// **'Limpieza después (minutos)'**
  String get catalogCleanup;

  /// No description provided for @catalogCleanupHint.
  ///
  /// In es, this message translates to:
  /// **'Deja ocupados el espacio y la máquina. 0 si no hace falta.'**
  String get catalogCleanupHint;

  /// No description provided for @catalogCleanupInvalid.
  ///
  /// In es, this message translates to:
  /// **'De 0 a 240 minutos.'**
  String get catalogCleanupInvalid;

  /// No description provided for @catalogCleanupBusy.
  ///
  /// In es, this message translates to:
  /// **'También ocupa a quien atiende'**
  String get catalogCleanupBusy;

  /// No description provided for @catalogCleanupBusyHint.
  ///
  /// In es, this message translates to:
  /// **'Si no, mientras se limpia puede empezar otra cita.'**
  String get catalogCleanupBusyHint;

  /// No description provided for @catalogMinDays.
  ///
  /// In es, this message translates to:
  /// **'Días entre sesiones (opcional)'**
  String get catalogMinDays;

  /// No description provided for @catalogMinDaysHint.
  ///
  /// In es, this message translates to:
  /// **'Reservar antes avisa, no lo impide.'**
  String get catalogMinDaysHint;

  /// No description provided for @catalogMinDaysInvalid.
  ///
  /// In es, this message translates to:
  /// **'De 1 día en adelante, o vacío.'**
  String get catalogMinDaysInvalid;

  /// No description provided for @catalogDepositSection.
  ///
  /// In es, this message translates to:
  /// **'Adelanto'**
  String get catalogDepositSection;

  /// No description provided for @catalogDepositHint.
  ///
  /// In es, this message translates to:
  /// **'Lo que se pide al reservar este servicio para guardar la hora.'**
  String get catalogDepositHint;

  /// No description provided for @catalogDepositNone.
  ///
  /// In es, this message translates to:
  /// **'Sin adelanto'**
  String get catalogDepositNone;

  /// No description provided for @catalogDepositFixed.
  ///
  /// In es, this message translates to:
  /// **'Un importe'**
  String get catalogDepositFixed;

  /// No description provided for @catalogDepositPercent.
  ///
  /// In es, this message translates to:
  /// **'Un porcentaje'**
  String get catalogDepositPercent;

  /// No description provided for @catalogDepositAmount.
  ///
  /// In es, this message translates to:
  /// **'Importe ({symbol})'**
  String catalogDepositAmount(String symbol);

  /// No description provided for @catalogDepositShare.
  ///
  /// In es, this message translates to:
  /// **'Porcentaje (%)'**
  String get catalogDepositShare;

  /// No description provided for @catalogDepositAmountInvalid.
  ///
  /// In es, this message translates to:
  /// **'Un importe mayor que cero.'**
  String get catalogDepositAmountInvalid;

  /// No description provided for @catalogDepositShareInvalid.
  ///
  /// In es, this message translates to:
  /// **'Más de 0 y hasta 100.'**
  String get catalogDepositShareInvalid;

  /// No description provided for @catalogResourcesSection.
  ///
  /// In es, this message translates to:
  /// **'Dónde y con qué'**
  String get catalogResourcesSection;

  /// No description provided for @catalogRooms.
  ///
  /// In es, this message translates to:
  /// **'Dónde se hace'**
  String get catalogRooms;

  /// No description provided for @catalogRoomsHint.
  ///
  /// In es, this message translates to:
  /// **'En cualquiera de los marcados que esté libre. Sin ninguno, no ocupa espacio.'**
  String get catalogRoomsHint;

  /// No description provided for @catalogRoomsNone.
  ///
  /// In es, this message translates to:
  /// **'El centro no tiene espacios dados de alta: este servicio no ocupa ninguno.'**
  String get catalogRoomsNone;

  /// No description provided for @catalogEquipment.
  ///
  /// In es, this message translates to:
  /// **'Qué necesita'**
  String get catalogEquipment;

  /// No description provided for @catalogEquipmentHint.
  ///
  /// In es, this message translates to:
  /// **'Todas las marcadas a la vez: dos citas no pueden compartirlas.'**
  String get catalogEquipmentHint;

  /// No description provided for @catalogEquipmentNone.
  ///
  /// In es, this message translates to:
  /// **'El centro no tiene máquinas dadas de alta.'**
  String get catalogEquipmentNone;

  /// No description provided for @catalogNameTaken.
  ///
  /// In es, this message translates to:
  /// **'Ya hay otro con ese nombre en esa categoría.'**
  String get catalogNameTaken;

  /// No description provided for @catalogCategoryInUse.
  ///
  /// In es, this message translates to:
  /// **'Tiene servicios o productos dentro: quítalos o cámbialos de categoría antes.'**
  String get catalogCategoryInUse;

  /// No description provided for @businessCard.
  ///
  /// In es, this message translates to:
  /// **'EL NEGOCIO'**
  String get businessCard;

  /// No description provided for @businessContactCard.
  ///
  /// In es, this message translates to:
  /// **'DÓNDE ESTÁ Y CÓMO LLAMAR'**
  String get businessContactCard;

  /// No description provided for @businessAddress.
  ///
  /// In es, this message translates to:
  /// **'Dirección'**
  String get businessAddress;

  /// No description provided for @businessAddressHint.
  ///
  /// In es, this message translates to:
  /// **'Sale en los recordatorios de cita.'**
  String get businessAddressHint;

  /// No description provided for @businessPhone.
  ///
  /// In es, this message translates to:
  /// **'Teléfono'**
  String get businessPhone;

  /// No description provided for @businessWhatsapp.
  ///
  /// In es, this message translates to:
  /// **'WhatsApp'**
  String get businessWhatsapp;

  /// No description provided for @businessWhatsappHint.
  ///
  /// In es, this message translates to:
  /// **'Con el prefijo del país, empezando por +.'**
  String get businessWhatsappHint;

  /// No description provided for @businessWhatsappInvalid.
  ///
  /// In es, this message translates to:
  /// **'Le falta el prefijo del país, con su +.'**
  String get businessWhatsappInvalid;

  /// No description provided for @businessTradeName.
  ///
  /// In es, this message translates to:
  /// **'Nombre comercial'**
  String get businessTradeName;

  /// No description provided for @businessTradeNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Hace falta un nombre'**
  String get businessTradeNameRequired;

  /// No description provided for @businessLegalName.
  ///
  /// In es, this message translates to:
  /// **'Razón social'**
  String get businessLegalName;

  /// No description provided for @businessTaxIdGeneric.
  ///
  /// In es, this message translates to:
  /// **'Documento del contribuyente'**
  String get businessTaxIdGeneric;

  /// No description provided for @businessRegime.
  ///
  /// In es, this message translates to:
  /// **'Régimen tributario'**
  String get businessRegime;

  /// No description provided for @businessRegimeHint.
  ///
  /// In es, this message translates to:
  /// **'Decide qué comprobantes puede dar la caja.'**
  String get businessRegimeHint;

  /// No description provided for @businessType.
  ///
  /// In es, this message translates to:
  /// **'A qué se dedica'**
  String get businessType;

  /// No description provided for @businessTypeHint.
  ///
  /// In es, this message translates to:
  /// **'Puede ser más de una cosa: marca todas las que haga el centro.'**
  String get businessTypeHint;

  /// No description provided for @businessTaxIdInvalid.
  ///
  /// In es, this message translates to:
  /// **'Revisa el número: no tiene el formato de un {name}.'**
  String businessTaxIdInvalid(String name);

  /// No description provided for @businessTaxIdTaken.
  ///
  /// In es, this message translates to:
  /// **'Ese {name} ya lo tiene registrado otro centro.'**
  String businessTaxIdTaken(String name);

  /// No description provided for @settingsAccount.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta'**
  String get settingsAccount;

  /// No description provided for @settingsCash.
  ///
  /// In es, this message translates to:
  /// **'Caja y métodos de pago'**
  String get settingsCash;

  /// No description provided for @settingsSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get settingsSave;

  /// No description provided for @settingsSaved.
  ///
  /// In es, this message translates to:
  /// **'Guardado'**
  String get settingsSaved;

  /// No description provided for @unsavedTitle.
  ///
  /// In es, this message translates to:
  /// **'Hay cambios sin guardar'**
  String get unsavedTitle;

  /// No description provided for @unsavedBody.
  ///
  /// In es, this message translates to:
  /// **'Si sales ahora, se pierde lo que has cambiado.'**
  String get unsavedBody;

  /// No description provided for @unsavedStay.
  ///
  /// In es, this message translates to:
  /// **'Seguir aquí'**
  String get unsavedStay;

  /// No description provided for @unsavedLeave.
  ///
  /// In es, this message translates to:
  /// **'Salir sin guardar'**
  String get unsavedLeave;

  /// No description provided for @settingsSaveError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido guardar. Inténtalo de nuevo.'**
  String get settingsSaveError;

  /// No description provided for @settingsLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cargar.'**
  String get settingsLoadError;

  /// No description provided for @settingsInvalid.
  ///
  /// In es, this message translates to:
  /// **'Esos valores no valen. Revísalos.'**
  String get settingsInvalid;

  /// No description provided for @cashSettingsMethods.
  ///
  /// In es, this message translates to:
  /// **'CON QUÉ SE PUEDE PAGAR'**
  String get cashSettingsMethods;

  /// No description provided for @cashSettingsMethodsHint.
  ///
  /// In es, this message translates to:
  /// **'Tiene que quedar al menos uno: el centro ha de poder cobrar.'**
  String get cashSettingsMethodsHint;

  /// No description provided for @cashSettingsMethodsOrder.
  ///
  /// In es, this message translates to:
  /// **'La caja los ofrece en este orden.'**
  String get cashSettingsMethodsOrder;

  /// No description provided for @cashSettingsFeeNone.
  ///
  /// In es, this message translates to:
  /// **'Sin comisión'**
  String get cashSettingsFeeNone;

  /// No description provided for @cashSettingsFee.
  ///
  /// In es, this message translates to:
  /// **'Comisión {fee}'**
  String cashSettingsFee(String fee);

  /// No description provided for @cashSettingsFeePercent.
  ///
  /// In es, this message translates to:
  /// **'{percent} %'**
  String cashSettingsFeePercent(String percent);

  /// No description provided for @cashSettingsFeeFixed.
  ///
  /// In es, this message translates to:
  /// **'{amount} por cobro'**
  String cashSettingsFeeFixed(String amount);

  /// No description provided for @cashSettingsFeeChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get cashSettingsFeeChange;

  /// No description provided for @cashSettingsFeeHint.
  ///
  /// In es, this message translates to:
  /// **'Lo que tu proveedor te descuenta de cada cobro, con sus impuestos. La clienta paga lo mismo.'**
  String get cashSettingsFeeHint;

  /// No description provided for @cashSettingsFeePercentLabel.
  ///
  /// In es, this message translates to:
  /// **'Porcentaje'**
  String get cashSettingsFeePercentLabel;

  /// No description provided for @cashSettingsFeePercentInvalid.
  ///
  /// In es, this message translates to:
  /// **'De 0 a {max}'**
  String cashSettingsFeePercentInvalid(String max);

  /// No description provided for @cashSettingsFeeFixedLabel.
  ///
  /// In es, this message translates to:
  /// **'Fijo por cobro (opcional)'**
  String get cashSettingsFeeFixedLabel;

  /// No description provided for @cashSettingsFeeFixedInvalid.
  ///
  /// In es, this message translates to:
  /// **'Escribe un importe, o déjalo vacío.'**
  String get cashSettingsFeeFixedInvalid;

  /// No description provided for @cashSettingsFeeExample.
  ///
  /// In es, this message translates to:
  /// **'De un cobro de {amount} te llegan {received}.'**
  String cashSettingsFeeExample(String amount, String received);

  /// No description provided for @cashSettingsFeeExampleNone.
  ///
  /// In es, this message translates to:
  /// **'Sin comisión: te llega todo lo que cobras.'**
  String get cashSettingsFeeExampleNone;

  /// No description provided for @listMoveUp.
  ///
  /// In es, this message translates to:
  /// **'Subir {name}'**
  String listMoveUp(String name);

  /// No description provided for @listMoveDown.
  ///
  /// In es, this message translates to:
  /// **'Bajar {name}'**
  String listMoveDown(String name);

  /// No description provided for @cashSettingsDiscount.
  ///
  /// In es, this message translates to:
  /// **'Descuento que recepción aplica sola'**
  String get cashSettingsDiscount;

  /// No description provided for @cashSettingsDiscountHint.
  ///
  /// In es, this message translates to:
  /// **'Por encima lo aprueba administración con su PIN.'**
  String get cashSettingsDiscountHint;

  /// No description provided for @cashSettingsDiscountLabel.
  ///
  /// In es, this message translates to:
  /// **'Hasta'**
  String get cashSettingsDiscountLabel;

  /// No description provided for @cashSettingsPercentInvalid.
  ///
  /// In es, this message translates to:
  /// **'De 0 a 100'**
  String get cashSettingsPercentInvalid;

  /// No description provided for @cashSettingsLate.
  ///
  /// In es, this message translates to:
  /// **'El adelanto, si cancela tarde o no viene'**
  String get cashSettingsLate;

  /// No description provided for @cashSettingsLateRetain.
  ///
  /// In es, this message translates to:
  /// **'Se lo queda el centro'**
  String get cashSettingsLateRetain;

  /// No description provided for @cashSettingsLateCredit.
  ///
  /// In es, this message translates to:
  /// **'Pasa a saldo a favor'**
  String get cashSettingsLateCredit;

  /// No description provided for @cashSettingsCredit.
  ///
  /// In es, this message translates to:
  /// **'El saldo a favor'**
  String get cashSettingsCredit;

  /// No description provided for @cashSettingsCreditForever.
  ///
  /// In es, this message translates to:
  /// **'No caduca'**
  String get cashSettingsCreditForever;

  /// No description provided for @cashSettingsCreditExpires.
  ///
  /// In es, this message translates to:
  /// **'Caduca'**
  String get cashSettingsCreditExpires;

  /// No description provided for @cashSettingsMonths.
  ///
  /// In es, this message translates to:
  /// **'Meses'**
  String get cashSettingsMonths;

  /// No description provided for @cashSettingsMonthsRange.
  ///
  /// In es, this message translates to:
  /// **'De 1 a {max}'**
  String cashSettingsMonthsRange(int max);

  /// No description provided for @ticketPrinterCard.
  ///
  /// In es, this message translates to:
  /// **'IMPRESORA DE TICKETS'**
  String get ticketPrinterCard;

  /// No description provided for @ticketPrinterHint.
  ///
  /// In es, this message translates to:
  /// **'Una impresora térmica de rollo en el mostrador. Con ella, el ticket se imprime desde la caja.'**
  String get ticketPrinterHint;

  /// No description provided for @ticketPrinterNone.
  ///
  /// In es, this message translates to:
  /// **'Sin impresora'**
  String get ticketPrinterNone;

  /// No description provided for @ticketPrinterRoll58.
  ///
  /// In es, this message translates to:
  /// **'Rollo de 58 mm'**
  String get ticketPrinterRoll58;

  /// No description provided for @ticketPrinterRoll80.
  ///
  /// In es, this message translates to:
  /// **'Rollo de 80 mm'**
  String get ticketPrinterRoll80;

  /// No description provided for @ticketPrinterHost.
  ///
  /// In es, this message translates to:
  /// **'Dirección en la red'**
  String get ticketPrinterHost;

  /// No description provided for @ticketPrinterHostHint.
  ///
  /// In es, this message translates to:
  /// **'La dirección IP de la impresora en la red del centro. Las tablets la necesitan para imprimir; un ordenador imprime con la impresora que tiene instalada.'**
  String get ticketPrinterHostHint;

  /// No description provided for @ticketPrinterHostLabel.
  ///
  /// In es, this message translates to:
  /// **'Dirección IP'**
  String get ticketPrinterHostLabel;

  /// No description provided for @ticketPrinterHostInvalid.
  ///
  /// In es, this message translates to:
  /// **'Ejemplo: 192.168.1.50'**
  String get ticketPrinterHostInvalid;

  /// No description provided for @ticketPrinterOnCharge.
  ///
  /// In es, this message translates to:
  /// **'Imprimir al cobrar'**
  String get ticketPrinterOnCharge;

  /// No description provided for @ticketPrinterOnChargeHint.
  ///
  /// In es, this message translates to:
  /// **'El ticket sale solo al cobrar, sin pedirlo.'**
  String get ticketPrinterOnChargeHint;

  /// No description provided for @ticketPrinterSample.
  ///
  /// In es, this message translates to:
  /// **'Imprimir una prueba'**
  String get ticketPrinterSample;

  /// No description provided for @ticketPrinterSampleError.
  ///
  /// In es, this message translates to:
  /// **'La prueba no ha salido. Comprueba que la impresora está encendida y conectada, y que esa es su dirección.'**
  String get ticketPrinterSampleError;

  /// No description provided for @agendaPreviousDay.
  ///
  /// In es, this message translates to:
  /// **'Día anterior'**
  String get agendaPreviousDay;

  /// No description provided for @agendaNextDay.
  ///
  /// In es, this message translates to:
  /// **'Día siguiente'**
  String get agendaNextDay;

  /// No description provided for @agendaToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get agendaToday;

  /// No description provided for @agendaViewDay.
  ///
  /// In es, this message translates to:
  /// **'Día'**
  String get agendaViewDay;

  /// No description provided for @agendaViewWeek.
  ///
  /// In es, this message translates to:
  /// **'Semana'**
  String get agendaViewWeek;

  /// No description provided for @agendaViewRooms.
  ///
  /// In es, this message translates to:
  /// **'Espacios'**
  String get agendaViewRooms;

  /// No description provided for @agendaPreviousWeek.
  ///
  /// In es, this message translates to:
  /// **'Semana anterior'**
  String get agendaPreviousWeek;

  /// No description provided for @agendaNextWeek.
  ///
  /// In es, this message translates to:
  /// **'Semana siguiente'**
  String get agendaNextWeek;

  /// No description provided for @agendaWeekClosed.
  ///
  /// In es, this message translates to:
  /// **'Cerrado'**
  String get agendaWeekClosed;

  /// No description provided for @agendaWeekOff.
  ///
  /// In es, this message translates to:
  /// **'Sin turno'**
  String get agendaWeekOff;

  /// No description provided for @agendaWeekEmpty.
  ///
  /// In es, this message translates to:
  /// **'Nadie tiene turno esta semana.'**
  String get agendaWeekEmpty;

  /// No description provided for @agendaWeekOpenDay.
  ///
  /// In es, this message translates to:
  /// **'Ver el {day}'**
  String agendaWeekOpenDay(String day);

  /// No description provided for @agendaEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay profesionales en turno este día.'**
  String get agendaEmpty;

  /// No description provided for @nowWaiting.
  ///
  /// In es, this message translates to:
  /// **'ESPERAN'**
  String get nowWaiting;

  /// No description provided for @nowToCharge.
  ///
  /// In es, this message translates to:
  /// **'POR COBRAR'**
  String get nowToCharge;

  /// No description provided for @agendaClosed.
  ///
  /// In es, this message translates to:
  /// **'El centro no abre este día.'**
  String get agendaClosed;

  /// No description provided for @agendaClosure.
  ///
  /// In es, this message translates to:
  /// **'El centro cierra este día.'**
  String get agendaClosure;

  /// No description provided for @agendaClosureBecause.
  ///
  /// In es, this message translates to:
  /// **'El centro cierra este día: {reason}.'**
  String agendaClosureBecause(String reason);

  /// No description provided for @agendaHolidayClosed.
  ///
  /// In es, this message translates to:
  /// **'Feriado: {name}. El centro no abre.'**
  String agendaHolidayClosed(String name);

  /// No description provided for @agendaHolidayOpen.
  ///
  /// In es, this message translates to:
  /// **'Feriado: {name}. El centro abre.'**
  String agendaHolidayOpen(String name);

  /// No description provided for @agendaOwnHours.
  ///
  /// In es, this message translates to:
  /// **'Horario especial, {hours}.'**
  String agendaOwnHours(String hours);

  /// No description provided for @agendaOwnHoursBecause.
  ///
  /// In es, this message translates to:
  /// **'Horario especial, {hours}: {reason}.'**
  String agendaOwnHoursBecause(String hours, String reason);

  /// No description provided for @agendaHoursSpan.
  ///
  /// In es, this message translates to:
  /// **'de {from} a {to}'**
  String agendaHoursSpan(String from, String to);

  /// No description provided for @agendaHoursAnd.
  ///
  /// In es, this message translates to:
  /// **'{first} y {last}'**
  String agendaHoursAnd(String first, String last);

  /// No description provided for @agendaLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cargar la agenda.'**
  String get agendaLoadError;

  /// No description provided for @agendaWalkIn.
  ///
  /// In es, this message translates to:
  /// **'{client} de paso'**
  String agendaWalkIn(String client);

  /// No description provided for @agendaWait.
  ///
  /// In es, this message translates to:
  /// **'Espera'**
  String get agendaWait;

  /// No description provided for @agendaServices.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin servicios} =1{1 servicio} other{{count} servicios}}'**
  String agendaServices(int count);

  /// No description provided for @statePendingDeposit.
  ///
  /// In es, this message translates to:
  /// **'Falta el adelanto'**
  String get statePendingDeposit;

  /// No description provided for @stateBooked.
  ///
  /// In es, this message translates to:
  /// **'Reservada'**
  String get stateBooked;

  /// No description provided for @stateConfirmed.
  ///
  /// In es, this message translates to:
  /// **'Confirmada'**
  String get stateConfirmed;

  /// No description provided for @stateArrived.
  ///
  /// In es, this message translates to:
  /// **'Llegó'**
  String get stateArrived;

  /// No description provided for @stateToSign.
  ///
  /// In es, this message translates to:
  /// **'Falta firma'**
  String get stateToSign;

  /// No description provided for @stateInProgress.
  ///
  /// In es, this message translates to:
  /// **'En curso'**
  String get stateInProgress;

  /// No description provided for @stateToCharge.
  ///
  /// In es, this message translates to:
  /// **'Por cobrar'**
  String get stateToCharge;

  /// No description provided for @stateDone.
  ///
  /// In es, this message translates to:
  /// **'Finalizada'**
  String get stateDone;

  /// No description provided for @stateServicePending.
  ///
  /// In es, this message translates to:
  /// **'Pendiente'**
  String get stateServicePending;

  /// No description provided for @stateServiceDone.
  ///
  /// In es, this message translates to:
  /// **'Finalizado'**
  String get stateServiceDone;

  /// No description provided for @statusWithAccess.
  ///
  /// In es, this message translates to:
  /// **'Con acceso'**
  String get statusWithAccess;

  /// No description provided for @statusWithoutAccess.
  ///
  /// In es, this message translates to:
  /// **'Sin acceso'**
  String get statusWithoutAccess;

  /// No description provided for @statusDisabled.
  ///
  /// In es, this message translates to:
  /// **'Desactivado'**
  String get statusDisabled;

  /// No description provided for @statusUnpublished.
  ///
  /// In es, this message translates to:
  /// **'Sin publicar'**
  String get statusUnpublished;

  /// No description provided for @statusOpen.
  ///
  /// In es, this message translates to:
  /// **'Abierta'**
  String get statusOpen;

  /// No description provided for @stateNotPerformed.
  ///
  /// In es, this message translates to:
  /// **'No realizado'**
  String get stateNotPerformed;

  /// No description provided for @detailClose.
  ///
  /// In es, this message translates to:
  /// **'Cerrar el detalle'**
  String get detailClose;

  /// No description provided for @detailArrived.
  ///
  /// In es, this message translates to:
  /// **'Ha llegado'**
  String get detailArrived;

  /// No description provided for @detailCharge.
  ///
  /// In es, this message translates to:
  /// **'Cobrar'**
  String get detailCharge;

  /// No description provided for @detailChargeDeposit.
  ///
  /// In es, this message translates to:
  /// **'Cobrar el adelanto'**
  String get detailChargeDeposit;

  /// No description provided for @detailConfirm.
  ///
  /// In es, this message translates to:
  /// **'Confirmar'**
  String get detailConfirm;

  /// No description provided for @unconfirmAction.
  ///
  /// In es, this message translates to:
  /// **'Quitar confirmación'**
  String get unconfirmAction;

  /// No description provided for @detailNoShow.
  ///
  /// In es, this message translates to:
  /// **'No se ha presentado'**
  String get detailNoShow;

  /// No description provided for @detailBack.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get detailBack;

  /// No description provided for @detailCancelTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cancelar esta cita?'**
  String get detailCancelTitle;

  /// No description provided for @cancelByClient.
  ///
  /// In es, this message translates to:
  /// **'{client} ha cancelado'**
  String cancelByClient(String client);

  /// No description provided for @cancelByClientLate.
  ///
  /// In es, this message translates to:
  /// **'{hours, plural, =0{Avisa pasada su hora} =1{Avisa con menos de 1 hora} other{Avisa con menos de {hours} horas}}: cuenta como falta.'**
  String cancelByClientLate(int hours);

  /// No description provided for @cancelByClientOnTime.
  ///
  /// In es, this message translates to:
  /// **'Avisa a tiempo: no cuenta como falta.'**
  String get cancelByClientOnTime;

  /// No description provided for @cancelByCenter.
  ///
  /// In es, this message translates to:
  /// **'Es cosa del centro o un error'**
  String get cancelByCenter;

  /// No description provided for @cancelByCenterDetail.
  ///
  /// In es, this message translates to:
  /// **'Se registró mal, está repetida o el centro no puede atenderla. Nunca cuenta como falta.'**
  String get cancelByCenterDetail;

  /// No description provided for @cancelLeaves.
  ///
  /// In es, this message translates to:
  /// **'Se va sin hacerse nada'**
  String get cancelLeaves;

  /// No description provided for @cancelLeavesDetail.
  ///
  /// In es, this message translates to:
  /// **'Queda en su ficha como «No realizada», con el motivo. No cuenta como falta.'**
  String get cancelLeavesDetail;

  /// No description provided for @cancelLeavesDetailNoFile.
  ///
  /// In es, this message translates to:
  /// **'Queda apuntada como «No realizada», con el motivo.'**
  String get cancelLeavesDetailNoFile;

  /// No description provided for @cancelMistake.
  ///
  /// In es, this message translates to:
  /// **'Se registró por error'**
  String get cancelMistake;

  /// No description provided for @cancelMistakeDetail.
  ///
  /// In es, this message translates to:
  /// **'No era esta persona, o no era para hoy. Se quita y no cuenta como falta.'**
  String get cancelMistakeDetail;

  /// No description provided for @cancelPaidNotice.
  ///
  /// In es, this message translates to:
  /// **'Ya está cobrada. Después hay que devolver el dinero en Caja.'**
  String get cancelPaidNotice;

  /// No description provided for @detailCancelReason.
  ///
  /// In es, this message translates to:
  /// **'Motivo, si lo ha dicho'**
  String get detailCancelReason;

  /// No description provided for @detailCancelConfirm.
  ///
  /// In es, this message translates to:
  /// **'Sí, cancelar la cita'**
  String get detailCancelConfirm;

  /// No description provided for @walkInCancelTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cancelar esta atención?'**
  String get walkInCancelTitle;

  /// No description provided for @walkInCancelConfirm.
  ///
  /// In es, this message translates to:
  /// **'Sí, cancelar la atención'**
  String get walkInCancelConfirm;

  /// No description provided for @undoArrivalAction.
  ///
  /// In es, this message translates to:
  /// **'Deshacer la llegada'**
  String get undoArrivalAction;

  /// No description provided for @detailNoShowTitle.
  ///
  /// In es, this message translates to:
  /// **'¿No se ha presentado?'**
  String get detailNoShowTitle;

  /// No description provided for @detailNoShowWarning.
  ///
  /// In es, this message translates to:
  /// **'Su hueco queda libre y se le apunta una falta.'**
  String get detailNoShowWarning;

  /// No description provided for @detailNoShowConfirm.
  ///
  /// In es, this message translates to:
  /// **'Sí, no se ha presentado'**
  String get detailNoShowConfirm;

  /// No description provided for @detailCancelled.
  ///
  /// In es, this message translates to:
  /// **'Cita cancelada.'**
  String get detailCancelled;

  /// No description provided for @detailCancelledLate.
  ///
  /// In es, this message translates to:
  /// **'Cita cancelada fuera de plazo: cuenta como falta.'**
  String get detailCancelledLate;

  /// No description provided for @detailCancelledByCenter.
  ///
  /// In es, this message translates to:
  /// **'Cita cancelada: no cuenta como falta.'**
  String get detailCancelledByCenter;

  /// No description provided for @detailNotPerformedDone.
  ///
  /// In es, this message translates to:
  /// **'Apuntado: queda como «No realizada».'**
  String get detailNotPerformedDone;

  /// No description provided for @detailNoShowDone.
  ///
  /// In es, this message translates to:
  /// **'Apuntado: no se ha presentado.'**
  String get detailNoShowDone;

  /// No description provided for @detailOutdated.
  ///
  /// In es, this message translates to:
  /// **'Esta cita ha cambiado desde otra tablet. Así está ahora.'**
  String get detailOutdated;

  /// No description provided for @detailDepositPending.
  ///
  /// In es, this message translates to:
  /// **'Falta el adelanto de {amount}. Se cobra antes de marcar la llegada.'**
  String detailDepositPending(String amount);

  /// No description provided for @detailServiceAt.
  ///
  /// In es, this message translates to:
  /// **'{time} · {professional}'**
  String detailServiceAt(String time, String professional);

  /// No description provided for @serviceStart.
  ///
  /// In es, this message translates to:
  /// **'Iniciar · {service}'**
  String serviceStart(String service);

  /// No description provided for @serviceFinish.
  ///
  /// In es, this message translates to:
  /// **'Finalizar · {service}'**
  String serviceFinish(String service);

  /// No description provided for @serviceStartShort.
  ///
  /// In es, this message translates to:
  /// **'Iniciar'**
  String get serviceStartShort;

  /// No description provided for @serviceFinishShort.
  ///
  /// In es, this message translates to:
  /// **'Finalizar'**
  String get serviceFinishShort;

  /// No description provided for @serviceDrop.
  ///
  /// In es, this message translates to:
  /// **'No se realiza'**
  String get serviceDrop;

  /// No description provided for @serviceDropTitle.
  ///
  /// In es, this message translates to:
  /// **'¿No se realiza {service}?'**
  String serviceDropTitle(String service);

  /// No description provided for @serviceDropWarning.
  ///
  /// In es, this message translates to:
  /// **'Sale del importe de la cita y su hueco queda libre. Lo demás de la cita sigue.'**
  String get serviceDropWarning;

  /// No description provided for @serviceDropEndsVisit.
  ///
  /// In es, this message translates to:
  /// **'Es lo único que quedaba y no se ha hecho nada: queda como «No realizada» y sale de la agenda.'**
  String get serviceDropEndsVisit;

  /// No description provided for @serviceDropPaid.
  ///
  /// In es, this message translates to:
  /// **'Este servicio ya está cobrado. Después hay que devolverlo en Caja.'**
  String get serviceDropPaid;

  /// No description provided for @serviceDropReason.
  ///
  /// In es, this message translates to:
  /// **'Motivo'**
  String get serviceDropReason;

  /// No description provided for @serviceDropConfirm.
  ///
  /// In es, this message translates to:
  /// **'Sí, no se realiza'**
  String get serviceDropConfirm;

  /// No description provided for @serviceNotes.
  ///
  /// In es, this message translates to:
  /// **'Escribir las notas'**
  String get serviceNotes;

  /// No description provided for @finishBack.
  ///
  /// In es, this message translates to:
  /// **'Volver a la cita'**
  String get finishBack;

  /// No description provided for @notesTitle.
  ///
  /// In es, this message translates to:
  /// **'Notas · {service}'**
  String notesTitle(String service);

  /// No description provided for @notesLabel.
  ///
  /// In es, this message translates to:
  /// **'NOTAS DE LA SESIÓN'**
  String get notesLabel;

  /// No description provided for @notesObservations.
  ///
  /// In es, this message translates to:
  /// **'Observaciones'**
  String get notesObservations;

  /// No description provided for @notesNumberInvalid.
  ///
  /// In es, this message translates to:
  /// **'Escribe un número'**
  String get notesNumberInvalid;

  /// No description provided for @notesMissing.
  ///
  /// In es, this message translates to:
  /// **'Para darlas por terminadas faltan los campos con *.'**
  String get notesMissing;

  /// No description provided for @notesEmpty.
  ///
  /// In es, this message translates to:
  /// **'Escribe algo para darlas por terminadas.'**
  String get notesEmpty;

  /// No description provided for @notesLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se han podido cargar las notas de la sesión.'**
  String get notesLoadError;

  /// No description provided for @finishConfirm.
  ///
  /// In es, this message translates to:
  /// **'Finalizar servicio'**
  String get finishConfirm;

  /// No description provided for @finishLater.
  ///
  /// In es, this message translates to:
  /// **'Finalizar y dejar las notas para después'**
  String get finishLater;

  /// No description provided for @notesComplete.
  ///
  /// In es, this message translates to:
  /// **'Dar las notas por terminadas'**
  String get notesComplete;

  /// No description provided for @notesSaveDraft.
  ///
  /// In es, this message translates to:
  /// **'Guardar sin terminar'**
  String get notesSaveDraft;

  /// No description provided for @finishDone.
  ///
  /// In es, this message translates to:
  /// **'Servicio finalizado, con sus notas.'**
  String get finishDone;

  /// No description provided for @finishDoneLater.
  ///
  /// In es, this message translates to:
  /// **'Servicio finalizado. Sus notas quedan pendientes.'**
  String get finishDoneLater;

  /// No description provided for @notesDone.
  ///
  /// In es, this message translates to:
  /// **'Notas terminadas.'**
  String get notesDone;

  /// No description provided for @notesSaved.
  ///
  /// In es, this message translates to:
  /// **'Notas guardadas. Siguen pendientes de terminar.'**
  String get notesSaved;

  /// No description provided for @servicePhotosBefore.
  ///
  /// In es, this message translates to:
  /// **'Fotos de antes'**
  String get servicePhotosBefore;

  /// No description provided for @servicePhotosAfter.
  ///
  /// In es, this message translates to:
  /// **'Fotos de después'**
  String get servicePhotosAfter;

  /// No description provided for @photosBefore.
  ///
  /// In es, this message translates to:
  /// **'FOTOS DE ANTES'**
  String get photosBefore;

  /// No description provided for @photosAfter.
  ///
  /// In es, this message translates to:
  /// **'FOTOS DE DESPUÉS'**
  String get photosAfter;

  /// No description provided for @photosBeforeTitle.
  ///
  /// In es, this message translates to:
  /// **'Fotos de antes · {service}'**
  String photosBeforeTitle(String service);

  /// No description provided for @photosTake.
  ///
  /// In es, this message translates to:
  /// **'Hacer foto'**
  String get photosTake;

  /// No description provided for @photosTakeAnother.
  ///
  /// In es, this message translates to:
  /// **'Hacer otra foto'**
  String get photosTakeAnother;

  /// No description provided for @photoNumber.
  ///
  /// In es, this message translates to:
  /// **'Foto {number}'**
  String photoNumber(int number);

  /// No description provided for @photosNote.
  ///
  /// In es, this message translates to:
  /// **'Las fotos se guardan en su ficha clínica, no en la galería de la tablet.'**
  String get photosNote;

  /// No description provided for @photosSkip.
  ///
  /// In es, this message translates to:
  /// **'Omitir las fotos, con motivo'**
  String get photosSkip;

  /// No description provided for @photosSkipped.
  ///
  /// In es, this message translates to:
  /// **'Se han omitido.'**
  String get photosSkipped;

  /// No description provided for @photosNotAuthorized.
  ///
  /// In es, this message translates to:
  /// **'No ha autorizado fotos de sus sesiones.'**
  String get photosNotAuthorized;

  /// No description provided for @photosAwaitAnswer.
  ///
  /// In es, this message translates to:
  /// **'Falta su respuesta a la autorización de fotos. Hasta entonces no se le hacen.'**
  String get photosAwaitAnswer;

  /// No description provided for @photosSaveError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido guardar la foto. Inténtalo de nuevo.'**
  String get photosSaveError;

  /// No description provided for @photosDone.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get photosDone;

  /// No description provided for @finishPlain.
  ///
  /// In es, this message translates to:
  /// **'Este servicio no lleva notas de sesión.'**
  String get finishPlain;

  /// No description provided for @finishDonePlain.
  ///
  /// In es, this message translates to:
  /// **'Servicio finalizado.'**
  String get finishDonePlain;

  /// No description provided for @cameraShoot.
  ///
  /// In es, this message translates to:
  /// **'Hacer la foto'**
  String get cameraShoot;

  /// No description provided for @cameraClose.
  ///
  /// In es, this message translates to:
  /// **'Salir sin hacer la foto'**
  String get cameraClose;

  /// No description provided for @cameraUse.
  ///
  /// In es, this message translates to:
  /// **'Usar esta foto'**
  String get cameraUse;

  /// No description provided for @cameraRetake.
  ///
  /// In es, this message translates to:
  /// **'Repetir'**
  String get cameraRetake;

  /// No description provided for @cameraPrivacy.
  ///
  /// In es, this message translates to:
  /// **'La foto va directa a su ficha. No se guarda en la galería ni en la tablet.'**
  String get cameraPrivacy;

  /// No description provided for @cameraDenied.
  ///
  /// In es, this message translates to:
  /// **'La app no tiene permiso para usar la cámara. Dáselo en los ajustes de la tablet.'**
  String get cameraDenied;

  /// No description provided for @cameraMissing.
  ///
  /// In es, this message translates to:
  /// **'Esta tablet no tiene cámara.'**
  String get cameraMissing;

  /// No description provided for @cameraFailed.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido usar la cámara. Sal y vuelve a intentarlo.'**
  String get cameraFailed;

  /// No description provided for @serviceConsentMissing.
  ///
  /// In es, this message translates to:
  /// **'Falta firma'**
  String get serviceConsentMissing;

  /// No description provided for @serviceQuestionnaireFirst.
  ///
  /// In es, this message translates to:
  /// **'{service} no se inicia hasta que responda el cuestionario de salud. Si hoy no se le va a pedir, omítelo con su motivo.'**
  String serviceQuestionnaireFirst(String service);

  /// No description provided for @flowBeforeStart.
  ///
  /// In es, this message translates to:
  /// **'ANTES DE EMPEZAR'**
  String get flowBeforeStart;

  /// No description provided for @flowLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se han podido cargar los pasos de la cita.'**
  String get flowLoadError;

  /// No description provided for @consentCoverTag.
  ///
  /// In es, this message translates to:
  /// **'Vigente'**
  String get consentCoverTag;

  /// No description provided for @consentCoverDetail.
  ///
  /// In es, this message translates to:
  /// **'Firmado el {signed} · vale hasta el {until}'**
  String consentCoverDetail(String signed, String until);

  /// No description provided for @consentAskAgain.
  ///
  /// In es, this message translates to:
  /// **'Pedir que firme de nuevo'**
  String get consentAskAgain;

  /// No description provided for @consentAskAgainTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Pedir que firme de nuevo?'**
  String get consentAskAgainTitle;

  /// No description provided for @consentAskAgainWarning.
  ///
  /// In es, this message translates to:
  /// **'El consentimiento de {service} sigue vigente, pero volverá a firmarlo en esta cita antes de empezar. No se puede deshacer.'**
  String consentAskAgainWarning(String service);

  /// No description provided for @consentAskAgainConfirm.
  ///
  /// In es, this message translates to:
  /// **'Sí, pedir la firma'**
  String get consentAskAgainConfirm;

  /// No description provided for @stepPhotosBefore.
  ///
  /// In es, this message translates to:
  /// **'Fotos de antes'**
  String get stepPhotosBefore;

  /// No description provided for @stepSessionNotes.
  ///
  /// In es, this message translates to:
  /// **'Notas de la sesión'**
  String get stepSessionNotes;

  /// No description provided for @stepPhotosAfter.
  ///
  /// In es, this message translates to:
  /// **'Fotos de después'**
  String get stepPhotosAfter;

  /// No description provided for @stepRegistrationData.
  ///
  /// In es, this message translates to:
  /// **'Datos personales'**
  String get stepRegistrationData;

  /// No description provided for @stepPrivacyPolicy.
  ///
  /// In es, this message translates to:
  /// **'Política de privacidad'**
  String get stepPrivacyPolicy;

  /// No description provided for @stepPhotoAuthorization.
  ///
  /// In es, this message translates to:
  /// **'Autorización de fotos'**
  String get stepPhotoAuthorization;

  /// No description provided for @stepHealthQuestionnaire.
  ///
  /// In es, this message translates to:
  /// **'Cuestionario de salud'**
  String get stepHealthQuestionnaire;

  /// No description provided for @stepConsent.
  ///
  /// In es, this message translates to:
  /// **'Consentimiento · {service}'**
  String stepConsent(String service);

  /// No description provided for @stepDone.
  ///
  /// In es, this message translates to:
  /// **'Hecho'**
  String get stepDone;

  /// No description provided for @stepSkipped.
  ///
  /// In es, this message translates to:
  /// **'Omitido'**
  String get stepSkipped;

  /// No description provided for @stepByFrontDesk.
  ///
  /// In es, this message translates to:
  /// **'Recepción'**
  String get stepByFrontDesk;

  /// No description provided for @handOver.
  ///
  /// In es, this message translates to:
  /// **'Entregar la tablet a {name}'**
  String handOver(String name);

  /// No description provided for @handOverWalkIn.
  ///
  /// In es, this message translates to:
  /// **'Entregar la tablet'**
  String get handOverWalkIn;

  /// No description provided for @skipAction.
  ///
  /// In es, this message translates to:
  /// **'Omitir un paso'**
  String get skipAction;

  /// No description provided for @skipTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Qué paso se omite?'**
  String get skipTitle;

  /// No description provided for @skipWarning.
  ///
  /// In es, this message translates to:
  /// **'Queda apuntado quién lo omitió y por qué.'**
  String get skipWarning;

  /// No description provided for @skipReasonOther.
  ///
  /// In es, this message translates to:
  /// **'Otro motivo'**
  String get skipReasonOther;

  /// No description provided for @skipConfirm.
  ///
  /// In es, this message translates to:
  /// **'Omitir el paso'**
  String get skipConfirm;

  /// No description provided for @serviceConsentOwner.
  ///
  /// In es, this message translates to:
  /// **'Solo {professional} puede iniciar {service}, con su PIN.'**
  String serviceConsentOwner(String professional, String service);

  /// No description provided for @consentStartLabel.
  ///
  /// In es, this message translates to:
  /// **'INICIAR SERVICIO'**
  String get consentStartLabel;

  /// No description provided for @consentSigned.
  ///
  /// In es, this message translates to:
  /// **'Consentimiento firmado en esta cita'**
  String get consentSigned;

  /// No description provided for @consentPinTitle.
  ///
  /// In es, this message translates to:
  /// **'{name}, tu PIN'**
  String consentPinTitle(String name);

  /// No description provided for @consentPinBody.
  ///
  /// In es, this message translates to:
  /// **'Equivale a tu firma en el consentimiento. Solo tú puedes iniciar este servicio.'**
  String get consentPinBody;

  /// No description provided for @clientStepOf.
  ///
  /// In es, this message translates to:
  /// **'Paso {step} de {total}'**
  String clientStepOf(int step, int total);

  /// No description provided for @clientReturn.
  ///
  /// In es, this message translates to:
  /// **'Devolver la tablet al personal'**
  String get clientReturn;

  /// No description provided for @clientHello.
  ///
  /// In es, this message translates to:
  /// **'Hola, {name}'**
  String clientHello(String name);

  /// No description provided for @clientPermissionsLead.
  ///
  /// In es, this message translates to:
  /// **'{which, select, several{Antes de empezar, unas preguntas sobre tus datos.} privacy{Antes de empezar, lee cómo cuidamos tus datos.} photos{Antes de empezar, una pregunta sobre tus fotos.} other{Antes de empezar, una pregunta rápida.}}'**
  String clientPermissionsLead(String which);

  /// No description provided for @clientPermissionsMissing.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Elige una respuesta para continuar.} other{Elige una respuesta en cada una para continuar.}}'**
  String clientPermissionsMissing(int count);

  /// No description provided for @clientPrivacyRead.
  ///
  /// In es, this message translates to:
  /// **'He leído y acepto la política de privacidad.'**
  String get clientPrivacyRead;

  /// No description provided for @clientReadWhole.
  ///
  /// In es, this message translates to:
  /// **'Leer entera'**
  String get clientReadWhole;

  /// No description provided for @clientReadBack.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get clientReadBack;

  /// No description provided for @clientAccept.
  ///
  /// In es, this message translates to:
  /// **'Acepto'**
  String get clientAccept;

  /// No description provided for @clientReject.
  ///
  /// In es, this message translates to:
  /// **'No acepto'**
  String get clientReject;

  /// No description provided for @clientPrivacyRejectHint.
  ///
  /// In es, this message translates to:
  /// **'Si no la aceptas, coméntalo en recepción antes de seguir.'**
  String get clientPrivacyRejectHint;

  /// No description provided for @clientPhotosTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Nos dejas hacer fotos de tus sesiones?'**
  String get clientPhotosTitle;

  /// No description provided for @clientPhotosBody.
  ///
  /// In es, this message translates to:
  /// **'Sirven para seguir cómo va tu tratamiento. Se guardan en tu ficha, solo las ve el personal que te atiende y no se publican en ningún sitio.'**
  String get clientPhotosBody;

  /// No description provided for @clientPhotosHint.
  ///
  /// In es, this message translates to:
  /// **'Las dos respuestas valen igual: tu tratamiento es el mismo. Puedes cambiarla cuando quieras en recepción.'**
  String get clientPhotosHint;

  /// No description provided for @clientOptionalLead.
  ///
  /// In es, this message translates to:
  /// **'Esto es opcional: tu cita es la misma respondas lo que respondas, y puedes cambiarlo cuando quieras en recepción.'**
  String get clientOptionalLead;

  /// No description provided for @clientMarketingTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Quieres recibir nuestras novedades y promociones?'**
  String get clientMarketingTitle;

  /// No description provided for @clientPublicityTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Nos dejas publicar tu imagen en redes y publicidad?'**
  String get clientPublicityTitle;

  /// No description provided for @clientConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Ha cambiado algo en tu salud desde tu última visita?'**
  String get clientConfirmTitle;

  /// No description provided for @clientConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'Esto es lo que nos contaste. Si todo sigue igual, no hace falta repetirlo.'**
  String get clientConfirmBody;

  /// No description provided for @clientConfirmSame.
  ///
  /// In es, this message translates to:
  /// **'No, todo sigue igual'**
  String get clientConfirmSame;

  /// No description provided for @clientConfirmChange.
  ///
  /// In es, this message translates to:
  /// **'Sí, quiero cambiar algo'**
  String get clientConfirmChange;

  /// No description provided for @clientTreatmentLabel.
  ///
  /// In es, this message translates to:
  /// **'PARA TU SESIÓN DE HOY · {service}'**
  String clientTreatmentLabel(String service);

  /// No description provided for @clientQuestionnaireLead.
  ///
  /// In es, this message translates to:
  /// **'Cuéntanos sobre tu salud.'**
  String get clientQuestionnaireLead;

  /// No description provided for @clientQuestionnaireHint.
  ///
  /// In es, this message translates to:
  /// **'Las preguntas con * hay que responderlas.'**
  String get clientQuestionnaireHint;

  /// No description provided for @clientQuestionnairePrefilled.
  ///
  /// In es, this message translates to:
  /// **'Hemos dejado lo que nos contaste la última vez. Cambia solo lo que ya no sea así. Las preguntas con * hay que responderlas.'**
  String get clientQuestionnairePrefilled;

  /// No description provided for @clientMissingAnswers.
  ///
  /// In es, this message translates to:
  /// **'Te falta responder alguna pregunta con *.'**
  String get clientMissingAnswers;

  /// No description provided for @clientYes.
  ///
  /// In es, this message translates to:
  /// **'Sí'**
  String get clientYes;

  /// No description provided for @clientNo.
  ///
  /// In es, this message translates to:
  /// **'No'**
  String get clientNo;

  /// No description provided for @clientSignatureLabel.
  ///
  /// In es, this message translates to:
  /// **'TU FIRMA'**
  String get clientSignatureLabel;

  /// No description provided for @clientSignatureHint.
  ///
  /// In es, this message translates to:
  /// **'Firma con el lápiz o con el dedo dentro del recuadro'**
  String get clientSignatureHint;

  /// No description provided for @clientSignatureTruth.
  ///
  /// In es, this message translates to:
  /// **'Con tu firma confirmas que lo que has respondido es cierto.'**
  String get clientSignatureTruth;

  /// No description provided for @clientSignatureTruthBoth.
  ///
  /// In es, this message translates to:
  /// **'Con sus firmas confirman que lo respondido es cierto.'**
  String get clientSignatureTruthBoth;

  /// No description provided for @clientSignatureClear.
  ///
  /// In es, this message translates to:
  /// **'Borrar y firmar otra vez'**
  String get clientSignatureClear;

  /// No description provided for @clientSignFinish.
  ///
  /// In es, this message translates to:
  /// **'Firmar y terminar'**
  String get clientSignFinish;

  /// No description provided for @clientSignTitle.
  ///
  /// In es, this message translates to:
  /// **'Revisa y firma.'**
  String get clientSignTitle;

  /// No description provided for @clientSignLead.
  ///
  /// In es, this message translates to:
  /// **'Con una sola firma confirmas todo lo de esta lista. Toca cualquiera para leerlo entero.'**
  String get clientSignLead;

  /// No description provided for @clientSignLeadBoth.
  ///
  /// In es, this message translates to:
  /// **'Con sus firmas confirman todo lo de esta lista. Toca cualquiera para leerlo entero.'**
  String get clientSignLeadBoth;

  /// No description provided for @clientSignQuestionnaire.
  ///
  /// In es, this message translates to:
  /// **'Tu cuestionario de salud'**
  String get clientSignQuestionnaire;

  /// No description provided for @clientSignAnswers.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 respuesta} other{{count} respuestas}}'**
  String clientSignAnswers(int count);

  /// No description provided for @clientSignView.
  ///
  /// In es, this message translates to:
  /// **'Ver'**
  String get clientSignView;

  /// No description provided for @clientSignRead.
  ///
  /// In es, this message translates to:
  /// **'Leer'**
  String get clientSignRead;

  /// No description provided for @clientSignRevise.
  ///
  /// In es, this message translates to:
  /// **'Cambiar respuestas'**
  String get clientSignRevise;

  /// No description provided for @clientDoneTitle.
  ///
  /// In es, this message translates to:
  /// **'Gracias, {name}'**
  String clientDoneTitle(String name);

  /// No description provided for @clientDoneBody.
  ///
  /// In es, this message translates to:
  /// **'Ya está todo. Devuelve la tablet a quien te está atendiendo.'**
  String get clientDoneBody;

  /// No description provided for @clientDoneDeclinedBody.
  ///
  /// In es, this message translates to:
  /// **'Devuelve la tablet a quien te está atendiendo y coméntale lo que necesites.'**
  String get clientDoneDeclinedBody;

  /// No description provided for @clientDoneLocked.
  ///
  /// In es, this message translates to:
  /// **'La tablet queda bloqueada: para seguir usándola, el personal entra con su PIN.'**
  String get clientDoneLocked;

  /// No description provided for @clientStaff.
  ///
  /// In es, this message translates to:
  /// **'Soy del personal'**
  String get clientStaff;

  /// No description provided for @clientSaveError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido guardar. Inténtalo de nuevo.'**
  String get clientSaveError;

  /// No description provided for @clientRecordIncomplete.
  ///
  /// In es, this message translates to:
  /// **'Antes de firmar hay que completar tus datos en recepción. Devuelve la tablet, por favor.'**
  String get clientRecordIncomplete;

  /// No description provided for @clientBackToAgenda.
  ///
  /// In es, this message translates to:
  /// **'Volver a la agenda'**
  String get clientBackToAgenda;

  /// No description provided for @clientGuardianTitle.
  ///
  /// In es, this message translates to:
  /// **'{name} es menor de edad'**
  String clientGuardianTitle(String name);

  /// No description provided for @clientGuardianLead.
  ///
  /// In es, this message translates to:
  /// **'Su madre, su padre o su tutor también firma. ¿Quién viene hoy de acompañante?'**
  String get clientGuardianLead;

  /// No description provided for @clientGuardianCard.
  ///
  /// In es, this message translates to:
  /// **'Quien firma con {name}'**
  String clientGuardianCard(String name);

  /// No description provided for @clientGuardianName.
  ///
  /// In es, this message translates to:
  /// **'Nombre y apellidos'**
  String get clientGuardianName;

  /// No description provided for @clientGuardianDocument.
  ///
  /// In es, this message translates to:
  /// **'Documento de identidad'**
  String get clientGuardianDocument;

  /// No description provided for @clientGuardianNote.
  ///
  /// In es, this message translates to:
  /// **'Estos datos quedan junto a su firma en cada documento de {name}. Se piden una sola vez.'**
  String clientGuardianNote(String name);

  /// No description provided for @clientGuardianAlone.
  ///
  /// In es, this message translates to:
  /// **'Si no viene nadie de acompañante, devuelve la tablet: sin esa firma no se puede seguir.'**
  String get clientGuardianAlone;

  /// No description provided for @clientGuardianRole.
  ///
  /// In es, this message translates to:
  /// **'Como madre, padre o tutor de {name}.'**
  String clientGuardianRole(String name);

  /// No description provided for @clientContinue.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get clientContinue;

  /// No description provided for @clientSignatureOf.
  ///
  /// In es, this message translates to:
  /// **'FIRMA DE {name}'**
  String clientSignatureOf(String name);

  /// No description provided for @alertsTitle.
  ///
  /// In es, this message translates to:
  /// **'Antes de empezar'**
  String get alertsTitle;

  /// No description provided for @alertsHidden.
  ///
  /// In es, this message translates to:
  /// **'Su ficha tiene alertas. Avisa a {professional} antes de empezar.'**
  String alertsHidden(String professional);

  /// No description provided for @alertsHiddenOwn.
  ///
  /// In es, this message translates to:
  /// **'Su ficha tiene alertas y no tienes permiso para leerlas. Consúltalas con administración antes de empezar.'**
  String get alertsHiddenOwn;

  /// No description provided for @alertsReviewed.
  ///
  /// In es, this message translates to:
  /// **'He revisado las alertas'**
  String get alertsReviewed;

  /// No description provided for @alertsWarned.
  ///
  /// In es, this message translates to:
  /// **'La he avisado'**
  String get alertsWarned;

  /// No description provided for @alertsConsulted.
  ///
  /// In es, this message translates to:
  /// **'Las he consultado'**
  String get alertsConsulted;

  /// No description provided for @alertsStart.
  ///
  /// In es, this message translates to:
  /// **'Iniciar servicio'**
  String get alertsStart;

  /// No description provided for @alertsPending.
  ///
  /// In es, this message translates to:
  /// **'Su ficha tiene alertas que hay que tener en cuenta. Pulsa Iniciar otra vez para verlas.'**
  String get alertsPending;

  /// No description provided for @detailMove.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get detailMove;

  /// No description provided for @moveTitle.
  ///
  /// In es, this message translates to:
  /// **'Cambiar la cita'**
  String get moveTitle;

  /// No description provided for @moveClose.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sin cambiar nada'**
  String get moveClose;

  /// No description provided for @moveNow.
  ///
  /// In es, this message translates to:
  /// **'Ahora: {day}, de {from} a {to}'**
  String moveNow(String day, String from, String to);

  /// No description provided for @moveStep.
  ///
  /// In es, this message translates to:
  /// **'SUS SERVICIOS, EL DÍA Y LA HORA'**
  String get moveStep;

  /// No description provided for @moveNewTime.
  ///
  /// In es, this message translates to:
  /// **'CÓMO QUEDA'**
  String get moveNewTime;

  /// No description provided for @moveTotal.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get moveTotal;

  /// No description provided for @movePickSlot.
  ///
  /// In es, this message translates to:
  /// **'Elige la hora.'**
  String get movePickSlot;

  /// No description provided for @moveCurrentSlot.
  ///
  /// In es, this message translates to:
  /// **'Así es como ya está.'**
  String get moveCurrentSlot;

  /// No description provided for @moveOtherDayWarning.
  ///
  /// In es, this message translates to:
  /// **'Llevarla a otro día con menos antelación de la que pide el centro cuenta como falta.'**
  String get moveOtherDayWarning;

  /// No description provided for @moveSubmit.
  ///
  /// In es, this message translates to:
  /// **'Guardar los cambios'**
  String get moveSubmit;

  /// No description provided for @moveDone.
  ///
  /// In es, this message translates to:
  /// **'Cita cambiada.'**
  String get moveDone;

  /// No description provided for @moveNotify.
  ///
  /// In es, this message translates to:
  /// **'Avisar por WhatsApp'**
  String get moveNotify;

  /// No description provided for @moveNotifyError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido abrir WhatsApp con el aviso.'**
  String get moveNotifyError;

  /// No description provided for @moveNotMovable.
  ///
  /// In es, this message translates to:
  /// **'Esta cita ya no se puede cambiar: se ha cancelado o ya se está atendiendo.'**
  String get moveNotMovable;

  /// No description provided for @moveHere.
  ///
  /// In es, this message translates to:
  /// **'Ponerla aquí'**
  String get moveHere;

  /// No description provided for @moveGoneBody.
  ///
  /// In es, this message translates to:
  /// **'Se ha ocupado mientras la cambiabas. La cita sigue como estaba.'**
  String get moveGoneBody;

  /// No description provided for @paymentUnpaid.
  ///
  /// In es, this message translates to:
  /// **'Sin pagar'**
  String get paymentUnpaid;

  /// No description provided for @paymentDepositPaid.
  ///
  /// In es, this message translates to:
  /// **'Adelanto pagado'**
  String get paymentDepositPaid;

  /// No description provided for @paymentPaid.
  ///
  /// In es, this message translates to:
  /// **'Pagada'**
  String get paymentPaid;

  /// No description provided for @bookingTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva cita'**
  String get bookingTitle;

  /// No description provided for @bookingClose.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sin reservar'**
  String get bookingClose;

  /// No description provided for @bookingBack.
  ///
  /// In es, this message translates to:
  /// **'Volver a elegir {theClient}'**
  String bookingBack(String theClient);

  /// No description provided for @bookingStepClient.
  ///
  /// In es, this message translates to:
  /// **'PASO 1 DE 2 · ¿PARA QUIÉN ES?'**
  String get bookingStepClient;

  /// No description provided for @bookingSearchLabel.
  ///
  /// In es, this message translates to:
  /// **'Busca por nombre, teléfono o documento'**
  String get bookingSearchLabel;

  /// No description provided for @bookingSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Escribe al menos dos letras para buscar.'**
  String get bookingSearchHint;

  /// No description provided for @bookingSearchEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay {none} con «{query}». Puedes dar el alta aquí al lado.'**
  String bookingSearchEmpty(String none, String query);

  /// No description provided for @bookingSearchEmptyAskFrontDesk.
  ///
  /// In es, this message translates to:
  /// **'No hay {none} con «{query}». Pide a recepción que dé el alta.'**
  String bookingSearchEmptyAskFrontDesk(String none, String query);

  /// No description provided for @bookingRegistrationFull.
  ///
  /// In es, this message translates to:
  /// **'Registro completo'**
  String get bookingRegistrationFull;

  /// No description provided for @bookingRegistrationBasic.
  ///
  /// In es, this message translates to:
  /// **'Registro básico'**
  String get bookingRegistrationBasic;

  /// No description provided for @bookingFirstTimeTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Es su primera vez?'**
  String get bookingFirstTimeTitle;

  /// No description provided for @bookingFirstTimeBody.
  ///
  /// In es, this message translates to:
  /// **'Con nombre y teléfono basta para darle cita. El resto se le pide cuando llegue.'**
  String get bookingFirstTimeBody;

  /// No description provided for @bookingNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre y apellidos'**
  String get bookingNameLabel;

  /// No description provided for @bookingPhoneLabel.
  ///
  /// In es, this message translates to:
  /// **'Teléfono'**
  String get bookingPhoneLabel;

  /// No description provided for @bookingPhoneHint.
  ///
  /// In es, this message translates to:
  /// **'987 654 321'**
  String get bookingPhoneHint;

  /// No description provided for @bookingNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe su nombre.'**
  String get bookingNameRequired;

  /// No description provided for @bookingPhoneInvalid.
  ///
  /// In es, this message translates to:
  /// **'No parece un teléfono. Si es de otro país, escríbelo con su prefijo: +34 600 000 000.'**
  String get bookingPhoneInvalid;

  /// No description provided for @bookingDuplicate.
  ///
  /// In es, this message translates to:
  /// **'Ya hay {aClient} con ese teléfono.'**
  String bookingDuplicate(String aClient);

  /// No description provided for @bookingUseExisting.
  ///
  /// In es, this message translates to:
  /// **'Usar esa ficha'**
  String get bookingUseExisting;

  /// No description provided for @bookingOtherPerson.
  ///
  /// In es, this message translates to:
  /// **'Es otra persona'**
  String get bookingOtherPerson;

  /// No description provided for @bookingRegister.
  ///
  /// In es, this message translates to:
  /// **'Dar de alta y continuar'**
  String get bookingRegister;

  /// No description provided for @bookingStepServices.
  ///
  /// In es, this message translates to:
  /// **'PASO 2 DE 2 · ¿QUÉ SE VA A HACER Y CUÁNDO?'**
  String get bookingStepServices;

  /// No description provided for @bookingAddService.
  ///
  /// In es, this message translates to:
  /// **'Añadir servicio'**
  String get bookingAddService;

  /// No description provided for @bookingAddAnother.
  ///
  /// In es, this message translates to:
  /// **'Añadir otro servicio'**
  String get bookingAddAnother;

  /// No description provided for @bookingChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get bookingChange;

  /// No description provided for @bookingRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar {service}'**
  String bookingRemove(String service);

  /// No description provided for @bookingNoServices.
  ///
  /// In es, this message translates to:
  /// **'Elige el primer servicio para ver las horas libres.'**
  String get bookingNoServices;

  /// No description provided for @bookingSlotsTitle.
  ///
  /// In es, this message translates to:
  /// **'HORAS LIBRES'**
  String get bookingSlotsTitle;

  /// No description provided for @bookingNoSlots.
  ///
  /// In es, this message translates to:
  /// **'Ese día la cita no cabe a ninguna hora. Prueba otro día.'**
  String get bookingNoSlots;

  /// No description provided for @bookingClosedDay.
  ///
  /// In es, this message translates to:
  /// **'El centro no abre ese día. Prueba otro día.'**
  String get bookingClosedDay;

  /// No description provided for @bookingClosedBecause.
  ///
  /// In es, this message translates to:
  /// **'El centro cierra ese día: {reason}. Prueba otro día.'**
  String bookingClosedBecause(String reason);

  /// No description provided for @bookingClosedHoliday.
  ///
  /// In es, this message translates to:
  /// **'Ese día es feriado ({name}) y el centro no abre. Prueba otro día.'**
  String bookingClosedHoliday(String name);

  /// No description provided for @bookingSummary.
  ///
  /// In es, this message translates to:
  /// **'RESUMEN'**
  String get bookingSummary;

  /// No description provided for @timeRange.
  ///
  /// In es, this message translates to:
  /// **'De {from} a {to}'**
  String timeRange(String from, String to);

  /// No description provided for @bookingLineAt.
  ///
  /// In es, this message translates to:
  /// **'{professional} · {from} a {to}'**
  String bookingLineAt(String professional, String from, String to);

  /// No description provided for @total.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @bookingPriceNote.
  ///
  /// In es, this message translates to:
  /// **'El precio queda fijado al reservar.'**
  String get bookingPriceNote;

  /// No description provided for @bookingDeposit.
  ///
  /// In es, this message translates to:
  /// **'Pide adelanto de {amount}. La cita se guarda {hours, plural, =1{1 hora} other{{hours} horas}} a la espera de cobrarlo.'**
  String bookingDeposit(String amount, int hours);

  /// No description provided for @bookingNotesLabel.
  ///
  /// In es, this message translates to:
  /// **'Nota para la cita'**
  String get bookingNotesLabel;

  /// No description provided for @bookingNotesHint.
  ///
  /// In es, this message translates to:
  /// **'Opcional'**
  String get bookingNotesHint;

  /// No description provided for @bookingSubmit.
  ///
  /// In es, this message translates to:
  /// **'Reservar cita'**
  String get bookingSubmit;

  /// No description provided for @bookingPickSlot.
  ///
  /// In es, this message translates to:
  /// **'Elige una hora para reservar.'**
  String get bookingPickSlot;

  /// No description provided for @clientClash.
  ///
  /// In es, this message translates to:
  /// **'Ya tiene cita {when} ese día. Si es a propósito, dos servicios a la vez, sigue adelante.'**
  String clientClash(String when);

  /// No description provided for @clientClashTime.
  ///
  /// In es, this message translates to:
  /// **'de {from} a {to}'**
  String clientClashTime(String from, String to);

  /// No description provided for @clientClashTimeWith.
  ///
  /// In es, this message translates to:
  /// **'de {from} a {to} con {names}'**
  String clientClashTimeWith(String from, String to, String names);

  /// No description provided for @listLast.
  ///
  /// In es, this message translates to:
  /// **'{rest} y {last}'**
  String listLast(String rest, String last);

  /// No description provided for @bookingGoneTitle.
  ///
  /// In es, this message translates to:
  /// **'Ese hueco ya no está libre'**
  String get bookingGoneTitle;

  /// No description provided for @bookingGoneBody.
  ///
  /// In es, this message translates to:
  /// **'Se ha ocupado mientras reservabas. La cita no se ha guardado.'**
  String get bookingGoneBody;

  /// No description provided for @bookingNearest.
  ///
  /// In es, this message translates to:
  /// **'LAS HORAS MÁS CERCANAS'**
  String get bookingNearest;

  /// No description provided for @bookingBookHere.
  ///
  /// In es, this message translates to:
  /// **'Reservar aquí'**
  String get bookingBookHere;

  /// No description provided for @bookingAllSlots.
  ///
  /// In es, this message translates to:
  /// **'Ver todas las horas'**
  String get bookingAllSlots;

  /// No description provided for @bookingDone.
  ///
  /// In es, this message translates to:
  /// **'Cita reservada.'**
  String get bookingDone;

  /// No description provided for @bookingOutdated.
  ///
  /// In es, this message translates to:
  /// **'Algo de la cita ha cambiado en el centro. Revisa los servicios y vuelve a intentarlo.'**
  String get bookingOutdated;

  /// No description provided for @bookingPickService.
  ///
  /// In es, this message translates to:
  /// **'¿QUÉ SERVICIO?'**
  String get bookingPickService;

  /// No description provided for @bookingPickVariant.
  ///
  /// In es, this message translates to:
  /// **'¿CUÁL?'**
  String get bookingPickVariant;

  /// No description provided for @bookingPickProfessional.
  ///
  /// In es, this message translates to:
  /// **'¿CON QUIÉN?'**
  String get bookingPickProfessional;

  /// No description provided for @bookingWith.
  ///
  /// In es, this message translates to:
  /// **'con {professional}'**
  String bookingWith(String professional);

  /// No description provided for @bookingNobody.
  ///
  /// In es, this message translates to:
  /// **'Nadie del equipo tiene asignado este servicio.'**
  String get bookingNobody;

  /// No description provided for @bookingClosePicker.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get bookingClosePicker;

  /// No description provided for @durationMinutes.
  ///
  /// In es, this message translates to:
  /// **'{minutes} min'**
  String durationMinutes(int minutes);

  /// No description provided for @durationHours.
  ///
  /// In es, this message translates to:
  /// **'{hours} h'**
  String durationHours(int hours);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In es, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durationHoursMinutes(int hours, int minutes);

  /// No description provided for @homeGreeting.
  ///
  /// In es, this message translates to:
  /// **'Hola, {name}'**
  String homeGreeting(String name);

  /// No description provided for @roleAdmin.
  ///
  /// In es, this message translates to:
  /// **'Administración'**
  String get roleAdmin;

  /// No description provided for @roleReception.
  ///
  /// In es, this message translates to:
  /// **'Recepción'**
  String get roleReception;

  /// No description provided for @roleProfessional.
  ///
  /// In es, this message translates to:
  /// **'Profesional'**
  String get roleProfessional;

  /// No description provided for @permissionClinical.
  ///
  /// In es, this message translates to:
  /// **'Permiso clínico'**
  String get permissionClinical;

  /// No description provided for @permissionDocuments.
  ///
  /// In es, this message translates to:
  /// **'Documentos firmados'**
  String get permissionDocuments;

  /// No description provided for @permissionScheduling.
  ///
  /// In es, this message translates to:
  /// **'Permiso de agenda'**
  String get permissionScheduling;

  /// No description provided for @lockAction.
  ///
  /// In es, this message translates to:
  /// **'Bloquear'**
  String get lockAction;

  /// No description provided for @changePinAction.
  ///
  /// In es, this message translates to:
  /// **'Cambiar mi PIN'**
  String get changePinAction;

  /// No description provided for @changePinCurrent.
  ///
  /// In es, this message translates to:
  /// **'PIN actual'**
  String get changePinCurrent;

  /// No description provided for @changePinNew.
  ///
  /// In es, this message translates to:
  /// **'PIN nuevo'**
  String get changePinNew;

  /// No description provided for @changePinFormat.
  ///
  /// In es, this message translates to:
  /// **'De 4 a 6 dígitos.'**
  String get changePinFormat;

  /// No description provided for @changePinSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get changePinSave;

  /// No description provided for @changePinDone.
  ///
  /// In es, this message translates to:
  /// **'PIN cambiado.'**
  String get changePinDone;

  /// No description provided for @setPinAction.
  ///
  /// In es, this message translates to:
  /// **'Poner mi PIN'**
  String get setPinAction;

  /// No description provided for @setPinNew.
  ///
  /// In es, this message translates to:
  /// **'Tu PIN'**
  String get setPinNew;

  /// No description provided for @setPinDone.
  ///
  /// In es, this message translates to:
  /// **'PIN puesto. Desde ahora entras con él.'**
  String get setPinDone;

  /// No description provided for @setPinHint.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes PIN. Con él entras en esta tablet sin tu correo y contraseña.'**
  String get setPinHint;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @termGenericSingular.
  ///
  /// In es, this message translates to:
  /// **'cliente'**
  String get termGenericSingular;

  /// No description provided for @termGenericPlural.
  ///
  /// In es, this message translates to:
  /// **'clientes'**
  String get termGenericPlural;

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

  /// No description provided for @termNew.
  ///
  /// In es, this message translates to:
  /// **'{gender, select, f{Nueva {term}} other{Nuevo {term}}}'**
  String termNew(String gender, String term);

  /// No description provided for @termNone.
  ///
  /// In es, this message translates to:
  /// **'{gender, select, f{ninguna {term}} other{ningún {term}}}'**
  String termNone(String gender, String term);

  /// No description provided for @businessTerm.
  ///
  /// In es, this message translates to:
  /// **'Cómo llamas a quien atiendes'**
  String get businessTerm;

  /// No description provided for @businessTermHint.
  ///
  /// In es, this message translates to:
  /// **'Con esa palabra habla la app: en los títulos, los avisos y los informes.'**
  String get businessTermHint;

  /// No description provided for @settingsMessages.
  ///
  /// In es, this message translates to:
  /// **'Mensajes'**
  String get settingsMessages;

  /// No description provided for @messagesCard.
  ///
  /// In es, this message translates to:
  /// **'LO QUE RECIBE LA CLIENTA'**
  String get messagesCard;

  /// No description provided for @messagesHint.
  ///
  /// In es, this message translates to:
  /// **'Cada mensaje sale con el texto que la app propone hasta que escribes el tuyo. Los correos solo llegan a quien tiene correo en su ficha.'**
  String get messagesHint;

  /// No description provided for @messageKindReminder.
  ///
  /// In es, this message translates to:
  /// **'Recordatorio de cita'**
  String get messageKindReminder;

  /// No description provided for @messageKindReschedule.
  ///
  /// In es, this message translates to:
  /// **'Cambio de cita'**
  String get messageKindReschedule;

  /// No description provided for @messageKindReceipt.
  ///
  /// In es, this message translates to:
  /// **'Comprobante de compra'**
  String get messageKindReceipt;

  /// No description provided for @messageKindSigned.
  ///
  /// In es, this message translates to:
  /// **'Documento firmado'**
  String get messageKindSigned;

  /// No description provided for @messageChannelEmail.
  ///
  /// In es, this message translates to:
  /// **'Correo'**
  String get messageChannelEmail;

  /// No description provided for @messageChannelWhatsapp.
  ///
  /// In es, this message translates to:
  /// **'WhatsApp'**
  String get messageChannelWhatsapp;

  /// No description provided for @messageWhenReminderEmail.
  ///
  /// In es, this message translates to:
  /// **'Sale solo el día antes.'**
  String get messageWhenReminderEmail;

  /// No description provided for @messageWhenReminderEmailAt.
  ///
  /// In es, this message translates to:
  /// **'Sale solo el día antes, a las {time}.'**
  String messageWhenReminderEmailAt(String time);

  /// No description provided for @messageWhenReminderOff.
  ///
  /// In es, this message translates to:
  /// **'Ahora no sale: los recordatorios están apagados en «Citas y reservas».'**
  String get messageWhenReminderOff;

  /// No description provided for @messageWhenReminderWhatsapp.
  ///
  /// In es, this message translates to:
  /// **'Lo envía recepción, cita a cita, con el mensaje ya escrito.'**
  String get messageWhenReminderWhatsapp;

  /// No description provided for @messageWhenReschedule.
  ///
  /// In es, this message translates to:
  /// **'Sale solo cuando una cita pasa a otro día.'**
  String get messageWhenReschedule;

  /// No description provided for @messageWhenRescheduleWhatsapp.
  ///
  /// In es, this message translates to:
  /// **'Lo envía recepción con un toque, después de cambiar una cita.'**
  String get messageWhenRescheduleWhatsapp;

  /// No description provided for @messageWhenReceipt.
  ///
  /// In es, this message translates to:
  /// **'Acompaña al comprobante cuando se envía por correo.'**
  String get messageWhenReceipt;

  /// No description provided for @messageWhenSigned.
  ///
  /// In es, this message translates to:
  /// **'Sale solo cuando la clienta firma, con su copia adjunta.'**
  String get messageWhenSigned;

  /// No description provided for @messageProposed.
  ///
  /// In es, this message translates to:
  /// **'Texto propuesto'**
  String get messageProposed;

  /// No description provided for @messageOwn.
  ///
  /// In es, this message translates to:
  /// **'Texto del centro'**
  String get messageOwn;

  /// No description provided for @messageTitle.
  ///
  /// In es, this message translates to:
  /// **'{kind} · {channel}'**
  String messageTitle(String kind, String channel);

  /// No description provided for @messageTextCard.
  ///
  /// In es, this message translates to:
  /// **'EL TEXTO'**
  String get messageTextCard;

  /// No description provided for @messageSubject.
  ///
  /// In es, this message translates to:
  /// **'Asunto'**
  String get messageSubject;

  /// No description provided for @messageBody.
  ///
  /// In es, this message translates to:
  /// **'Mensaje'**
  String get messageBody;

  /// No description provided for @messageFieldsHint.
  ///
  /// In es, this message translates to:
  /// **'Datos que se rellenan solos. Toca uno para ponerlo donde está el cursor.'**
  String get messageFieldsHint;

  /// No description provided for @messageFieldFirstName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get messageFieldFirstName;

  /// No description provided for @messageFieldFullName.
  ///
  /// In es, this message translates to:
  /// **'Nombre y apellidos'**
  String get messageFieldFullName;

  /// No description provided for @messageFieldDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get messageFieldDate;

  /// No description provided for @messageFieldTime.
  ///
  /// In es, this message translates to:
  /// **'Hora'**
  String get messageFieldTime;

  /// No description provided for @messageFieldServices.
  ///
  /// In es, this message translates to:
  /// **'Servicios'**
  String get messageFieldServices;

  /// No description provided for @messageFieldCenter.
  ///
  /// In es, this message translates to:
  /// **'Centro'**
  String get messageFieldCenter;

  /// No description provided for @messageFieldAddress.
  ///
  /// In es, this message translates to:
  /// **'Dirección'**
  String get messageFieldAddress;

  /// No description provided for @messageFieldPhone.
  ///
  /// In es, this message translates to:
  /// **'Teléfono'**
  String get messageFieldPhone;

  /// No description provided for @messageFieldWhatsapp.
  ///
  /// In es, this message translates to:
  /// **'WhatsApp'**
  String get messageFieldWhatsapp;

  /// No description provided for @messageFieldLink.
  ///
  /// In es, this message translates to:
  /// **'Enlace al comprobante'**
  String get messageFieldLink;

  /// No description provided for @messageSampleLink.
  ///
  /// In es, this message translates to:
  /// **'https://…/ticket'**
  String get messageSampleLink;

  /// No description provided for @messageWhenReceiptWhatsapp.
  ///
  /// In es, this message translates to:
  /// **'Lo abre quien cobra, desde la venta cobrada: lleva el enlace que abre el comprobante.'**
  String get messageWhenReceiptWhatsapp;

  /// No description provided for @messagePreviewCard.
  ///
  /// In es, this message translates to:
  /// **'ASÍ LE LLEGA'**
  String get messagePreviewCard;

  /// No description provided for @messagePreviewHint.
  ///
  /// In es, this message translates to:
  /// **'Con datos de ejemplo y los de tu centro.'**
  String get messagePreviewHint;

  /// No description provided for @messageSampleClient.
  ///
  /// In es, this message translates to:
  /// **'Ana Torres'**
  String get messageSampleClient;

  /// No description provided for @messageSampleService.
  ///
  /// In es, this message translates to:
  /// **'Limpieza facial'**
  String get messageSampleService;

  /// No description provided for @messageMissingAddress.
  ///
  /// In es, this message translates to:
  /// **'Tu centro no tiene puesta la dirección: ese dato sale vacío. Se pone en «Datos del negocio».'**
  String get messageMissingAddress;

  /// No description provided for @messageMissingPhone.
  ///
  /// In es, this message translates to:
  /// **'Tu centro no tiene puesto el teléfono: ese dato sale vacío. Se pone en «Datos del negocio».'**
  String get messageMissingPhone;

  /// No description provided for @messageMissingWhatsapp.
  ///
  /// In es, this message translates to:
  /// **'Tu centro no tiene puesto el WhatsApp: ese dato sale vacío. Se pone en «Datos del negocio».'**
  String get messageMissingWhatsapp;

  /// No description provided for @messageFlawStrange.
  ///
  /// In es, this message translates to:
  /// **'«{what}» no es un dato de este mensaje. Quítalo o pon uno de la lista.'**
  String messageFlawStrange(String what);

  /// No description provided for @messageFlawBraces.
  ///
  /// In es, this message translates to:
  /// **'Hay unas llaves sueltas, de un dato a medio escribir. Bórralas o pon el dato de la lista.'**
  String get messageFlawBraces;

  /// No description provided for @messageReset.
  ///
  /// In es, this message translates to:
  /// **'Volver al texto propuesto'**
  String get messageReset;

  /// No description provided for @messageResetConfirm.
  ///
  /// In es, this message translates to:
  /// **'Se borra el texto de tu centro y el mensaje vuelve a salir con el propuesto.'**
  String get messageResetConfirm;

  /// No description provided for @messageResetYes.
  ///
  /// In es, this message translates to:
  /// **'Sí, volver'**
  String get messageResetYes;

  /// No description provided for @messageResetDone.
  ///
  /// In es, this message translates to:
  /// **'El mensaje vuelve a salir con el texto propuesto.'**
  String get messageResetDone;

  /// No description provided for @settingsGroupSecurity.
  ///
  /// In es, this message translates to:
  /// **'SEGURIDAD Y DATOS'**
  String get settingsGroupSecurity;

  /// No description provided for @settingsDevices.
  ///
  /// In es, this message translates to:
  /// **'Dispositivos'**
  String get settingsDevices;

  /// No description provided for @screenLockCard.
  ///
  /// In es, this message translates to:
  /// **'BLOQUEO DE LA PANTALLA'**
  String get screenLockCard;

  /// No description provided for @screenLockHint.
  ///
  /// In es, this message translates to:
  /// **'Quien coja la tablet tiene que entrar con su PIN. Con la tablet en manos de la clienta no se bloquea.'**
  String get screenLockHint;

  /// No description provided for @screenLockAfter.
  ///
  /// In es, this message translates to:
  /// **'Tras un rato sin usarla'**
  String get screenLockAfter;

  /// No description provided for @screenLockMinutes.
  ///
  /// In es, this message translates to:
  /// **'{count} min'**
  String screenLockMinutes(int count);

  /// No description provided for @screenLockOnScreenOff.
  ///
  /// In es, this message translates to:
  /// **'Al apagarse la pantalla'**
  String get screenLockOnScreenOff;

  /// No description provided for @screenLockOnScreenOffHint.
  ///
  /// In es, this message translates to:
  /// **'Se bloquea en el momento, sin esperar a esos minutos. Elegir una foto o un archivo no la apaga.'**
  String get screenLockOnScreenOffHint;

  /// No description provided for @devicesLinkedCard.
  ///
  /// In es, this message translates to:
  /// **'CON ACCESO AL CENTRO'**
  String get devicesLinkedCard;

  /// No description provided for @devicesLinkedHint.
  ///
  /// In es, this message translates to:
  /// **'Desde estos se puede entrar con un PIN. Si uno se pierde o deja de usarse, desvincúlalo: pierde el acceso al instante.'**
  String get devicesLinkedHint;

  /// No description provided for @devicesAddHint.
  ///
  /// In es, this message translates to:
  /// **'Para añadir otro, abre la app en él y entra con tu cuenta de administración. Solo hace falta una vez.'**
  String get devicesAddHint;

  /// No description provided for @devicesUnlinkedCard.
  ///
  /// In es, this message translates to:
  /// **'YA SIN ACCESO'**
  String get devicesUnlinkedCard;

  /// No description provided for @deviceTablet.
  ///
  /// In es, this message translates to:
  /// **'Tablet'**
  String get deviceTablet;

  /// No description provided for @deviceWeb.
  ///
  /// In es, this message translates to:
  /// **'Ordenador'**
  String get deviceWeb;

  /// No description provided for @deviceCurrent.
  ///
  /// In es, this message translates to:
  /// **'El que estás usando'**
  String get deviceCurrent;

  /// No description provided for @deviceSince.
  ///
  /// In es, this message translates to:
  /// **'Desde el {day}'**
  String deviceSince(String day);

  /// No description provided for @deviceUnlink.
  ///
  /// In es, this message translates to:
  /// **'Desvincular'**
  String get deviceUnlink;

  /// No description provided for @deviceUnlinkConfirm.
  ///
  /// In es, this message translates to:
  /// **'Pierde el acceso al instante. Para volver a entrar desde él habrá que vincularlo de nuevo con una cuenta de administración.'**
  String get deviceUnlinkConfirm;

  /// No description provided for @deviceUnlinkCurrentConfirm.
  ///
  /// In es, this message translates to:
  /// **'Es el que estás usando. Al desvincularlo se cierra la sesión y no se podrá usar hasta que alguien de administración lo vincule de nuevo.'**
  String get deviceUnlinkCurrentConfirm;

  /// No description provided for @devicesShowEarlier.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{Ver el anterior} other{Ver los {count} anteriores}}'**
  String devicesShowEarlier(int count);

  /// No description provided for @momentToday.
  ///
  /// In es, this message translates to:
  /// **'hoy, {time}'**
  String momentToday(String time);

  /// No description provided for @momentYesterday.
  ///
  /// In es, this message translates to:
  /// **'ayer, {time}'**
  String momentYesterday(String time);

  /// No description provided for @momentOn.
  ///
  /// In es, this message translates to:
  /// **'el {day}'**
  String momentOn(String day);

  /// No description provided for @deviceLastUse.
  ///
  /// In es, this message translates to:
  /// **'Último uso: {when}'**
  String deviceLastUse(String when);

  /// No description provided for @settingsData.
  ///
  /// In es, this message translates to:
  /// **'Copia de los datos'**
  String get settingsData;

  /// No description provided for @dataCenterCard.
  ///
  /// In es, this message translates to:
  /// **'TODO LO DEL CENTRO'**
  String get dataCenterCard;

  /// No description provided for @dataCenterHint.
  ///
  /// In es, this message translates to:
  /// **'Un archivo con todo: fichas, citas, ventas y comprobantes en una hoja de Excel, y los documentos firmados y las fotos en sus carpetas. Son tus datos: puedes pedirlo cuando quieras.'**
  String get dataCenterHint;

  /// No description provided for @dataSensitive.
  ///
  /// In es, this message translates to:
  /// **'Lleva datos personales y de salud. Guárdalo donde solo llegues tú, y bórralo de la tablet cuando lo hayas copiado.'**
  String get dataSensitive;

  /// No description provided for @dataPrepare.
  ///
  /// In es, this message translates to:
  /// **'Preparar una copia'**
  String get dataPrepare;

  /// No description provided for @dataPreparingHint.
  ///
  /// In es, this message translates to:
  /// **'Se está preparando. Con fotos puede tardar unos minutos: puedes seguir trabajando y volver luego.'**
  String get dataPreparingHint;

  /// No description provided for @dataListCard.
  ///
  /// In es, this message translates to:
  /// **'COPIAS PEDIDAS'**
  String get dataListCard;

  /// No description provided for @dataListHint.
  ///
  /// In es, this message translates to:
  /// **'Una copia se puede guardar durante 7 días. Después se borra del servidor y queda apuntado quién la pidió.'**
  String get dataListHint;

  /// No description provided for @dataListEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no se ha pedido ninguna.'**
  String get dataListEmpty;

  /// No description provided for @dataWholeCenter.
  ///
  /// In es, this message translates to:
  /// **'El centro entero'**
  String get dataWholeCenter;

  /// No description provided for @dataClientFile.
  ///
  /// In es, this message translates to:
  /// **'La ficha de {name}'**
  String dataClientFile(String name);

  /// No description provided for @dataClientFileUnnamed.
  ///
  /// In es, this message translates to:
  /// **'La ficha de una clienta'**
  String get dataClientFileUnnamed;

  /// No description provided for @dataRequestedBy.
  ///
  /// In es, this message translates to:
  /// **'La pidió {who} · {when}'**
  String dataRequestedBy(String who, String when);

  /// No description provided for @dataStatePreparing.
  ///
  /// In es, this message translates to:
  /// **'Preparándose…'**
  String get dataStatePreparing;

  /// No description provided for @dataStateReady.
  ///
  /// In es, this message translates to:
  /// **'Lista'**
  String get dataStateReady;

  /// No description provided for @dataReadyUntil.
  ///
  /// In es, this message translates to:
  /// **'{size} · Se puede guardar hasta el {day}'**
  String dataReadyUntil(String size, String day);

  /// No description provided for @dataStateFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo preparar'**
  String get dataStateFailed;

  /// No description provided for @dataFailedHint.
  ///
  /// In es, this message translates to:
  /// **'Pide otra.'**
  String get dataFailedHint;

  /// No description provided for @dataStateExpired.
  ///
  /// In es, this message translates to:
  /// **'Caducada'**
  String get dataStateExpired;

  /// No description provided for @dataExpiredHint.
  ///
  /// In es, this message translates to:
  /// **'Ya no se puede guardar: pasaron sus 7 días.'**
  String get dataExpiredHint;

  /// No description provided for @dataSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get dataSave;

  /// No description provided for @dataDownloading.
  ///
  /// In es, this message translates to:
  /// **'Descargando… {percent} %'**
  String dataDownloading(int percent);

  /// No description provided for @dataDownloadingUnknown.
  ///
  /// In es, this message translates to:
  /// **'Descargando…'**
  String get dataDownloadingUnknown;

  /// No description provided for @dataSaved.
  ///
  /// In es, this message translates to:
  /// **'Guardada'**
  String get dataSaved;

  /// No description provided for @dataShowEarlier.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{Ver la anterior} other{Ver las {count} anteriores}}'**
  String dataShowEarlier(int count);

  /// No description provided for @settingsSetup.
  ///
  /// In es, this message translates to:
  /// **'Puesta en marcha'**
  String get settingsSetup;

  /// No description provided for @setupCard.
  ///
  /// In es, this message translates to:
  /// **'CÓMO VA TU CENTRO'**
  String get setupCard;

  /// No description provided for @setupPercent.
  ///
  /// In es, this message translates to:
  /// **'{percent} %'**
  String setupPercent(int percent);

  /// No description provided for @setupReady.
  ///
  /// In es, this message translates to:
  /// **'Tu centro ya puede dar citas.'**
  String get setupReady;

  /// No description provided for @setupNotReady.
  ///
  /// In es, this message translates to:
  /// **'Para dar citas falta: {what}.'**
  String setupNotReady(String what);

  /// No description provided for @setupHint.
  ///
  /// In es, this message translates to:
  /// **'Lo que se puede comprobar se da por hecho solo, según lo vas configurando. Puedes dejarlo a medias y volver.'**
  String get setupHint;

  /// No description provided for @setupDone.
  ///
  /// In es, this message translates to:
  /// **'Hecho'**
  String get setupDone;

  /// No description provided for @setupPending.
  ///
  /// In es, this message translates to:
  /// **'Falta'**
  String get setupPending;

  /// No description provided for @setupNeeded.
  ///
  /// In es, this message translates to:
  /// **'Falta para dar citas'**
  String get setupNeeded;

  /// No description provided for @setupSkipped.
  ///
  /// In es, this message translates to:
  /// **'No se va a hacer'**
  String get setupSkipped;

  /// No description provided for @setupGo.
  ///
  /// In es, this message translates to:
  /// **'Ir'**
  String get setupGo;

  /// No description provided for @setupMarkDone.
  ///
  /// In es, this message translates to:
  /// **'Ya está'**
  String get setupMarkDone;

  /// No description provided for @setupUnmark.
  ///
  /// In es, this message translates to:
  /// **'Desmarcar'**
  String get setupUnmark;

  /// No description provided for @setupSkip.
  ///
  /// In es, this message translates to:
  /// **'No lo voy a hacer'**
  String get setupSkip;

  /// No description provided for @setupUnskip.
  ///
  /// In es, this message translates to:
  /// **'Sí lo voy a hacer'**
  String get setupUnskip;

  /// No description provided for @setupBaseCatalog.
  ///
  /// In es, this message translates to:
  /// **'Catálogo base'**
  String get setupBaseCatalog;

  /// No description provided for @setupBusinessData.
  ///
  /// In es, this message translates to:
  /// **'Datos del negocio'**
  String get setupBusinessData;

  /// No description provided for @setupBusinessDataHint.
  ///
  /// In es, this message translates to:
  /// **'Razón social, documento del contribuyente y régimen tributario.'**
  String get setupBusinessDataHint;

  /// No description provided for @setupCenterType.
  ///
  /// In es, this message translates to:
  /// **'A qué se dedica el centro'**
  String get setupCenterType;

  /// No description provided for @setupCenterTypeHint.
  ///
  /// In es, this message translates to:
  /// **'Dice qué partes de la app usa y qué catálogo se le propone.'**
  String get setupCenterTypeHint;

  /// No description provided for @setupOpeningHours.
  ///
  /// In es, this message translates to:
  /// **'Horario'**
  String get setupOpeningHours;

  /// No description provided for @setupOpeningHoursHint.
  ///
  /// In es, this message translates to:
  /// **'Cuándo abre el centro.'**
  String get setupOpeningHoursHint;

  /// No description provided for @setupResources.
  ///
  /// In es, this message translates to:
  /// **'Espacios'**
  String get setupResources;

  /// No description provided for @setupResourcesHint.
  ///
  /// In es, this message translates to:
  /// **'Al menos una cabina o un puesto.'**
  String get setupResourcesHint;

  /// No description provided for @setupCatalog.
  ///
  /// In es, this message translates to:
  /// **'Servicios'**
  String get setupCatalog;

  /// No description provided for @setupCatalogHint.
  ///
  /// In es, this message translates to:
  /// **'Al menos un servicio que haga alguien del equipo.'**
  String get setupCatalogHint;

  /// No description provided for @setupTeam.
  ///
  /// In es, this message translates to:
  /// **'Equipo'**
  String get setupTeam;

  /// No description provided for @setupTeamHint.
  ///
  /// In es, this message translates to:
  /// **'Al menos una profesional con horario.'**
  String get setupTeamHint;

  /// No description provided for @setupDocuments.
  ///
  /// In es, this message translates to:
  /// **'Consentimientos'**
  String get setupDocuments;

  /// No description provided for @setupDocumentsHint.
  ///
  /// In es, this message translates to:
  /// **'Un consentimiento publicado, si el centro los pide.'**
  String get setupDocumentsHint;

  /// No description provided for @setupCash.
  ///
  /// In es, this message translates to:
  /// **'Caja y reglas'**
  String get setupCash;

  /// No description provided for @setupCashHint.
  ///
  /// In es, this message translates to:
  /// **'Revisa con qué se paga, los descuentos y las reglas de reserva.'**
  String get setupCashHint;

  /// No description provided for @setupPrivacyPolicy.
  ///
  /// In es, this message translates to:
  /// **'Política de privacidad'**
  String get setupPrivacyPolicy;

  /// No description provided for @setupPrivacyPolicyHint.
  ///
  /// In es, this message translates to:
  /// **'El texto que se acepta al registrarse.'**
  String get setupPrivacyPolicyHint;

  /// No description provided for @baseCatalogTitle.
  ///
  /// In es, this message translates to:
  /// **'Catálogo base'**
  String get baseCatalogTitle;

  /// No description provided for @baseCatalogCard.
  ///
  /// In es, this message translates to:
  /// **'SERVICIOS HABITUALES'**
  String get baseCatalogCard;

  /// No description provided for @baseCatalogHint.
  ///
  /// In es, this message translates to:
  /// **'Servicios habituales en centros como el tuyo, con una duración orientativa. Marca los que haces y ponles tu precio; después se ajustan como cualquier otro.'**
  String get baseCatalogHint;

  /// No description provided for @baseCatalogMinutes.
  ///
  /// In es, this message translates to:
  /// **'{minutes} min'**
  String baseCatalogMinutes(int minutes);

  /// No description provided for @baseCatalogOwned.
  ///
  /// In es, this message translates to:
  /// **'Ya lo tienes'**
  String get baseCatalogOwned;

  /// No description provided for @baseCatalogPrice.
  ///
  /// In es, this message translates to:
  /// **'Precio'**
  String get baseCatalogPrice;

  /// No description provided for @baseCatalogWho.
  ///
  /// In es, this message translates to:
  /// **'Quién los hace'**
  String get baseCatalogWho;

  /// No description provided for @baseCatalogNoTeam.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay nadie que atienda. Los servicios se crean, y quién los hace se dice después en la ficha de cada uno.'**
  String get baseCatalogNoTeam;

  /// No description provided for @baseCatalogNobody.
  ///
  /// In es, this message translates to:
  /// **'Sin nadie se crean, pero no se podrán reservar hasta decir quién los hace en la ficha de cada uno.'**
  String get baseCatalogNobody;

  /// No description provided for @baseCatalogAdopt.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Añadir servicios} one{Añadir 1 servicio} other{Añadir {count} servicios}}'**
  String baseCatalogAdopt(int count);

  /// No description provided for @baseCatalogAdded.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{No se ha añadido ninguno: ya los tenías.} one{Se ha añadido 1 servicio al catálogo.} other{Se han añadido {count} servicios al catálogo.}}'**
  String baseCatalogAdded(int count);

  /// No description provided for @logoCard.
  ///
  /// In es, this message translates to:
  /// **'LOGO'**
  String get logoCard;

  /// No description provided for @logoNone.
  ///
  /// In es, this message translates to:
  /// **'Sin logo'**
  String get logoNone;

  /// No description provided for @logoHint.
  ///
  /// In es, this message translates to:
  /// **'Sale arriba en el ticket que se le da o se le envía a quien compra. Vale una imagen PNG o JPG; si es grande, se reduce sola.'**
  String get logoHint;

  /// No description provided for @logoChoose.
  ///
  /// In es, this message translates to:
  /// **'Elegir imagen'**
  String get logoChoose;

  /// No description provided for @logoChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get logoChange;

  /// No description provided for @logoRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get logoRemove;

  /// No description provided for @logoRemoveConfirm.
  ///
  /// In es, this message translates to:
  /// **'El ticket volverá a salir sin logo.'**
  String get logoRemoveConfirm;

  /// No description provided for @logoUnreadable.
  ///
  /// In es, this message translates to:
  /// **'Eso no se ha podido leer como imagen. Elige un PNG o un JPG.'**
  String get logoUnreadable;

  /// No description provided for @sectionReminders.
  ///
  /// In es, this message translates to:
  /// **'Preparar'**
  String get sectionReminders;

  /// No description provided for @remindersTitle.
  ///
  /// In es, this message translates to:
  /// **'Preparar el día'**
  String get remindersTitle;

  /// No description provided for @remindersToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get remindersToday;

  /// No description provided for @remindersTomorrow.
  ///
  /// In es, this message translates to:
  /// **'Mañana'**
  String get remindersTomorrow;

  /// No description provided for @remindersNone.
  ///
  /// In es, this message translates to:
  /// **'No hay citas por llegar ese día'**
  String get remindersNone;

  /// No description provided for @remindersNoneHint.
  ///
  /// In es, this message translates to:
  /// **'Las que se reserven para entonces saldrán aquí.'**
  String get remindersNoneHint;

  /// No description provided for @remindersFilterNone.
  ///
  /// In es, this message translates to:
  /// **'Ninguna así: en eso está todo en orden.'**
  String get remindersFilterNone;

  /// No description provided for @remindersStatAll.
  ///
  /// In es, this message translates to:
  /// **'Por llegar'**
  String get remindersStatAll;

  /// No description provided for @remindersStatSettle.
  ///
  /// In es, this message translates to:
  /// **'Por resolver'**
  String get remindersStatSettle;

  /// No description provided for @remindersWhatsapp.
  ///
  /// In es, this message translates to:
  /// **'Enviar WhatsApp'**
  String get remindersWhatsapp;

  /// No description provided for @remindersOpenAgain.
  ///
  /// In es, this message translates to:
  /// **'Volver a abrir WhatsApp'**
  String get remindersOpenAgain;

  /// No description provided for @remindersSentAt.
  ///
  /// In es, this message translates to:
  /// **'Aviso enviado a las {time}'**
  String remindersSentAt(String time);

  /// No description provided for @remindersConfirm.
  ///
  /// In es, this message translates to:
  /// **'Marcar confirmada'**
  String get remindersConfirm;

  /// No description provided for @remindersConfirmed.
  ///
  /// In es, this message translates to:
  /// **'Confirmada'**
  String get remindersConfirmed;

  /// No description provided for @remindersGone.
  ///
  /// In es, this message translates to:
  /// **'Esa cita ya no está para recordar: se ha cancelado o ya ha llegado.'**
  String get remindersGone;

  /// No description provided for @remindersCannotOpen.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido abrir WhatsApp en este dispositivo.'**
  String get remindersCannotOpen;

  /// No description provided for @remindersError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido hacer. Inténtalo de nuevo.'**
  String get remindersError;

  /// No description provided for @remindersLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se han podido cargar los recordatorios.'**
  String get remindersLoadError;

  /// No description provided for @remindersNotSent.
  ///
  /// In es, this message translates to:
  /// **'Sin avisar'**
  String get remindersNotSent;

  /// No description provided for @remindersNotConfirmed.
  ///
  /// In es, this message translates to:
  /// **'Sin confirmar'**
  String get remindersNotConfirmed;

  /// No description provided for @remindersHint.
  ///
  /// In es, this message translates to:
  /// **'Avisa por WhatsApp y deja listo lo que falte antes de que lleguen.'**
  String get remindersHint;

  /// No description provided for @remindersFirstVisit.
  ///
  /// In es, this message translates to:
  /// **'Primera visita'**
  String get remindersFirstVisit;

  /// No description provided for @remindersIncompleteRecord.
  ///
  /// In es, this message translates to:
  /// **'A su ficha le faltan el documento o la fecha de nacimiento, y un servicio de la cita los pide.'**
  String get remindersIncompleteRecord;

  /// No description provided for @remindersCompleteData.
  ///
  /// In es, this message translates to:
  /// **'Completar ficha'**
  String get remindersCompleteData;

  /// No description provided for @remindersUnpaidDeposit.
  ///
  /// In es, this message translates to:
  /// **'El adelanto de la cita está sin pagar.'**
  String get remindersUnpaidDeposit;

  /// No description provided for @remindersChargeDeposit.
  ///
  /// In es, this message translates to:
  /// **'Cobrar adelanto'**
  String get remindersChargeDeposit;

  /// No description provided for @waitlistTitle.
  ///
  /// In es, this message translates to:
  /// **'Lista de espera'**
  String get waitlistTitle;

  /// No description provided for @waitlistClose.
  ///
  /// In es, this message translates to:
  /// **'Cerrar la lista de espera'**
  String get waitlistClose;

  /// No description provided for @waitlistCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Nadie espera} one{1 esperando} other{{count} esperando}} · la que lleva más tiempo, primero'**
  String waitlistCount(int count);

  /// No description provided for @waitlistEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay nadie esperando un hueco. Se apunta a alguien al reservar, cuando la cita no cabe ese día.'**
  String get waitlistEmpty;

  /// No description provided for @waitlistLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cargar la lista de espera.'**
  String get waitlistLoadError;

  /// No description provided for @waitlistWith.
  ///
  /// In es, this message translates to:
  /// **'con {name}'**
  String waitlistWith(String name);

  /// No description provided for @waitlistWithAnyone.
  ///
  /// In es, this message translates to:
  /// **'con quien sea'**
  String get waitlistWithAnyone;

  /// No description provided for @waitlistServiceGone.
  ///
  /// In es, this message translates to:
  /// **'Un servicio que ya no se ofrece'**
  String get waitlistServiceGone;

  /// No description provided for @waitlistBetween.
  ///
  /// In es, this message translates to:
  /// **'Le vale del {from} al {to}'**
  String waitlistBetween(String from, String to);

  /// No description provided for @waitlistOnDay.
  ///
  /// In es, this message translates to:
  /// **'Le vale el {day}'**
  String waitlistOnDay(String day);

  /// No description provided for @waitlistNote.
  ///
  /// In es, this message translates to:
  /// **'Nota: {text}'**
  String waitlistNote(String text);

  /// No description provided for @waitlistBook.
  ///
  /// In es, this message translates to:
  /// **'Reservar cita'**
  String get waitlistBook;

  /// No description provided for @waitlistRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar de la lista'**
  String get waitlistRemove;

  /// No description provided for @waitlistRemoveConfirm.
  ///
  /// In es, this message translates to:
  /// **'Deja de esperar: ya no saldrá en la lista.'**
  String get waitlistRemoveConfirm;

  /// No description provided for @waitlistOfferTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Le vale otro día cercano?'**
  String get waitlistOfferTitle;

  /// No description provided for @waitlistOfferBody.
  ///
  /// In es, this message translates to:
  /// **'Apúntala en la lista de espera y, cuando se libere un hueco, la llamas. Queda apuntada para {about}.'**
  String waitlistOfferBody(String about);

  /// No description provided for @waitlistAbout.
  ///
  /// In es, this message translates to:
  /// **'«{service}» con {professional}'**
  String waitlistAbout(String service, String professional);

  /// No description provided for @waitlistAlso.
  ///
  /// In es, this message translates to:
  /// **'También: {services}'**
  String waitlistAlso(String services);

  /// No description provided for @waitlistFrom.
  ///
  /// In es, this message translates to:
  /// **'Le vale desde'**
  String get waitlistFrom;

  /// No description provided for @waitlistTo.
  ///
  /// In es, this message translates to:
  /// **'Le vale hasta'**
  String get waitlistTo;

  /// No description provided for @waitlistFromDay.
  ///
  /// In es, this message translates to:
  /// **'Desde: {day}'**
  String waitlistFromDay(String day);

  /// No description provided for @waitlistToDay.
  ///
  /// In es, this message translates to:
  /// **'Hasta: {day}'**
  String waitlistToDay(String day);

  /// No description provided for @waitlistAdd.
  ///
  /// In es, this message translates to:
  /// **'Apuntar en la lista de espera'**
  String get waitlistAdd;

  /// No description provided for @waitlistAdded.
  ///
  /// In es, this message translates to:
  /// **'Apuntada en la lista de espera.'**
  String get waitlistAdded;

  /// No description provided for @waitlistFreed.
  ///
  /// In es, this message translates to:
  /// **'Se ha liberado un hueco el {when}. {count, plural, one{1 de la lista de espera encaja} other{{count} de la lista de espera encajan}} en él.'**
  String waitlistFreed(int count, String when);

  /// No description provided for @waitlistFreedWhen.
  ///
  /// In es, this message translates to:
  /// **'{day} a las {time}'**
  String waitlistFreedWhen(String day, String time);

  /// No description provided for @waitlistSeeFitting.
  ///
  /// In es, this message translates to:
  /// **'Ver quién encaja'**
  String get waitlistSeeFitting;

  /// No description provided for @waitlistDismissFreed.
  ///
  /// In es, this message translates to:
  /// **'Cerrar el aviso'**
  String get waitlistDismissFreed;

  /// No description provided for @waitlistFittingOnly.
  ///
  /// In es, this message translates to:
  /// **'Encajan en el hueco del {when}.'**
  String waitlistFittingOnly(String when);

  /// No description provided for @waitlistSeeAll.
  ///
  /// In es, this message translates to:
  /// **'Ver toda la lista'**
  String get waitlistSeeAll;

  /// No description provided for @waitlistNobodyFits.
  ///
  /// In es, this message translates to:
  /// **'Ya no queda nadie esperando que encaje en ese hueco.'**
  String get waitlistNobodyFits;

  /// No description provided for @waitlistPastCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 ya pasó su fecha: llámala por si aún la quiere} other{{count} ya pasaron su fecha: llámalas por si aún la quieren}}'**
  String waitlistPastCount(int count);

  /// No description provided for @clientMaintenanceTitle.
  ///
  /// In es, this message translates to:
  /// **'MANTENIMIENTO Y DERECHOS'**
  String get clientMaintenanceTitle;

  /// No description provided for @clientExportTitle.
  ///
  /// In es, this message translates to:
  /// **'Exportar sus datos'**
  String get clientExportTitle;

  /// No description provided for @clientExportAbout.
  ///
  /// In es, this message translates to:
  /// **'Un archivo con sus datos, citas, ventas, comprobantes, documentos firmados y fotos, por si te los pide.'**
  String get clientExportAbout;

  /// No description provided for @clientExportAction.
  ///
  /// In es, this message translates to:
  /// **'Preparar el archivo'**
  String get clientExportAction;

  /// No description provided for @clientExportRequested.
  ///
  /// In es, this message translates to:
  /// **'El archivo se está preparando. Cuando esté listo se guarda desde Ajustes › Copia de los datos, y allí sigue 7 días.'**
  String get clientExportRequested;

  /// No description provided for @clientExportSee.
  ///
  /// In es, this message translates to:
  /// **'Ir a Copia de los datos'**
  String get clientExportSee;

  /// No description provided for @clientExportError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido preparar el archivo.'**
  String get clientExportError;

  /// No description provided for @clientMergeTitle.
  ///
  /// In es, this message translates to:
  /// **'Fusionar con una ficha duplicada'**
  String get clientMergeTitle;

  /// No description provided for @clientMergeAbout.
  ///
  /// In es, this message translates to:
  /// **'Si tiene dos fichas: quedan en una sola, con el historial de las dos.'**
  String get clientMergeAbout;

  /// No description provided for @clientMergeAction.
  ///
  /// In es, this message translates to:
  /// **'Buscar la otra ficha'**
  String get clientMergeAction;

  /// No description provided for @clientSuppressTitle.
  ///
  /// In es, this message translates to:
  /// **'Suprimir sus datos personales'**
  String get clientSuppressTitle;

  /// No description provided for @clientSuppressAbout.
  ///
  /// In es, this message translates to:
  /// **'Si pide que se borren. Sus citas, comprobantes e información clínica se conservan sin su nombre.'**
  String get clientSuppressAbout;

  /// No description provided for @clientSuppressAction.
  ///
  /// In es, this message translates to:
  /// **'Suprimir sus datos'**
  String get clientSuppressAction;

  /// No description provided for @clientSuppressQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Suprimir los datos de {name}?'**
  String clientSuppressQuestion(String name);

  /// No description provided for @clientSuppressWarning.
  ///
  /// In es, this message translates to:
  /// **'Se borran su nombre, teléfono, correo, documento, fecha de nacimiento, notas, etiquetas y datos fiscales. Sus citas, comprobantes e información clínica se conservan sin su nombre los plazos legales. No se puede deshacer.'**
  String get clientSuppressWarning;

  /// No description provided for @clientSuppressConfirm.
  ///
  /// In es, this message translates to:
  /// **'Sí, suprimir sus datos'**
  String get clientSuppressConfirm;

  /// No description provided for @clientSuppressError.
  ///
  /// In es, this message translates to:
  /// **'No se han podido suprimir sus datos.'**
  String get clientSuppressError;

  /// No description provided for @clientSuppressed.
  ///
  /// In es, this message translates to:
  /// **'Datos suprimidos.'**
  String get clientSuppressed;

  /// No description provided for @clientHasOpenAppointments.
  ///
  /// In es, this message translates to:
  /// **'Tiene citas sin terminar. Cancélalas o ciérralas antes de suprimir sus datos.'**
  String get clientHasOpenAppointments;

  /// No description provided for @clientIsWaiting.
  ///
  /// In es, this message translates to:
  /// **'Sigue en la lista de espera. Hay que quitar su espera antes de suprimir sus datos.'**
  String get clientIsWaiting;

  /// No description provided for @clientHasCredit.
  ///
  /// In es, this message translates to:
  /// **'Tiene saldo a favor. Hay que devolvérselo antes de suprimir sus datos.'**
  String get clientHasCredit;

  /// No description provided for @clientMergeScreenTitle.
  ///
  /// In es, this message translates to:
  /// **'Fusionar fichas'**
  String get clientMergeScreenTitle;

  /// No description provided for @clientMergeClose.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sin fusionar'**
  String get clientMergeClose;

  /// No description provided for @clientMergeSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Busca la otra ficha por nombre o teléfono'**
  String get clientMergeSearchHint;

  /// No description provided for @clientMergeSamePhone.
  ///
  /// In es, this message translates to:
  /// **'CON SU MISMO TELÉFONO'**
  String get clientMergeSamePhone;

  /// No description provided for @clientMergeTypeHint.
  ///
  /// In es, this message translates to:
  /// **'Escribe el nombre o el teléfono de la otra ficha.'**
  String get clientMergeTypeHint;

  /// No description provided for @clientMergeNoResults.
  ///
  /// In es, this message translates to:
  /// **'No hay otra ficha con ese nombre o teléfono.'**
  String get clientMergeNoResults;

  /// No description provided for @clientMergeSearchError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido buscar.'**
  String get clientMergeSearchError;

  /// No description provided for @clientMergeKept.
  ///
  /// In es, this message translates to:
  /// **'SE CONSERVA'**
  String get clientMergeKept;

  /// No description provided for @clientMergeAbsorbed.
  ///
  /// In es, this message translates to:
  /// **'SE ABSORBE Y DEJA DE USARSE'**
  String get clientMergeAbsorbed;

  /// No description provided for @clientMergeNoDocument.
  ///
  /// In es, this message translates to:
  /// **'sin documento'**
  String get clientMergeNoDocument;

  /// No description provided for @clientMergeSince.
  ///
  /// In es, this message translates to:
  /// **'Ficha creada el {day}'**
  String clientMergeSince(String day);

  /// No description provided for @clientMergeWarning.
  ///
  /// In es, this message translates to:
  /// **'Quedan el nombre, el teléfono y los demás datos de la que se conserva; de la otra solo se toman los que a esta le falten. Sus citas, ventas, saldo, documentos, fotos y notas pasan a esta. No se puede deshacer.'**
  String get clientMergeWarning;

  /// No description provided for @clientMergePhoneLost.
  ///
  /// In es, this message translates to:
  /// **'El teléfono {phone} de la otra no se guarda.'**
  String clientMergePhoneLost(String phone);

  /// No description provided for @clientMergeSwap.
  ///
  /// In es, this message translates to:
  /// **'Conservar la otra'**
  String get clientMergeSwap;

  /// No description provided for @clientMergeChooseAnother.
  ///
  /// In es, this message translates to:
  /// **'Elegir otra ficha'**
  String get clientMergeChooseAnother;

  /// No description provided for @clientMergeConfirm.
  ///
  /// In es, this message translates to:
  /// **'Fusionar las fichas'**
  String get clientMergeConfirm;

  /// No description provided for @clientMergeError.
  ///
  /// In es, this message translates to:
  /// **'No se han podido fusionar las fichas.'**
  String get clientMergeError;

  /// No description provided for @clientMerged.
  ///
  /// In es, this message translates to:
  /// **'Fichas fusionadas.'**
  String get clientMerged;

  /// No description provided for @tagsTitle.
  ///
  /// In es, this message translates to:
  /// **'Etiquetas'**
  String get tagsTitle;

  /// No description provided for @tagsClose.
  ///
  /// In es, this message translates to:
  /// **'Cerrar las etiquetas'**
  String get tagsClose;

  /// No description provided for @tagsInUse.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Ninguna en uso} one{1 en uso} other{{count} en uso}}'**
  String tagsInUse(int count);

  /// No description provided for @tagsAbout.
  ///
  /// In es, this message translates to:
  /// **'Sirven para clasificar las fichas: «VIP», «Piel sensible»… Se ponen desde los datos de cada ficha.'**
  String get tagsAbout;

  /// No description provided for @tagsNewName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la etiqueta nueva'**
  String get tagsNewName;

  /// No description provided for @tagsAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir etiqueta'**
  String get tagsAdd;

  /// No description provided for @tagsName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get tagsName;

  /// No description provided for @tagsEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get tagsEdit;

  /// No description provided for @tagsSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get tagsSave;

  /// No description provided for @tagsRetire.
  ///
  /// In es, this message translates to:
  /// **'Dejar de ofrecer'**
  String get tagsRetire;

  /// No description provided for @tagsRestore.
  ///
  /// In es, this message translates to:
  /// **'Volver a ofrecer'**
  String get tagsRestore;

  /// No description provided for @tagsRetiredTitle.
  ///
  /// In es, this message translates to:
  /// **'YA NO SE OFRECEN'**
  String get tagsRetiredTitle;

  /// No description provided for @tagsRetiredAbout.
  ///
  /// In es, this message translates to:
  /// **'No se pone a nadie más. Quien la tiene la conserva.'**
  String get tagsRetiredAbout;

  /// No description provided for @tagsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay ninguna etiqueta.'**
  String get tagsEmpty;

  /// No description provided for @tagsLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se han podido cargar las etiquetas.'**
  String get tagsLoadError;

  /// No description provided for @tagsSaveError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido guardar la etiqueta.'**
  String get tagsSaveError;

  /// No description provided for @tagNameTaken.
  ///
  /// In es, this message translates to:
  /// **'Ya hay una etiqueta con ese nombre. Si dejó de ofrecerse, vuelve a ofrecerla desde «Etiquetas».'**
  String get tagNameTaken;

  /// No description provided for @tagNoColor.
  ///
  /// In es, this message translates to:
  /// **'Sin color'**
  String get tagNoColor;

  /// No description provided for @tagColorOption.
  ///
  /// In es, this message translates to:
  /// **'Color {number}'**
  String tagColorOption(int number);

  /// No description provided for @clientFormNewTag.
  ///
  /// In es, this message translates to:
  /// **'Etiqueta nueva'**
  String get clientFormNewTag;

  /// No description provided for @clientFormCreateTag.
  ///
  /// In es, this message translates to:
  /// **'Crear y poner'**
  String get clientFormCreateTag;

  /// No description provided for @clientFormAddTag.
  ///
  /// In es, this message translates to:
  /// **'Nueva etiqueta'**
  String get clientFormAddTag;

  /// No description provided for @settingsImport.
  ///
  /// In es, this message translates to:
  /// **'Importar fichas'**
  String get settingsImport;

  /// No description provided for @importFileCard.
  ///
  /// In es, this message translates to:
  /// **'DESDE UN ARCHIVO'**
  String get importFileCard;

  /// No description provided for @importAbout.
  ///
  /// In es, this message translates to:
  /// **'Trae de una vez las fichas que ya tienes en un Excel o en un CSV: una fila por persona, con los títulos en la primera. Hacen falta el nombre y el teléfono; el email, el documento, la fecha de nacimiento y las notas son opcionales. Hasta 2000 filas por archivo.'**
  String get importAbout;

  /// No description provided for @importAboutPreview.
  ///
  /// In es, this message translates to:
  /// **'Antes de crear nada verás qué se va a importar.'**
  String get importAboutPreview;

  /// No description provided for @importSaveTemplate.
  ///
  /// In es, this message translates to:
  /// **'Guardar la plantilla'**
  String get importSaveTemplate;

  /// No description provided for @importTemplateSaved.
  ///
  /// In es, this message translates to:
  /// **'Plantilla guardada.'**
  String get importTemplateSaved;

  /// No description provided for @importPick.
  ///
  /// In es, this message translates to:
  /// **'Elegir el archivo'**
  String get importPick;

  /// No description provided for @importPickAnother.
  ///
  /// In es, this message translates to:
  /// **'Elegir otro archivo'**
  String get importPickAnother;

  /// No description provided for @importPreviewCard.
  ///
  /// In es, this message translates to:
  /// **'LO QUE TRAE EL ARCHIVO'**
  String get importPreviewCard;

  /// No description provided for @importRowsRead.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{1 fila leída} other{{count} filas leídas}}'**
  String importRowsRead(int count);

  /// No description provided for @importGroupInvalid.
  ///
  /// In es, this message translates to:
  /// **'No valen · {count}'**
  String importGroupInvalid(int count);

  /// No description provided for @importGroupDuplicate.
  ///
  /// In es, this message translates to:
  /// **'Parecen repetidas · {count}'**
  String importGroupDuplicate(int count);

  /// No description provided for @importGroupValid.
  ///
  /// In es, this message translates to:
  /// **'Se importan · {count}'**
  String importGroupValid(int count);

  /// No description provided for @importGroupEmpty.
  ///
  /// In es, this message translates to:
  /// **'Ninguna fila.'**
  String get importGroupEmpty;

  /// No description provided for @importRowNumber.
  ///
  /// In es, this message translates to:
  /// **'Fila {number}'**
  String importRowNumber(int number);

  /// No description provided for @importStateInvalid.
  ///
  /// In es, this message translates to:
  /// **'Con errores'**
  String get importStateInvalid;

  /// No description provided for @importStateDuplicate.
  ///
  /// In es, this message translates to:
  /// **'Repetida'**
  String get importStateDuplicate;

  /// No description provided for @importNoName.
  ///
  /// In es, this message translates to:
  /// **'Sin nombre'**
  String get importNoName;

  /// No description provided for @importNoPhone.
  ///
  /// In es, this message translates to:
  /// **'Sin teléfono'**
  String get importNoPhone;

  /// No description provided for @importSameAsClient.
  ///
  /// In es, this message translates to:
  /// **'Mismo teléfono o documento que {name}, que ya tiene ficha.'**
  String importSameAsClient(String name);

  /// No description provided for @importSameAsRow.
  ///
  /// In es, this message translates to:
  /// **'Mismo teléfono o documento que la fila {number}.'**
  String importSameAsRow(int number);

  /// No description provided for @importSameAsUnknown.
  ///
  /// In es, this message translates to:
  /// **'Mismo teléfono o documento que una ficha que ya existe.'**
  String get importSameAsUnknown;

  /// No description provided for @importShowMore.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{Ver 1 más} other{Ver {count} más}}'**
  String importShowMore(int count);

  /// No description provided for @importWithDuplicates.
  ///
  /// In es, this message translates to:
  /// **'Importar también las que parecen repetidas'**
  String get importWithDuplicates;

  /// No description provided for @importWithDuplicatesHint.
  ///
  /// In es, this message translates to:
  /// **'Si son personas distintas que comparten teléfono, también tendrán su ficha. Si no, se las salta.'**
  String get importWithDuplicatesHint;

  /// No description provided for @importPrivacyHint.
  ///
  /// In es, this message translates to:
  /// **'Quedan con la política de privacidad pendiente: se les pide en su próxima visita.'**
  String get importPrivacyHint;

  /// No description provided for @importNothing.
  ///
  /// In es, this message translates to:
  /// **'No hay ninguna fila que se pueda importar. Corrige el archivo y vuelve a elegirlo.'**
  String get importNothing;

  /// No description provided for @importConfirm.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Importar} one{Importar 1 ficha} other{Importar {count} fichas}}'**
  String importConfirm(int count);

  /// No description provided for @importDoneCard.
  ///
  /// In es, this message translates to:
  /// **'IMPORTACIÓN HECHA'**
  String get importDoneCard;

  /// No description provided for @importDone.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{No se ha creado ninguna ficha} one{Se ha creado 1 ficha} other{Se han creado {count} fichas}}'**
  String importDone(int count);

  /// No description provided for @importLeftInvalid.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{1 fila no valía.} other{{count} filas no valían.}}'**
  String importLeftInvalid(int count);

  /// No description provided for @importLeftSkipped.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{1 parecía repetida y no se ha importado.} other{{count} parecían repetidas y no se han importado.}}'**
  String importLeftSkipped(int count);

  /// No description provided for @importFixAndRetry.
  ///
  /// In es, this message translates to:
  /// **'Corrige el archivo y vuelve a subirlo: las que ya están no se repiten.'**
  String get importFixAndRetry;

  /// No description provided for @importFileInvalid.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido leer el archivo. Tiene que ser un Excel o un CSV, con alguna fila bajo los títulos y de menos de 5 MB.'**
  String get importFileInvalid;

  /// No description provided for @importColumnsMissing.
  ///
  /// In es, this message translates to:
  /// **'Al archivo le faltan las columnas «Nombre» o «Teléfono». Tienen que estar, con esos títulos, en la primera fila.'**
  String get importColumnsMissing;

  /// No description provided for @importTooManyRows.
  ///
  /// In es, this message translates to:
  /// **'El archivo tiene más de 2000 filas. Pártelo en varios y súbelos uno a uno.'**
  String get importTooManyRows;

  /// No description provided for @walkInTitle.
  ///
  /// In es, this message translates to:
  /// **'Atender ahora'**
  String get walkInTitle;

  /// No description provided for @walkInStepClient.
  ///
  /// In es, this message translates to:
  /// **'PASO 1 DE 2 · ¿A QUIÉN SE ATIENDE?'**
  String get walkInStepClient;

  /// No description provided for @walkInStepServices.
  ///
  /// In es, this message translates to:
  /// **'PASO 2 DE 2 · ¿QUÉ SE LE VA A HACER?'**
  String get walkInStepServices;

  /// No description provided for @walkInAnonymousTitle.
  ///
  /// In es, this message translates to:
  /// **'Alguien de paso'**
  String get walkInAnonymousTitle;

  /// No description provided for @walkInAnonymousHint.
  ///
  /// In es, this message translates to:
  /// **'No deja sus datos. Solo para los servicios que no piden ficha.'**
  String get walkInAnonymousHint;

  /// No description provided for @walkInAnonymousGo.
  ///
  /// In es, this message translates to:
  /// **'Seguir sin ficha'**
  String get walkInAnonymousGo;

  /// No description provided for @walkInAnonymous.
  ///
  /// In es, this message translates to:
  /// **'De paso, sin ficha'**
  String get walkInAnonymous;

  /// No description provided for @walkInNeedsRecord.
  ///
  /// In es, this message translates to:
  /// **'Pide ficha'**
  String get walkInNeedsRecord;

  /// No description provided for @walkInToday.
  ///
  /// In es, this message translates to:
  /// **'HOY'**
  String get walkInToday;

  /// No description provided for @walkInNow.
  ///
  /// In es, this message translates to:
  /// **'Ahora'**
  String get walkInNow;

  /// No description provided for @walkInNowAt.
  ///
  /// In es, this message translates to:
  /// **'Ahora · {time}'**
  String walkInNowAt(String time);

  /// No description provided for @walkInNotNow.
  ///
  /// In es, this message translates to:
  /// **'Ahora mismo no cabe. Puede esperar a una de estas horas, como mucho {minutes} minutos.'**
  String walkInNotNow(int minutes);

  /// No description provided for @walkInNoSlots.
  ///
  /// In es, this message translates to:
  /// **'No cabe ni ahora ni en los próximos {minutes} minutos.'**
  String walkInNoSlots(int minutes);

  /// No description provided for @walkInBookLater.
  ///
  /// In es, this message translates to:
  /// **'Darle cita para más tarde'**
  String get walkInBookLater;

  /// No description provided for @walkInBookLaterNeedsRecord.
  ///
  /// In es, this message translates to:
  /// **'Para darle cita más tarde hace falta su ficha.'**
  String get walkInBookLaterNeedsRecord;

  /// No description provided for @walkInNoLongerNow.
  ///
  /// In es, this message translates to:
  /// **'Ha pasado demasiado rato y esa hora ya no es «ahora». Elige otra.'**
  String get walkInNoLongerNow;

  /// No description provided for @walkInPickSlot.
  ///
  /// In es, this message translates to:
  /// **'Elige una hora de hoy.'**
  String get walkInPickSlot;

  /// No description provided for @walkInSubmitNow.
  ///
  /// In es, this message translates to:
  /// **'Atender ahora'**
  String get walkInSubmitNow;

  /// No description provided for @walkInSubmitAt.
  ///
  /// In es, this message translates to:
  /// **'Atender a las {time}'**
  String walkInSubmitAt(String time);

  /// No description provided for @walkInDone.
  ///
  /// In es, this message translates to:
  /// **'Atención registrada.'**
  String get walkInDone;

  /// No description provided for @repeatTitle.
  ///
  /// In es, this message translates to:
  /// **'Repetir la cita'**
  String get repeatTitle;

  /// No description provided for @repeatEveryWeeks.
  ///
  /// In es, this message translates to:
  /// **'Cada cuántas semanas'**
  String get repeatEveryWeeks;

  /// No description provided for @repeatOccurrences.
  ///
  /// In es, this message translates to:
  /// **'Cuántas citas en total'**
  String get repeatOccurrences;

  /// No description provided for @repeatLess.
  ///
  /// In es, this message translates to:
  /// **'Menos: {what}'**
  String repeatLess(String what);

  /// No description provided for @repeatMore.
  ///
  /// In es, this message translates to:
  /// **'Más: {what}'**
  String repeatMore(String what);

  /// No description provided for @repeatUntil.
  ///
  /// In es, this message translates to:
  /// **'{weeks, plural, one{Cada semana} other{Cada {weeks} semanas}}, a la misma hora, hasta el {day}.'**
  String repeatUntil(int weeks, String day);

  /// No description provided for @repeatSubmit.
  ///
  /// In es, this message translates to:
  /// **'Reservar {count} citas'**
  String repeatSubmit(int count);

  /// No description provided for @seriesAllBooked.
  ///
  /// In es, this message translates to:
  /// **'Reservadas las {count} citas'**
  String seriesAllBooked(int count);

  /// No description provided for @seriesSomeBooked.
  ///
  /// In es, this message translates to:
  /// **'Reservadas {booked} de {count} citas'**
  String seriesSomeBooked(int booked, int count);

  /// No description provided for @seriesMissing.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{Una no cabía. Resérvala aparte, otro día o a otra hora.} other{{count} no cabían. Resérvalas aparte, otro día o a otra hora.}}'**
  String seriesMissing(int count);

  /// No description provided for @seriesWhen.
  ///
  /// In es, this message translates to:
  /// **'{day} · {time}'**
  String seriesWhen(String day, String time);

  /// No description provided for @seriesBooked.
  ///
  /// In es, this message translates to:
  /// **'Reservada'**
  String get seriesBooked;

  /// No description provided for @seriesNotBooked.
  ///
  /// In es, this message translates to:
  /// **'No reservada'**
  String get seriesNotBooked;

  /// No description provided for @seriesNoRoom.
  ///
  /// In es, this message translates to:
  /// **'Esa hora no está libre'**
  String get seriesNoRoom;

  /// No description provided for @seriesDone.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get seriesDone;

  /// No description provided for @freeSlotTitle.
  ///
  /// In es, this message translates to:
  /// **'Libre a las {time}'**
  String freeSlotTitle(String time);

  /// No description provided for @freeSlotBook.
  ///
  /// In es, this message translates to:
  /// **'Reservar una cita aquí'**
  String get freeSlotBook;

  /// No description provided for @freeSlotBlock.
  ///
  /// In es, this message translates to:
  /// **'Bloquear este rato'**
  String get freeSlotBlock;

  /// No description provided for @bookingWantedMissed.
  ///
  /// In es, this message translates to:
  /// **'A las {time} la cita no cabe. Elige otra hora.'**
  String bookingWantedMissed(String time);

  /// No description provided for @bookingPreferredCannot.
  ///
  /// In es, this message translates to:
  /// **'{name} no hace este servicio. Elige con quién.'**
  String bookingPreferredCannot(String name);

  /// No description provided for @blockNewTitle.
  ///
  /// In es, this message translates to:
  /// **'Bloquear la agenda'**
  String get blockNewTitle;

  /// No description provided for @blockFrom.
  ///
  /// In es, this message translates to:
  /// **'Desde'**
  String get blockFrom;

  /// No description provided for @blockTo.
  ///
  /// In es, this message translates to:
  /// **'Hasta'**
  String get blockTo;

  /// No description provided for @blockEarlier.
  ///
  /// In es, this message translates to:
  /// **'Antes: {what}'**
  String blockEarlier(String what);

  /// No description provided for @blockLater.
  ///
  /// In es, this message translates to:
  /// **'Después: {what}'**
  String blockLater(String what);

  /// No description provided for @blockReason.
  ///
  /// In es, this message translates to:
  /// **'Motivo'**
  String get blockReason;

  /// No description provided for @blockReasonHint.
  ///
  /// In es, this message translates to:
  /// **'Reunión, formación, descanso…'**
  String get blockReasonHint;

  /// No description provided for @blockClashes.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{Tiene 1 cita en ese rato. Sigue en pie: muévela si hace falta.} other{Tiene {count} citas en ese rato. Siguen en pie: muévelas si hace falta.}}'**
  String blockClashes(int count);

  /// No description provided for @blockAdd.
  ///
  /// In es, this message translates to:
  /// **'Bloquear'**
  String get blockAdd;

  /// No description provided for @blockRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar el bloqueo'**
  String get blockRemove;

  /// No description provided for @blockClose.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get blockClose;

  /// No description provided for @blockGone.
  ///
  /// In es, this message translates to:
  /// **'Ese bloqueo ya no está: lo han quitado desde otra tablet.'**
  String get blockGone;

  /// No description provided for @detailDepositUntil.
  ///
  /// In es, this message translates to:
  /// **'Se le guarda el hueco hasta el {day}, a las {time}.'**
  String detailDepositUntil(String day, String time);

  /// No description provided for @detailDepositExpired.
  ///
  /// In es, this message translates to:
  /// **'El plazo venció el {day}, a las {time}. El hueco sigue guardado hasta que se cancele la cita.'**
  String detailDepositExpired(String day, String time);

  /// No description provided for @detailDepositExtend.
  ///
  /// In es, this message translates to:
  /// **'Dar un día más'**
  String get detailDepositExtend;

  /// No description provided for @detailDepositOverdue.
  ///
  /// In es, this message translates to:
  /// **'Plazo vencido'**
  String get detailDepositOverdue;

  /// No description provided for @faultOn.
  ///
  /// In es, this message translates to:
  /// **'{what} · {day}'**
  String faultOn(String what, String day);

  /// No description provided for @faultNoShow.
  ///
  /// In es, this message translates to:
  /// **'No se presentó'**
  String get faultNoShow;

  /// No description provided for @faultLate.
  ///
  /// In es, this message translates to:
  /// **'Canceló tarde'**
  String get faultLate;

  /// No description provided for @faultJustified.
  ///
  /// In es, this message translates to:
  /// **'Justificada'**
  String get faultJustified;

  /// No description provided for @faultJustify.
  ///
  /// In es, this message translates to:
  /// **'Justificar'**
  String get faultJustify;

  /// No description provided for @faultReason.
  ///
  /// In es, this message translates to:
  /// **'Motivo'**
  String get faultReason;

  /// No description provided for @faultReasonHint.
  ///
  /// In es, this message translates to:
  /// **'Sigue en su historial, pero deja de contar para pedirle adelanto.'**
  String get faultReasonHint;

  /// No description provided for @faultJustifySubmit.
  ///
  /// In es, this message translates to:
  /// **'Justificar la falta'**
  String get faultJustifySubmit;

  /// No description provided for @faultJustifyError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido justificar la falta.'**
  String get faultJustifyError;

  /// No description provided for @faultShowAll.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{Ver 1 más antigua} other{Ver {count} más antiguas}}'**
  String faultShowAll(int count);

  /// No description provided for @authChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get authChange;

  /// No description provided for @authChangeAbout.
  ///
  /// In es, this message translates to:
  /// **'Apunta lo que dice ahora. Queda con la fecha de hoy, y lo anterior se conserva.'**
  String get authChangeAbout;

  /// No description provided for @authSetYes.
  ///
  /// In es, this message translates to:
  /// **'Apuntar que sí'**
  String get authSetYes;

  /// No description provided for @authSetNo.
  ///
  /// In es, this message translates to:
  /// **'Apuntar que no'**
  String get authSetNo;

  /// No description provided for @authChangeError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido apuntar la respuesta.'**
  String get authChangeError;

  /// No description provided for @authTextMissing.
  ///
  /// In es, this message translates to:
  /// **'El centro no tiene publicado el texto de esa autorización. Publícalo en Ajustes › Documentos.'**
  String get authTextMissing;

  /// No description provided for @authGuardianRequired.
  ///
  /// In es, this message translates to:
  /// **'Es menor de edad: hace falta el nombre y el documento de su madre, padre o tutor.'**
  String get authGuardianRequired;

  /// No description provided for @authGuardianLead.
  ///
  /// In es, this message translates to:
  /// **'Es menor de edad: apunta quién lo responde con ella.'**
  String get authGuardianLead;

  /// No description provided for @authGuardianName.
  ///
  /// In es, this message translates to:
  /// **'Su madre, padre o tutor'**
  String get authGuardianName;

  /// No description provided for @authGuardianDocument.
  ///
  /// In es, this message translates to:
  /// **'Su documento'**
  String get authGuardianDocument;

  /// No description provided for @authNotAsked.
  ///
  /// In es, this message translates to:
  /// **'No se pide'**
  String get authNotAsked;

  /// No description provided for @saleExtraAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir un servicio que se le hizo'**
  String get saleExtraAdd;

  /// No description provided for @saleExtraTitle.
  ///
  /// In es, this message translates to:
  /// **'UN SERVICIO QUE SE LE HIZO'**
  String get saleExtraTitle;

  /// No description provided for @saleExtraAbout.
  ///
  /// In es, this message translates to:
  /// **'Algo que no estaba reservado y se hizo en la sesión. Queda también en la agenda, ya terminado.'**
  String get saleExtraAbout;

  /// No description provided for @saleExtraVariant.
  ///
  /// In es, this message translates to:
  /// **'¿Cuál?'**
  String get saleExtraVariant;

  /// No description provided for @saleExtraWho.
  ///
  /// In es, this message translates to:
  /// **'¿Quién lo hizo?'**
  String get saleExtraWho;

  /// No description provided for @saleExtraNobody.
  ///
  /// In es, this message translates to:
  /// **'Nadie del equipo hace este servicio.'**
  String get saleExtraNobody;

  /// No description provided for @saleExtraLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se han podido cargar los servicios.'**
  String get saleExtraLoadError;

  /// No description provided for @saleExtraError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido añadir el servicio. Uno con consentimiento hay que reservarlo y firmarlo antes de hacerlo.'**
  String get saleExtraError;

  /// No description provided for @saleClientCard.
  ///
  /// In es, this message translates to:
  /// **'CLIENTA'**
  String get saleClientCard;

  /// No description provided for @saleClientWalkIn.
  ///
  /// In es, this message translates to:
  /// **'De paso'**
  String get saleClientWalkIn;

  /// No description provided for @saleClientWalkInHint.
  ///
  /// In es, this message translates to:
  /// **'Ponla a nombre de alguien para que cuente en su historial.'**
  String get saleClientWalkInHint;

  /// No description provided for @saleClientAssign.
  ///
  /// In es, this message translates to:
  /// **'Elegir clienta'**
  String get saleClientAssign;

  /// No description provided for @saleClientChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get saleClientChange;

  /// No description provided for @saleClientRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get saleClientRemove;

  /// No description provided for @saleClientCancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get saleClientCancel;

  /// No description provided for @saleClientTitle.
  ///
  /// In es, this message translates to:
  /// **'¿DE QUIÉN ES?'**
  String get saleClientTitle;

  /// No description provided for @saleClientSearch.
  ///
  /// In es, this message translates to:
  /// **'Nombre, teléfono o documento'**
  String get saleClientSearch;

  /// No description provided for @saleClientNone.
  ///
  /// In es, this message translates to:
  /// **'Nadie con esos datos.'**
  String get saleClientNone;

  /// No description provided for @saleClientSearchError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido buscar.'**
  String get saleClientSearchError;

  /// No description provided for @saleClientError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cambiar de quién es la venta. Inténtalo de nuevo.'**
  String get saleClientError;

  /// No description provided for @settingsGroupReports.
  ///
  /// In es, this message translates to:
  /// **'CÓMO VA EL CENTRO'**
  String get settingsGroupReports;

  /// No description provided for @settingsReports.
  ///
  /// In es, this message translates to:
  /// **'Informes'**
  String get settingsReports;

  /// No description provided for @settingsAccesses.
  ///
  /// In es, this message translates to:
  /// **'Accesos a fichas clínicas'**
  String get settingsAccesses;

  /// No description provided for @settingsActivity.
  ///
  /// In es, this message translates to:
  /// **'Registro de actividad'**
  String get settingsActivity;

  /// No description provided for @activityCard.
  ///
  /// In es, this message translates to:
  /// **'QUIÉN CAMBIÓ QUÉ'**
  String get activityCard;

  /// No description provided for @activityAbout.
  ///
  /// In es, this message translates to:
  /// **'Lo que se cambia en el centro queda apuntado solo: quién lo hizo y cuándo. No se puede borrar ni corregir.'**
  String get activityAbout;

  /// No description provided for @activityEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay nada apuntado.'**
  String get activityEmpty;

  /// No description provided for @activityPeriodAll.
  ///
  /// In es, this message translates to:
  /// **'Todo'**
  String get activityPeriodAll;

  /// No description provided for @activityPeriodToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get activityPeriodToday;

  /// No description provided for @activityPeriodWeek.
  ///
  /// In es, this message translates to:
  /// **'Últimos 7 días'**
  String get activityPeriodWeek;

  /// No description provided for @activityPeriodMonth.
  ///
  /// In es, this message translates to:
  /// **'Últimos 30 días'**
  String get activityPeriodMonth;

  /// No description provided for @activityMore.
  ///
  /// In es, this message translates to:
  /// **'Ver anteriores'**
  String get activityMore;

  /// No description provided for @activityByPlatform.
  ///
  /// In es, this message translates to:
  /// **'El equipo de la plataforma'**
  String get activityByPlatform;

  /// No description provided for @activityBySystem.
  ///
  /// In es, this message translates to:
  /// **'Automático'**
  String get activityBySystem;

  /// No description provided for @activityByFormer.
  ///
  /// In es, this message translates to:
  /// **'Alguien que ya no está en el equipo'**
  String get activityByFormer;

  /// No description provided for @activityOther.
  ///
  /// In es, this message translates to:
  /// **'Otro cambio ({code})'**
  String activityOther(String code);

  /// No description provided for @activityAdministratorInvitationReissued.
  ///
  /// In es, this message translates to:
  /// **'Invitación de administración reenviada'**
  String get activityAdministratorInvitationReissued;

  /// No description provided for @activityAdministratorLoginEmailChanged.
  ///
  /// In es, this message translates to:
  /// **'Cambio del correo de acceso de administración'**
  String get activityAdministratorLoginEmailChanged;

  /// No description provided for @activityAttendanceIncidentJustified.
  ///
  /// In es, this message translates to:
  /// **'Falta justificada'**
  String get activityAttendanceIncidentJustified;

  /// No description provided for @activityBookingRulesChanged.
  ///
  /// In es, this message translates to:
  /// **'Cambio en las reglas de citas y reservas'**
  String get activityBookingRulesChanged;

  /// No description provided for @activityBranchClosureAdded.
  ///
  /// In es, this message translates to:
  /// **'Cierre añadido al horario'**
  String get activityBranchClosureAdded;

  /// No description provided for @activityBranchClosureRemoved.
  ///
  /// In es, this message translates to:
  /// **'Cierre quitado del horario'**
  String get activityBranchClosureRemoved;

  /// No description provided for @activityBranchHolidayDecided.
  ///
  /// In es, this message translates to:
  /// **'Decisión sobre un feriado'**
  String get activityBranchHolidayDecided;

  /// No description provided for @activityBranchOpeningHoursChanged.
  ///
  /// In es, this message translates to:
  /// **'Cambio del horario de apertura'**
  String get activityBranchOpeningHoursChanged;

  /// No description provided for @activityBranchSpecialDayRemoved.
  ///
  /// In es, this message translates to:
  /// **'Día con horario propio quitado'**
  String get activityBranchSpecialDayRemoved;

  /// No description provided for @activityBranchSpecialDaySaved.
  ///
  /// In es, this message translates to:
  /// **'Día con horario propio guardado'**
  String get activityBranchSpecialDaySaved;

  /// No description provided for @activityBranchUpdated.
  ///
  /// In es, this message translates to:
  /// **'Cambio en los datos de la sede'**
  String get activityBranchUpdated;

  /// No description provided for @activityCashRulesChanged.
  ///
  /// In es, this message translates to:
  /// **'Cambio en las reglas de caja'**
  String get activityCashRulesChanged;

  /// No description provided for @activityCashSessionClosed.
  ///
  /// In es, this message translates to:
  /// **'Cierre de caja'**
  String get activityCashSessionClosed;

  /// No description provided for @activityCategoryCreated.
  ///
  /// In es, this message translates to:
  /// **'Categoría del catálogo creada'**
  String get activityCategoryCreated;

  /// No description provided for @activityCategoryUpdated.
  ///
  /// In es, this message translates to:
  /// **'Categoría del catálogo cambiada'**
  String get activityCategoryUpdated;

  /// No description provided for @activityCenterBusinessDataChanged.
  ///
  /// In es, this message translates to:
  /// **'Cambio en los datos del negocio'**
  String get activityCenterBusinessDataChanged;

  /// No description provided for @activityCenterCreated.
  ///
  /// In es, this message translates to:
  /// **'Alta del centro'**
  String get activityCenterCreated;

  /// No description provided for @activityCenterModulesChanged.
  ///
  /// In es, this message translates to:
  /// **'Cambio en los módulos del centro'**
  String get activityCenterModulesChanged;

  /// No description provided for @activityCenterModulesProposed.
  ///
  /// In es, this message translates to:
  /// **'Módulos encendidos por el tipo de centro'**
  String get activityCenterModulesProposed;

  /// No description provided for @activityCenterStatusChanged.
  ///
  /// In es, this message translates to:
  /// **'Cambio del estado del centro'**
  String get activityCenterStatusChanged;

  /// No description provided for @activityCenterUpdated.
  ///
  /// In es, this message translates to:
  /// **'Cambio en los datos del centro'**
  String get activityCenterUpdated;

  /// No description provided for @activityClientsImported.
  ///
  /// In es, this message translates to:
  /// **'Importación de fichas'**
  String get activityClientsImported;

  /// No description provided for @activityClientsMerged.
  ///
  /// In es, this message translates to:
  /// **'Fusión de dos fichas'**
  String get activityClientsMerged;

  /// No description provided for @activityClientAnonymized.
  ///
  /// In es, this message translates to:
  /// **'Ficha suprimida'**
  String get activityClientAnonymized;

  /// No description provided for @activityClientAuthorizationRecorded.
  ///
  /// In es, this message translates to:
  /// **'Autorización de una ficha cambiada'**
  String get activityClientAuthorizationRecorded;

  /// No description provided for @activityClientCreditRefunded.
  ///
  /// In es, this message translates to:
  /// **'Saldo a favor devuelto'**
  String get activityClientCreditRefunded;

  /// No description provided for @activityClientRectified.
  ///
  /// In es, this message translates to:
  /// **'Datos de una ficha rectificados'**
  String get activityClientRectified;

  /// No description provided for @activityClientRegistered.
  ///
  /// In es, this message translates to:
  /// **'Alta de una ficha'**
  String get activityClientRegistered;

  /// No description provided for @activityClientTagCreated.
  ///
  /// In es, this message translates to:
  /// **'Etiqueta creada'**
  String get activityClientTagCreated;

  /// No description provided for @activityClientTagUpdated.
  ///
  /// In es, this message translates to:
  /// **'Etiqueta cambiada'**
  String get activityClientTagUpdated;

  /// No description provided for @activityClinicalPermissionGranted.
  ///
  /// In es, this message translates to:
  /// **'Permiso clínico concedido'**
  String get activityClinicalPermissionGranted;

  /// No description provided for @activityClinicalPermissionRevoked.
  ///
  /// In es, this message translates to:
  /// **'Permiso clínico retirado'**
  String get activityClinicalPermissionRevoked;

  /// No description provided for @activityClinicalRulesChanged.
  ///
  /// In es, this message translates to:
  /// **'Cambio en las reglas clínicas'**
  String get activityClinicalRulesChanged;

  /// No description provided for @activityDataExportDownloaded.
  ///
  /// In es, this message translates to:
  /// **'Copia de los datos descargada'**
  String get activityDataExportDownloaded;

  /// No description provided for @activityDataExportRequested.
  ///
  /// In es, this message translates to:
  /// **'Copia de los datos pedida'**
  String get activityDataExportRequested;

  /// No description provided for @activityDepositResolved.
  ///
  /// In es, this message translates to:
  /// **'Adelanto de una cita que no se hizo, decidido'**
  String get activityDepositResolved;

  /// No description provided for @activityDeviceLinked.
  ///
  /// In es, this message translates to:
  /// **'Dispositivo vinculado'**
  String get activityDeviceLinked;

  /// No description provided for @activityDeviceUnlinked.
  ///
  /// In es, this message translates to:
  /// **'Dispositivo desvinculado'**
  String get activityDeviceUnlinked;

  /// No description provided for @activityEmployeeBlocked.
  ///
  /// In es, this message translates to:
  /// **'Rato bloqueado en la agenda'**
  String get activityEmployeeBlocked;

  /// No description provided for @activityEmployeeUnblocked.
  ///
  /// In es, this message translates to:
  /// **'Bloqueo de la agenda quitado'**
  String get activityEmployeeUnblocked;

  /// No description provided for @activityEmployeeCreated.
  ///
  /// In es, this message translates to:
  /// **'Alta en el equipo'**
  String get activityEmployeeCreated;

  /// No description provided for @activityEmployeeUpdated.
  ///
  /// In es, this message translates to:
  /// **'Cambio en una ficha del equipo'**
  String get activityEmployeeUpdated;

  /// No description provided for @activityEmployeeLevelCreated.
  ///
  /// In es, this message translates to:
  /// **'Nivel del equipo creado'**
  String get activityEmployeeLevelCreated;

  /// No description provided for @activityEmployeeLevelUpdated.
  ///
  /// In es, this message translates to:
  /// **'Nivel del equipo cambiado'**
  String get activityEmployeeLevelUpdated;

  /// No description provided for @activityMessageTemplateChanged.
  ///
  /// In es, this message translates to:
  /// **'Texto de un mensaje cambiado'**
  String get activityMessageTemplateChanged;

  /// No description provided for @activityMessageTemplateReset.
  ///
  /// In es, this message translates to:
  /// **'Texto de un mensaje devuelto al propuesto'**
  String get activityMessageTemplateReset;

  /// No description provided for @activityPaymentMethodsOrdered.
  ///
  /// In es, this message translates to:
  /// **'Métodos de pago reordenados'**
  String get activityPaymentMethodsOrdered;

  /// No description provided for @activityPaymentMethodChanged.
  ///
  /// In es, this message translates to:
  /// **'Método de pago aceptado o retirado'**
  String get activityPaymentMethodChanged;

  /// No description provided for @activityPaymentMethodFeeChanged.
  ///
  /// In es, this message translates to:
  /// **'Comisión de un método de pago cambiada'**
  String get activityPaymentMethodFeeChanged;

  /// No description provided for @activityPinChanged.
  ///
  /// In es, this message translates to:
  /// **'Cambio de PIN'**
  String get activityPinChanged;

  /// No description provided for @activityPinLocked.
  ///
  /// In es, this message translates to:
  /// **'PIN bloqueado por intentos fallidos'**
  String get activityPinLocked;

  /// No description provided for @activityPinReset.
  ///
  /// In es, this message translates to:
  /// **'PIN restablecido'**
  String get activityPinReset;

  /// No description provided for @activityProductCreated.
  ///
  /// In es, this message translates to:
  /// **'Producto creado'**
  String get activityProductCreated;

  /// No description provided for @activityProductUpdated.
  ///
  /// In es, this message translates to:
  /// **'Producto cambiado'**
  String get activityProductUpdated;

  /// No description provided for @activityResourceBlocked.
  ///
  /// In es, this message translates to:
  /// **'Bloqueo puesto a un espacio o una máquina'**
  String get activityResourceBlocked;

  /// No description provided for @activityResourceUnblocked.
  ///
  /// In es, this message translates to:
  /// **'Bloqueo quitado a un espacio o una máquina'**
  String get activityResourceUnblocked;

  /// No description provided for @activitySaleClientAssigned.
  ///
  /// In es, this message translates to:
  /// **'Venta asignada a una ficha'**
  String get activitySaleClientAssigned;

  /// No description provided for @activitySaleDiscountApproved.
  ///
  /// In es, this message translates to:
  /// **'Descuento aprobado'**
  String get activitySaleDiscountApproved;

  /// No description provided for @activitySalePartiallyRefunded.
  ///
  /// In es, this message translates to:
  /// **'Devolución de parte de una venta'**
  String get activitySalePartiallyRefunded;

  /// No description provided for @activitySaleVoided.
  ///
  /// In es, this message translates to:
  /// **'Venta anulada'**
  String get activitySaleVoided;

  /// No description provided for @activityScheduleExceptionAdded.
  ///
  /// In es, this message translates to:
  /// **'Ausencia o cambio de turno añadido'**
  String get activityScheduleExceptionAdded;

  /// No description provided for @activityScheduleExceptionRemoved.
  ///
  /// In es, this message translates to:
  /// **'Ausencia o cambio de turno quitado'**
  String get activityScheduleExceptionRemoved;

  /// No description provided for @activitySchedulePatternAssigned.
  ///
  /// In es, this message translates to:
  /// **'Horario de trabajo asignado'**
  String get activitySchedulePatternAssigned;

  /// No description provided for @activityServiceCreated.
  ///
  /// In es, this message translates to:
  /// **'Servicio creado'**
  String get activityServiceCreated;

  /// No description provided for @activityServiceUpdated.
  ///
  /// In es, this message translates to:
  /// **'Servicio cambiado'**
  String get activityServiceUpdated;

  /// No description provided for @activityProfessionalServicesSet.
  ///
  /// In es, this message translates to:
  /// **'Servicios de alguien del equipo cambiados'**
  String get activityProfessionalServicesSet;

  /// No description provided for @activitySessionNoteTemplateCreated.
  ///
  /// In es, this message translates to:
  /// **'Plantilla de notas creada'**
  String get activitySessionNoteTemplateCreated;

  /// No description provided for @activitySessionNoteTemplateUpdated.
  ///
  /// In es, this message translates to:
  /// **'Plantilla de notas cambiada'**
  String get activitySessionNoteTemplateUpdated;

  /// No description provided for @activityShiftTemplateCreated.
  ///
  /// In es, this message translates to:
  /// **'Turno creado'**
  String get activityShiftTemplateCreated;

  /// No description provided for @activityShiftTemplateUpdated.
  ///
  /// In es, this message translates to:
  /// **'Turno cambiado'**
  String get activityShiftTemplateUpdated;

  /// No description provided for @activityStepSkipped.
  ///
  /// In es, this message translates to:
  /// **'Paso de una cita omitido'**
  String get activityStepSkipped;

  /// No description provided for @activityTemplateBaseAdopted.
  ///
  /// In es, this message translates to:
  /// **'Texto base adoptado'**
  String get activityTemplateBaseAdopted;

  /// No description provided for @activityTemplateCreated.
  ///
  /// In es, this message translates to:
  /// **'Documento creado'**
  String get activityTemplateCreated;

  /// No description provided for @activityTemplatePublished.
  ///
  /// In es, this message translates to:
  /// **'Versión de un documento publicada'**
  String get activityTemplatePublished;

  /// No description provided for @activityTemplateUpdated.
  ///
  /// In es, this message translates to:
  /// **'Documento cambiado'**
  String get activityTemplateUpdated;

  /// No description provided for @activityTicketPrinterChanged.
  ///
  /// In es, this message translates to:
  /// **'Cambio en la impresora de tickets'**
  String get activityTicketPrinterChanged;

  /// No description provided for @reportSales.
  ///
  /// In es, this message translates to:
  /// **'Ventas'**
  String get reportSales;

  /// No description provided for @reportProfessionals.
  ///
  /// In es, this message translates to:
  /// **'Profesionales'**
  String get reportProfessionals;

  /// No description provided for @reportAgenda.
  ///
  /// In es, this message translates to:
  /// **'Agenda'**
  String get reportAgenda;

  /// No description provided for @reportCompliance.
  ///
  /// In es, this message translates to:
  /// **'Cumplimiento'**
  String get reportCompliance;

  /// No description provided for @reportCash.
  ///
  /// In es, this message translates to:
  /// **'Caja'**
  String get reportCash;

  /// No description provided for @reportSpanDay.
  ///
  /// In es, this message translates to:
  /// **'Día'**
  String get reportSpanDay;

  /// No description provided for @reportSpanWeek.
  ///
  /// In es, this message translates to:
  /// **'Semana'**
  String get reportSpanWeek;

  /// No description provided for @reportSpanMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes'**
  String get reportSpanMonth;

  /// No description provided for @reportSpanRange.
  ///
  /// In es, this message translates to:
  /// **'Fechas'**
  String get reportSpanRange;

  /// No description provided for @reportToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get reportToday;

  /// No description provided for @reportYesterday.
  ///
  /// In es, this message translates to:
  /// **'Ayer'**
  String get reportYesterday;

  /// No description provided for @reportWeek.
  ///
  /// In es, this message translates to:
  /// **'Esta semana'**
  String get reportWeek;

  /// No description provided for @reportLastWeek.
  ///
  /// In es, this message translates to:
  /// **'La semana pasada'**
  String get reportLastWeek;

  /// No description provided for @reportMonth.
  ///
  /// In es, this message translates to:
  /// **'Este mes'**
  String get reportMonth;

  /// No description provided for @reportLastMonth.
  ///
  /// In es, this message translates to:
  /// **'El mes pasado'**
  String get reportLastMonth;

  /// No description provided for @reportEarlier.
  ///
  /// In es, this message translates to:
  /// **'El periodo anterior'**
  String get reportEarlier;

  /// No description provided for @reportLater.
  ///
  /// In es, this message translates to:
  /// **'El periodo siguiente'**
  String get reportLater;

  /// No description provided for @reportVersus.
  ///
  /// In es, this message translates to:
  /// **'comparado con {previous}'**
  String reportVersus(String previous);

  /// No description provided for @reportUp.
  ///
  /// In es, this message translates to:
  /// **'Sube un {value} %'**
  String reportUp(String value);

  /// No description provided for @reportDown.
  ///
  /// In es, this message translates to:
  /// **'Baja un {value} %'**
  String reportDown(String value);

  /// No description provided for @reportDetails.
  ///
  /// In es, this message translates to:
  /// **'MÁS CIFRAS'**
  String get reportDetails;

  /// No description provided for @reportNow.
  ///
  /// In es, this message translates to:
  /// **'Ahora'**
  String get reportNow;

  /// No description provided for @reportBefore.
  ///
  /// In es, this message translates to:
  /// **'Antes'**
  String get reportBefore;

  /// No description provided for @reportQuiet.
  ///
  /// In es, this message translates to:
  /// **'Nada más que contar de este periodo.'**
  String get reportQuiet;

  /// No description provided for @reportPrevious.
  ///
  /// In es, this message translates to:
  /// **'Antes: {value}'**
  String reportPrevious(String value);

  /// No description provided for @reportPercent.
  ///
  /// In es, this message translates to:
  /// **'{value} %'**
  String reportPercent(String value);

  /// No description provided for @reportHours.
  ///
  /// In es, this message translates to:
  /// **'{value} h'**
  String reportHours(String value);

  /// No description provided for @reportTableEmpty.
  ///
  /// In es, this message translates to:
  /// **'Nada en este periodo.'**
  String get reportTableEmpty;

  /// No description provided for @reportShowAll.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{Ver 1 fila más} other{Ver {count} filas más}}'**
  String reportShowAll(int count);

  /// No description provided for @reportSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar en Excel'**
  String get reportSave;

  /// No description provided for @reportSaved.
  ///
  /// In es, this message translates to:
  /// **'Guardado.'**
  String get reportSaved;

  /// No description provided for @reportFileName.
  ///
  /// In es, this message translates to:
  /// **'informe-{block}-{from}-a-{to}.xlsx'**
  String reportFileName(String block, String from, String to);

  /// No description provided for @reportLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cargar el informe.'**
  String get reportLoadError;

  /// No description provided for @accessesCard.
  ///
  /// In es, this message translates to:
  /// **'QUIÉN HA VISTO QUÉ'**
  String get accessesCard;

  /// No description provided for @accessesAbout.
  ///
  /// In es, this message translates to:
  /// **'Cada vez que alguien abre la ficha clínica de alguien, o un documento, una nota o una foto suya, queda apuntado aquí.'**
  String get accessesAbout;

  /// No description provided for @accessesEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todavía nadie ha abierto una ficha clínica.'**
  String get accessesEmpty;

  /// No description provided for @accessesSomeone.
  ///
  /// In es, this message translates to:
  /// **'Alguien del equipo'**
  String get accessesSomeone;

  /// No description provided for @accessesSaw.
  ///
  /// In es, this message translates to:
  /// **'Vio {what} de {who}'**
  String accessesSaw(String what, String who);

  /// No description provided for @accessesRecord.
  ///
  /// In es, this message translates to:
  /// **'la ficha clínica'**
  String get accessesRecord;

  /// No description provided for @accessesDocument.
  ///
  /// In es, this message translates to:
  /// **'un documento firmado'**
  String get accessesDocument;

  /// No description provided for @accessesQuestionnaire.
  ///
  /// In es, this message translates to:
  /// **'un cuestionario'**
  String get accessesQuestionnaire;

  /// No description provided for @accessesNote.
  ///
  /// In es, this message translates to:
  /// **'una nota de sesión'**
  String get accessesNote;

  /// No description provided for @accessesPhoto.
  ///
  /// In es, this message translates to:
  /// **'una foto'**
  String get accessesPhoto;

  /// No description provided for @accessesGone.
  ///
  /// In es, this message translates to:
  /// **'una ficha suprimida'**
  String get accessesGone;

  /// No description provided for @accessesMore.
  ///
  /// In es, this message translates to:
  /// **'Ver más antiguos'**
  String get accessesMore;

  /// No description provided for @offlineNotice.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión. La agenda se ve como estaba. Puedes marcar llegadas, e iniciar y finalizar servicios: se envían solos al volver la conexión. Lo demás tiene que esperar.'**
  String get offlineNotice;

  /// No description provided for @offlineNoticePending.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{Sin conexión. Hay 1 cosa apuntada en la tablet: se envía sola al volver la conexión.} other{Sin conexión. Hay {count} cosas apuntadas en la tablet: se envían solas al volver la conexión.}}'**
  String offlineNoticePending(int count);

  /// No description provided for @offlineSending.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{Queda 1 cosa apuntada sin conexión por enviar. Se envía sola.} other{Quedan {count} cosas apuntadas sin conexión por enviar. Se envían solas.}}'**
  String offlineSending(int count);

  /// No description provided for @offlineSynced.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{Ha vuelto la conexión: se ha enviado lo que se apuntó sin ella.} other{Ha vuelto la conexión: se han enviado las {count} cosas que se apuntaron sin ella.}}'**
  String offlineSynced(int count);

  /// No description provided for @offlineSyncedSome.
  ///
  /// In es, this message translates to:
  /// **'Ha vuelto la conexión. {applied, plural, =0{} one{Se ha enviado 1 cosa. } other{Se han enviado {applied}. }}{rejected, plural, one{1 no se ha podido aplicar:} other{{rejected} no se han podido aplicar:}}'**
  String offlineSyncedSome(int applied, int rejected);

  /// No description provided for @offlineRejected.
  ///
  /// In es, this message translates to:
  /// **'{what} · {about}: {why}'**
  String offlineRejected(String what, String about, String why);

  /// No description provided for @offlineArrived.
  ///
  /// In es, this message translates to:
  /// **'La llegada'**
  String get offlineArrived;

  /// No description provided for @offlineStarted.
  ///
  /// In es, this message translates to:
  /// **'El inicio'**
  String get offlineStarted;

  /// No description provided for @offlineFinished.
  ///
  /// In es, this message translates to:
  /// **'El fin'**
  String get offlineFinished;

  /// No description provided for @offlineNoReason.
  ///
  /// In es, this message translates to:
  /// **'el servidor no lo ha admitido'**
  String get offlineNoReason;

  /// No description provided for @offlineDismiss.
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get offlineDismiss;

  /// No description provided for @alertsUnknown.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión no se puede saber si su ficha tiene alertas. Si las tiene, hay que tenerlas en cuenta antes de empezar.'**
  String get alertsUnknown;

  /// No description provided for @alertsUnknownAck.
  ///
  /// In es, this message translates to:
  /// **'Se ha tenido en cuenta'**
  String get alertsUnknownAck;

  /// No description provided for @clientVisitsTitle.
  ///
  /// In es, this message translates to:
  /// **'CITAS'**
  String get clientVisitsTitle;

  /// No description provided for @clientVisitsUpcoming.
  ///
  /// In es, this message translates to:
  /// **'POR DELANTE'**
  String get clientVisitsUpcoming;

  /// No description provided for @clientVisitsNoUpcoming.
  ///
  /// In es, this message translates to:
  /// **'Sin citas por delante'**
  String get clientVisitsNoUpcoming;

  /// No description provided for @clientVisitsHistory.
  ///
  /// In es, this message translates to:
  /// **'ANTERIORES'**
  String get clientVisitsHistory;

  /// No description provided for @clientVisitsMore.
  ///
  /// In es, this message translates to:
  /// **'Ver más'**
  String get clientVisitsMore;

  /// No description provided for @clientVisitService.
  ///
  /// In es, this message translates to:
  /// **'{service} · {professional}'**
  String clientVisitService(String service, String professional);

  /// No description provided for @clientVisitNotPerformed.
  ///
  /// In es, this message translates to:
  /// **'{service} (no realizado)'**
  String clientVisitNotPerformed(String service);

  /// No description provided for @clientVisitAwaitingDeposit.
  ///
  /// In es, this message translates to:
  /// **'Falta el adelanto'**
  String get clientVisitAwaitingDeposit;

  /// No description provided for @clientVisitInCenter.
  ///
  /// In es, this message translates to:
  /// **'Llegó'**
  String get clientVisitInCenter;

  /// No description provided for @clientVisitCancelled.
  ///
  /// In es, this message translates to:
  /// **'Cancelada'**
  String get clientVisitCancelled;

  /// No description provided for @clientVisitCancelledByCenter.
  ///
  /// In es, this message translates to:
  /// **'Cancelada por el centro'**
  String get clientVisitCancelledByCenter;

  /// No description provided for @clientVisitNoShow.
  ///
  /// In es, this message translates to:
  /// **'No se presentó'**
  String get clientVisitNoShow;

  /// No description provided for @clientVisitNothingDone.
  ///
  /// In es, this message translates to:
  /// **'No realizada'**
  String get clientVisitNothingDone;

  /// No description provided for @clientVisitUnclosed.
  ///
  /// In es, this message translates to:
  /// **'Sin cerrar'**
  String get clientVisitUnclosed;

  /// No description provided for @myDayEmptyHintBooking.
  ///
  /// In es, this message translates to:
  /// **'Si llega alguien sin cita, se le atiende desde aquí.'**
  String get myDayEmptyHintBooking;

  /// No description provided for @cashGlanceTitle.
  ///
  /// In es, this message translates to:
  /// **'CAJA'**
  String get cashGlanceTitle;

  /// No description provided for @cashGlanceClosed.
  ///
  /// In es, this message translates to:
  /// **'Cerrada'**
  String get cashGlanceClosed;

  /// No description provided for @cashGlanceNeedsOpening.
  ///
  /// In es, this message translates to:
  /// **'Para cobrar hay que abrirla.'**
  String get cashGlanceNeedsOpening;

  /// No description provided for @cashGlanceInCash.
  ///
  /// In es, this message translates to:
  /// **'en efectivo'**
  String get cashGlanceInCash;

  /// No description provided for @cashGlanceOpenSince.
  ///
  /// In es, this message translates to:
  /// **'Abierta desde el {day}'**
  String cashGlanceOpenSince(String day);

  /// No description provided for @cashGlanceStale.
  ///
  /// In es, this message translates to:
  /// **'Se quedó abierta de otro día. Ciérrala y abre la de hoy.'**
  String get cashGlanceStale;

  /// No description provided for @cashGlanceDayOver.
  ///
  /// In es, this message translates to:
  /// **'en efectivo. Todo atendido y cobrado.'**
  String get cashGlanceDayOver;

  /// No description provided for @cashGlanceError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido consultar la caja.'**
  String get cashGlanceError;

  /// No description provided for @teamCharging.
  ///
  /// In es, this message translates to:
  /// **'Puede cobrar sus citas'**
  String get teamCharging;

  /// No description provided for @teamChargingHint.
  ///
  /// In es, this message translates to:
  /// **'Cobra lo que atiende. No abre ni cierra la caja, ni ve las ventas de las demás.'**
  String get teamChargingHint;

  /// No description provided for @permissionCharging.
  ///
  /// In es, this message translates to:
  /// **'Permiso de cobrar'**
  String get permissionCharging;

  /// No description provided for @activityChargingPermissionGranted.
  ///
  /// In es, this message translates to:
  /// **'Permiso de cobrar concedido'**
  String get activityChargingPermissionGranted;

  /// No description provided for @activityChargingPermissionRevoked.
  ///
  /// In es, this message translates to:
  /// **'Permiso de cobrar retirado'**
  String get activityChargingPermissionRevoked;

  /// No description provided for @scheduleAffectedFrom.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 cita ya reservada de las dos semanas siguientes a ese día queda fuera de su horario.} other{{count} citas ya reservadas de las dos semanas siguientes a ese día quedan fuera de su horario.}} No se cancelan solas: revísalas en la agenda.'**
  String scheduleAffectedFrom(int count);

  /// No description provided for @flowOfTheVisit.
  ///
  /// In es, this message translates to:
  /// **'LO DE ANTES DE EMPEZAR'**
  String get flowOfTheVisit;

  /// No description provided for @stepLeftUndone.
  ///
  /// In es, this message translates to:
  /// **'No se hizo'**
  String get stepLeftUndone;

  /// No description provided for @documentDiscardDraft.
  ///
  /// In es, this message translates to:
  /// **'Descartar los cambios'**
  String get documentDiscardDraft;

  /// No description provided for @documentDiscardDraftHint.
  ///
  /// In es, this message translates to:
  /// **'Hay cambios guardados que aún no se han publicado.'**
  String get documentDiscardDraftHint;

  /// No description provided for @documentDiscardDraftAsk.
  ///
  /// In es, this message translates to:
  /// **'Se pierden los cambios guardados. Lo que está en uso sigue como está.'**
  String get documentDiscardDraftAsk;

  /// No description provided for @activityTemplateDiscarded.
  ///
  /// In es, this message translates to:
  /// **'Documento sin publicar descartado'**
  String get activityTemplateDiscarded;

  /// No description provided for @activityTemplateDraftDiscarded.
  ///
  /// In es, this message translates to:
  /// **'Cambios de un documento descartados'**
  String get activityTemplateDraftDiscarded;

  /// No description provided for @saleSoldBy.
  ///
  /// In es, this message translates to:
  /// **'Lo vendió {name}'**
  String saleSoldBy(String name);

  /// No description provided for @saleSellerAsk.
  ///
  /// In es, this message translates to:
  /// **'¿Quién lo vendió?'**
  String get saleSellerAsk;

  /// No description provided for @saleSellerNobody.
  ///
  /// In es, this message translates to:
  /// **'Nadie en concreto'**
  String get saleSellerNobody;

  /// No description provided for @catalogTax.
  ///
  /// In es, this message translates to:
  /// **'IMPUESTO'**
  String get catalogTax;

  /// No description provided for @myMomentLate.
  ///
  /// In es, this message translates to:
  /// **'{minutes} min tarde'**
  String myMomentLate(int minutes);

  /// No description provided for @myMomentOverrun.
  ///
  /// In es, this message translates to:
  /// **'Se alarga {minutes} min'**
  String myMomentOverrun(int minutes);

  /// No description provided for @activityEveryone.
  ///
  /// In es, this message translates to:
  /// **'Todo el equipo'**
  String get activityEveryone;

  /// No description provided for @teamRosterCard.
  ///
  /// In es, this message translates to:
  /// **'CUADRANTE'**
  String get teamRosterCard;

  /// No description provided for @teamRosterPrevious.
  ///
  /// In es, this message translates to:
  /// **'Semana anterior'**
  String get teamRosterPrevious;

  /// No description provided for @teamRosterNext.
  ///
  /// In es, this message translates to:
  /// **'Semana siguiente'**
  String get teamRosterNext;

  /// No description provided for @teamRosterThisWeek.
  ///
  /// In es, this message translates to:
  /// **'Esta semana'**
  String get teamRosterThisWeek;

  /// No description provided for @teamRosterNobody.
  ///
  /// In es, this message translates to:
  /// **'Nadie atiende todavía. Cuando alguien tenga horario, saldrá aquí.'**
  String get teamRosterNobody;

  /// No description provided for @teamHandoverCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Tiene 1 cita por venir.} other{Tiene {count} citas por venir.}}'**
  String teamHandoverCount(int count);

  /// No description provided for @teamHandoverAbout.
  ///
  /// In es, this message translates to:
  /// **'Mientras las tenga no puede dejar de atender. Pásalas de una vez a otra persona: las que no quepan se quedan como están y te decimos cuáles son.'**
  String get teamHandoverAbout;

  /// No description provided for @teamHandoverNobody.
  ///
  /// In es, this message translates to:
  /// **'No hay nadie más que atienda a quien pasárselas: muévelas o cancélalas desde la agenda.'**
  String get teamHandoverNobody;

  /// No description provided for @teamHandoverTo.
  ///
  /// In es, this message translates to:
  /// **'PASARLAS A'**
  String get teamHandoverTo;

  /// No description provided for @teamHandoverDo.
  ///
  /// In es, this message translates to:
  /// **'Pasar las citas'**
  String get teamHandoverDo;

  /// No description provided for @teamHandoverMoved.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{No se ha podido pasar ninguna cita a {name}.} =1{1 cita pasada a {name}.} other{{count} citas pasadas a {name}.}}'**
  String teamHandoverMoved(int count, String name);

  /// No description provided for @teamHandoverLeft.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Esta no ha cabido y sigue como estaba. Muévela desde la agenda:} other{Estas {count} no han cabido y siguen como estaban. Muévelas desde la agenda:}}'**
  String teamHandoverLeft(int count);

  /// No description provided for @catalogVariantNoPhases.
  ///
  /// In es, this message translates to:
  /// **'Sin fases propias'**
  String get catalogVariantNoPhases;

  /// No description provided for @catalogVariantOwnPhases.
  ///
  /// In es, this message translates to:
  /// **'Con fases propias'**
  String get catalogVariantOwnPhases;

  /// No description provided for @catalogVariantByLevel.
  ///
  /// In es, this message translates to:
  /// **'SU PRECIO SEGÚN EL NIVEL (EN BLANCO, EL DE LA VARIANTE)'**
  String get catalogVariantByLevel;

  /// No description provided for @activityAbout2.
  ///
  /// In es, this message translates to:
  /// **'{what}: {subject}'**
  String activityAbout2(String what, String subject);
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
