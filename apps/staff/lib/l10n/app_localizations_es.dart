// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Embed';

  @override
  String get rotateDevice => 'Gira la tablet para usarla en horizontal.';

  @override
  String get updateTitle => 'Actualiza la app';

  @override
  String get updateBody =>
      'Esta versión ya no es compatible con el servidor. Instala la última versión para continuar.';

  @override
  String linkTitle(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'computer': 'Vincula este ordenador',
      'other': 'Vincula esta tablet',
    });
    return '$_temp0';
  }

  @override
  String linkBody(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'computer': 'Solo hace falta una vez. Ponle un nombre para reconocerlo y entra con tu cuenta de administración.',
      'other': 'Solo hace falta una vez. Ponle un nombre para reconocerla y entra con tu cuenta de administración.',
    });
    return '$_temp0';
  }

  @override
  String linkDeviceNameLabel(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'computer': 'Nombre del ordenador',
      'other': 'Nombre de la tablet',
    });
    return '$_temp0';
  }

  @override
  String linkDeviceNameHint(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'computer': 'Ordenador de recepción',
      'other': 'Tablet de recepción',
    });
    return '$_temp0';
  }

  @override
  String get linkDeviceNameRequired =>
      'Escribe un nombre de hasta 80 caracteres.';

  @override
  String get linkAction => 'Entrar con mi cuenta';

  @override
  String get pinWhoAreYou => '¿QUIÉN ERES?';

  @override
  String get pinEnter => 'Introduce tu PIN';

  @override
  String get pinChooseName => 'Toca tu nombre para entrar';

  @override
  String get pinWithoutPin => 'Sin PIN. Pídeselo a administración.';

  @override
  String get pinSubmit => 'Entrar';

  @override
  String get pinDelete => 'Borrar el último dígito';

  @override
  String get pinForgotten =>
      'Si has olvidado tu PIN, pídeselo a administración.';

  @override
  String get pinAdministratorAccess => 'Soy de administración y no tengo PIN';

  @override
  String get pinEmployeesError => 'No se ha podido cargar el equipo.';

  @override
  String get retry => 'Reintentar';

  @override
  String noticeDeviceUnlinked(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'computer': 'Este ordenador se ha desvinculado del centro. Administración tiene que vincularlo de nuevo.',
      'other': 'Esta tablet se ha desvinculado del centro. Administración tiene que vincularla de nuevo.',
    });
    return '$_temp0';
  }

  @override
  String get noticeEmployeeChanged =>
      'Tu sesión se ha cerrado porque tus permisos han cambiado. Vuelve a entrar.';

  @override
  String get noticeSessionExpired => 'La sesión ha caducado. Vuelve a entrar.';

  @override
  String get errorWrongPin => 'PIN incorrecto.';

  @override
  String get errorPinLocked =>
      'Demasiados intentos. Vuelve a probar dentro de 5 minutos o pide a administración que te cambie el PIN.';

  @override
  String get errorNotAdministrator =>
      'Esa cuenta no administra ningún centro activo.';

  @override
  String get errorIdentityFailed =>
      'No se ha podido completar la identificación. Inténtalo de nuevo.';

  @override
  String get errorCurrentPinWrong => 'El PIN actual no es correcto.';

  @override
  String get errorPinInUse =>
      'Ese PIN ya lo usa otra persona del centro. Elige otro.';

  @override
  String get errorCenterSuspended =>
      'El centro está suspendido: no se pueden hacer cambios.';

  @override
  String get errorUnreachable =>
      'No hay conexión con el servidor. Comprueba el wifi e inténtalo de nuevo.';

  @override
  String get errorUnexpected => 'Algo ha fallado. Inténtalo de nuevo.';

  @override
  String get blockedTitle => 'Centro bloqueado';

  @override
  String get blockedBody =>
      'Este centro no puede usar la app en este momento. Contacta con soporte.';

  @override
  String get suspendedBanner =>
      'Cuenta suspendida, regulariza tu pago. Mientras tanto la app es solo de consulta.';

  @override
  String get sectionAgenda => 'Agenda';

  @override
  String get sectionMyDay => 'Mi día';

  @override
  String get sectionCash => 'Caja';

  @override
  String cashOpenSince(String time) {
    return 'desde las $time';
  }

  @override
  String get cashLoadError => 'No se ha podido cargar la caja.';

  @override
  String get cashClosedTitle => 'La caja está cerrada.';

  @override
  String get cashClosedBody =>
      'Para cobrar hay que abrirla. Cuenta el efectivo que hay de fondo y apúntalo.';

  @override
  String get cashOpeningFloat => 'Efectivo de fondo';

  @override
  String get cashOpen => 'Abrir la caja';

  @override
  String get cashOpenError =>
      'No se ha podido abrir la caja. Inténtalo de nuevo.';

  @override
  String get cashPending => 'POR COBRAR';

  @override
  String get cashNothingPending => 'Nada por cobrar ahora.';

  @override
  String get cashDepositsUndecided => 'ADELANTOS POR DECIDIR';

  @override
  String cashDepositOf(String day, String amount) {
    return 'Cita del $day, que no se hizo · adelanto de $amount';
  }

  @override
  String get cashDepositDecide => 'Decidir';

  @override
  String get cashDepositPending => 'Por decidir';

  @override
  String get cashPendingError =>
      'No se ha podido cargar lo que hay por cobrar.';

  @override
  String get cashAllFinished => 'Finalizada';

  @override
  String get cashStillOpen => 'En curso';

  @override
  String cashDepositPaid(String amount) {
    return 'adelanto de $amount ya pagado';
  }

  @override
  String get cashCharge => 'Cobrar';

  @override
  String get cashInDrawer => 'EN CAJA';

  @override
  String cashExpectedWithFloat(String amount) {
    return 'en efectivo, con el fondo de $amount';
  }

  @override
  String get cashMovementAction => 'Entrada o salida de efectivo';

  @override
  String get cashCloseAction => 'Cerrar la caja';

  @override
  String get cashBack => 'Volver a la caja';

  @override
  String get cashMovementTitle => 'Entrada o salida de efectivo';

  @override
  String get cashMovementOut => 'Sale de la caja';

  @override
  String get cashMovementIn => 'Entra en la caja';

  @override
  String get cashAmount => 'Importe';

  @override
  String get cashMovementReason => 'Motivo';

  @override
  String get cashMovementSave => 'Anotar';

  @override
  String get cashSaveError => 'No se ha podido guardar. Inténtalo de nuevo.';

  @override
  String get cashCloseTitle => 'Cerrar la caja';

  @override
  String get cashCloseBody =>
      'Cuenta el efectivo del cajón y apunta lo que hay. Si no cuadra con lo esperado, la diferencia queda anotada: no se ajusta nada.';

  @override
  String get cashExpected => 'Debería haber';

  @override
  String get cashBreakdownCharged => 'Cobrado en efectivo';

  @override
  String get cashBreakdownIn => 'Entradas';

  @override
  String get cashBreakdownOut => 'Salidas';

  @override
  String get cashBreakdownRefunded => 'Devuelto en efectivo';

  @override
  String get cashCounted => 'Efectivo contado';

  @override
  String get cashCloseConfirm => 'Cerrar la caja';

  @override
  String get cashClosedDone => 'Caja cerrada';

  @override
  String get cashBalanced => 'Cuadra: no sobra ni falta nada.';

  @override
  String cashOver(String amount) {
    return 'Sobran $amount.';
  }

  @override
  String cashShort(String amount) {
    return 'Faltan $amount.';
  }

  @override
  String get cashDone => 'Listo';

  @override
  String get cashFailureClosed =>
      'La caja está cerrada. Hay que abrirla para seguir.';

  @override
  String get cashFailureAlreadyOpen =>
      'La caja ya estaba abierta desde otra tablet.';

  @override
  String get cashFailureAmount =>
      'Ese importe no vale: no puede salir más efectivo del que hay.';

  @override
  String get cashFailurePayment =>
      'El pago no cuadra con lo que se debe. Revisa el importe.';

  @override
  String get cashFailureOutdated =>
      'La venta ha cambiado desde otra tablet. Aquí la ves como está ahora.';

  @override
  String get cashFailureDiscount =>
      'Ese descuento no vale: no puede pasar del importe de la venta.';

  @override
  String get cashFailureApproval => 'Ese PIN no es de administración.';

  @override
  String get cashFailureBuyer =>
      'Los datos de quien compra no valen para ese comprobante. Revisa el número de su documento.';

  @override
  String get saleTitle => 'Cobrar';

  @override
  String get saleViewTitle => 'Venta';

  @override
  String get saleLoadError => 'No se ha podido preparar la venta.';

  @override
  String get saleLines => 'LO QUE SE COBRA';

  @override
  String get saleTaxBase => 'Base';

  @override
  String get saleTax => 'Impuesto';

  @override
  String get saleTotal => 'Total';

  @override
  String get saleDeposit => 'Adelanto ya pagado';

  @override
  String get saleCredit => 'Saldo a favor';

  @override
  String get saleDue => 'A cobrar';

  @override
  String get salePayWith => 'CÓMO PAGA';

  @override
  String get saleCashReceived => 'Entrega en efectivo';

  @override
  String get saleCashExactHint => 'Déjalo vacío si entrega justo.';

  @override
  String get saleCashShort => 'No alcanza para lo que se debe.';

  @override
  String get saleSeveral => 'Pagar con varios métodos';

  @override
  String get saleSingle => 'Pagar con uno solo';

  @override
  String get saleSplitHint =>
      'Marca los métodos con los que paga. Escribe lo de cada uno y el último se lleva el resto.';

  @override
  String get salePartAmount => 'Importe';

  @override
  String get saleRest => 'el resto';

  @override
  String get saleSplitOver => 'Los importes pasan de lo que se debe.';

  @override
  String saleCreditAvailable(String amount) {
    return 'Tiene $amount de saldo a favor';
  }

  @override
  String saleCreditUsing(String amount) {
    return 'Usando $amount de su saldo a favor';
  }

  @override
  String get saleCreditUse => 'Usarlo todo';

  @override
  String get saleCreditDrop => 'No usarlo';

  @override
  String get saleCreditPart => 'Usar una parte';

  @override
  String get saleCreditChange => 'Cambiar';

  @override
  String get saleCreditAmount => 'Cuánto se usa';

  @override
  String get saleCreditUsePart => 'Usar';

  @override
  String saleCreditUseAmount(String amount) {
    return 'Usar $amount';
  }

  @override
  String saleCreditFits(String amount) {
    return 'En esta venta caben hasta $amount.';
  }

  @override
  String saleCreditTooMuch(String amount) {
    return 'No puede pasar de $amount.';
  }

  @override
  String get saleCreditError =>
      'No se ha podido cambiar el saldo a favor. Inténtalo de nuevo.';

  @override
  String get depositTitle => 'Su adelanto';

  @override
  String get depositBack => 'Volver';

  @override
  String get depositLoadError => 'No se ha podido consultar su adelanto.';

  @override
  String get depositNone => 'No hay ningún adelanto que resolver.';

  @override
  String depositHeld(String amount) {
    return 'Tenía pagado un adelanto de $amount';
  }

  @override
  String get depositAskCancelled => 'Canceló la cita. ¿Qué hacemos con él?';

  @override
  String get depositAskByCenter =>
      'La cita la canceló el centro. ¿Qué hacemos con él?';

  @override
  String get depositAskNoShow =>
      'No se presentó a la cita. ¿Qué hacemos con él?';

  @override
  String get depositAskNotPerformed =>
      'Vino, pero no se le hizo nada. ¿Qué hacemos con él?';

  @override
  String get depositToCredit => 'Dejarlo como saldo a favor';

  @override
  String get depositRefundWith => 'O DEVOLVÉRSELO CON';

  @override
  String depositRefund(String amount) {
    return 'Devolver $amount';
  }

  @override
  String get depositRefundAdminOnly =>
      'Devolverlo en dinero es cosa de administración.';

  @override
  String depositCredited(String amount) {
    return 'Su adelanto de $amount queda como saldo a favor.';
  }

  @override
  String depositRefunded(String amount) {
    return 'Su adelanto de $amount se ha devuelto.';
  }

  @override
  String depositRetained(String amount) {
    return 'Su adelanto de $amount se ha retenido, según las reglas del centro.';
  }

  @override
  String get depositResolveError =>
      'No se ha podido resolver. Inténtalo de nuevo.';

  @override
  String cashOpenSinceDay(String day, String time) {
    return 'desde el $day a las $time';
  }

  @override
  String get cashHistory => 'Cajas anteriores';

  @override
  String get historyPeriod => 'ÚLTIMOS 30 DÍAS';

  @override
  String get historyNone => 'No hay cajas en los últimos 30 días.';

  @override
  String get historyLoadError => 'No se han podido cargar las cajas.';

  @override
  String historySince(String time) {
    return 'Desde las $time';
  }

  @override
  String historyFromToDays(
    String fromDay,
    String from,
    String toDay,
    String to,
  ) {
    return 'Del $fromDay a las $from al $toDay a las $to';
  }

  @override
  String historyFromTo(String from, String to) {
    return 'De $from a $to';
  }

  @override
  String get historyBalanced => 'Cuadró';

  @override
  String historyOver(String amount) {
    return 'Sobraron $amount';
  }

  @override
  String historyShort(String amount) {
    return 'Faltaron $amount';
  }

  @override
  String get historyFloat => 'Fondo';

  @override
  String get historyExpected => 'Debía haber';

  @override
  String get historyCounted => 'Se contó';

  @override
  String get historyDifference => 'Diferencia';

  @override
  String get historyByMethod => 'POR MÉTODO';

  @override
  String historyMethodFee(String fee, String received) {
    return 'Comisión estimada $fee · te llegan $received';
  }

  @override
  String get historyMovements => 'ENTRADAS Y SALIDAS';

  @override
  String historySales(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver sus $count ventas',
      one: 'Ver su venta',
      zero: 'Sin ventas',
    );
    return '$_temp0';
  }

  @override
  String get cashSales => 'Ventas de la caja';

  @override
  String salesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count VENTAS',
      one: '1 VENTA',
    );
    return '$_temp0';
  }

  @override
  String get salesNone => 'Aún no se ha cobrado nada en esta caja.';

  @override
  String get salesLoadError => 'No se han podido cargar las ventas.';

  @override
  String get salesVoided => 'Anulada';

  @override
  String salesTicket(String number) {
    return 'Ticket $number';
  }

  @override
  String salesSoldBy(String name) {
    return 'cobró $name';
  }

  @override
  String salesMoreItems(String items, int count) {
    return '$items y $count más';
  }

  @override
  String salesForAppointmentAt(String time) {
    return 'cita de las $time';
  }

  @override
  String salesForAppointmentDay(String day, String time) {
    return 'cita del $day a las $time';
  }

  @override
  String salesForWalkIn(String time) {
    return 'atención sin cita de las $time';
  }

  @override
  String salesForDepositAt(String time) {
    return 'Adelanto de la cita de las $time';
  }

  @override
  String salesForDepositDay(String day, String time) {
    return 'Adelanto de la cita del $day a las $time';
  }

  @override
  String saleVoidWhich(String number, String items, String amount) {
    return 'Ticket $number · $items · $amount';
  }

  @override
  String get saleRefunded => 'Devuelto';

  @override
  String get saleRefundAction => 'Devolver una parte';

  @override
  String get saleRefundWhat => 'QUÉ SE DEVUELVE';

  @override
  String get saleRefundNotAll => 'Para devolverlo todo, la venta se anula.';

  @override
  String get saleRefundWay => 'CÓMO VUELVE EL DINERO';

  @override
  String get saleRefundConfirm => 'Devolver';

  @override
  String get saleRefunding => 'Devolviendo…';

  @override
  String get saleRefundCancel => 'No devolver nada';

  @override
  String get saleRefundError => 'No se ha podido devolver. Inténtalo de nuevo.';

  @override
  String get saleRefundDone => 'Devuelto.';

  @override
  String saleRefundMoney(String amount) {
    return '$amount vuelven en dinero.';
  }

  @override
  String saleRefundCredit(String amount) {
    return '$amount pasan a su saldo a favor.';
  }

  @override
  String get saleVoided => 'Esta venta está anulada.';

  @override
  String get saleVoidAction => 'Anular la venta';

  @override
  String get saleVoidReason => 'Motivo';

  @override
  String saleVoidRefund(String amount) {
    return 'CÓMO VUELVEN LOS $amount';
  }

  @override
  String get saleVoidToCredit => 'Saldo a favor';

  @override
  String get saleVoiding => 'Anulando…';

  @override
  String get saleVoidCancel => 'No anular';

  @override
  String get saleVoidError => 'No se ha podido anular. Inténtalo de nuevo.';

  @override
  String get cashQuickSale => 'Venta rápida';

  @override
  String get cashQuickSaleError =>
      'No se ha podido abrir la venta. Inténtalo de nuevo.';

  @override
  String get cashQuickSaleNoProducts =>
      'Para vender productos sin cita, dalos de alta en Ajustes → Catálogo → Productos.';

  @override
  String get saleEmpty => 'Aún no lleva nada.';

  @override
  String get saleEmptyHint => 'Añade lo que se lleva para poder cobrar.';

  @override
  String get saleProductAdd => 'Añadir producto';

  @override
  String get saleProducts => 'PRODUCTOS';

  @override
  String get saleProductsClose => 'Cerrar';

  @override
  String get saleProductSearch => 'Buscar producto';

  @override
  String get saleProductSearchNone => 'Ningún producto se llama así.';

  @override
  String get saleProductLess => 'Uno menos';

  @override
  String get saleProductMore => 'Uno más';

  @override
  String get saleProductError =>
      'No se ha podido cambiar el producto. Inténtalo de nuevo.';

  @override
  String get saleDiscount => 'Descuento';

  @override
  String saleDiscountRowPercent(String percent) {
    return 'Descuento ($percent %)';
  }

  @override
  String get saleDiscountAdd => 'Añadir descuento';

  @override
  String get saleLineDiscountAdd => 'Descuento';

  @override
  String get saleDiscountPercent => 'Porcentaje';

  @override
  String get saleDiscountAmount => 'Importe';

  @override
  String get saleDiscountValue => 'Cuánto';

  @override
  String get saleDiscountApply => 'Aplicar';

  @override
  String get saleDiscountRemove => 'Quitar';

  @override
  String saleDiscountOfPercent(String percent) {
    return 'Descuento del $percent %';
  }

  @override
  String saleDiscountOfAmount(String amount) {
    return 'Descuento de $amount';
  }

  @override
  String get saleDiscountError =>
      'No se ha podido cambiar el descuento. Inténtalo de nuevo.';

  @override
  String get saleApprovalNeeded =>
      'Este descuento pasa del límite del centro. Lo aprueba administración con su PIN.';

  @override
  String get saleApprovalPin => 'PIN de administración';

  @override
  String get saleApprove => 'Aprobar el descuento';

  @override
  String get saleApprovalError =>
      'No se ha podido aprobar. Inténtalo de nuevo.';

  @override
  String get saleDocument => 'COMPROBANTE';

  @override
  String get saleBuyerNone => 'Sin datos de quien compra.';

  @override
  String get salePaidDocumentPending =>
      'Se emite fuera de la app y se entrega aparte: el ticket no lo sustituye.';

  @override
  String get saleBuyerAdd => 'Poner sus datos';

  @override
  String get saleBuyerRemove => 'Quitar sus datos';

  @override
  String saleBuyerTaxpayerHint(String document) {
    return '$document: hace falta el documento de contribuyente y la razón social de quien compra.';
  }

  @override
  String saleBuyerIdentityHint(String document, String amount) {
    return '$document de más de $amount: hace falta el documento de quien compra.';
  }

  @override
  String saleBuyerNumber(String type) {
    return 'Número de $type';
  }

  @override
  String get saleBuyerName => 'Nombre';

  @override
  String saleBuyerFor(String who) {
    return 'A nombre de $who';
  }

  @override
  String saleBuyerNumberOptional(String type) {
    return '$type (opcional)';
  }

  @override
  String get saleBuyerOtherDocument => 'Otro documento';

  @override
  String get saleBuyerLegalName => 'Razón social';

  @override
  String get saleBuyerAddress => 'Dirección (opcional)';

  @override
  String get saleChange => 'Vuelto';

  @override
  String salePay(String amount) {
    return 'Cobrar $amount';
  }

  @override
  String get salePaying => 'Cobrando…';

  @override
  String get salePayError => 'No se ha podido cobrar. Inténtalo de nuevo.';

  @override
  String get saleNothingDue =>
      'Lo ya pagado y el saldo a favor lo cubren todo: no hay nada que cobrar.';

  @override
  String get saleCloseSettled => 'Dar por cobrada';

  @override
  String get salePaid => 'Cobrado.';

  @override
  String get saleTicketPrint => 'Imprimir el ticket';

  @override
  String get ticketPrinting => 'Imprimiendo…';

  @override
  String get saleTicketPrintError =>
      'No se ha podido imprimir el ticket. Comprueba que la impresora está encendida y conectada, y vuelve a intentarlo.';

  @override
  String get saleTicketView => 'Ver el ticket';

  @override
  String get saleTicketTitle => 'Ticket';

  @override
  String get saleTicketBack => 'Volver al cobro';

  @override
  String get saleTicketLoadError => 'No se ha podido abrir el ticket.';

  @override
  String get saleTicketEmail => 'Email para enviar el ticket';

  @override
  String get saleTicketSend => 'Enviar el ticket';

  @override
  String get saleTicketWhatsapp => 'Pasar el ticket por WhatsApp';

  @override
  String get saleTicketWhatsappPhone => 'WhatsApp, con el prefijo (+51…)';

  @override
  String get saleTicketWhatsappOpened =>
      'WhatsApp se ha abierto con el mensaje y el enlace al ticket: solo falta enviarlo.';

  @override
  String get saleTicketWhatsappError =>
      'No se ha podido abrir WhatsApp en este dispositivo.';

  @override
  String get cashFailurePhone =>
      'Falta el número de WhatsApp, con el prefijo del país.';

  @override
  String get saleTicketSending => 'Enviando…';

  @override
  String saleTicketSent(String email) {
    return 'Enviado a $email.';
  }

  @override
  String saleTicketNotSent(String email) {
    return 'El correo a $email no ha salido. Puedes reintentarlo.';
  }

  @override
  String get saleTicketError => 'No se ha podido enviar. Inténtalo de nuevo.';

  @override
  String get cashFailureEmail => 'Falta un email válido al que enviarlo.';

  @override
  String get clientsSearchHint => 'Nombre, teléfono o documento';

  @override
  String clientsCount(int count, String singular, String plural) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count $plural',
      one: '1 $singular',
    );
    return '$_temp0';
  }

  @override
  String clientsNone(String clients) {
    return 'Aún no hay $clients.';
  }

  @override
  String clientsNotFound(String none) {
    return '$none con ese nombre, teléfono o documento.';
  }

  @override
  String get clientsMissingData => 'Faltan datos';

  @override
  String get clientsNextAppointment => 'PRÓXIMA CITA';

  @override
  String get clientsLastVisit => 'ÚLTIMA VISITA';

  @override
  String get clientsNeverCame => 'Aún no ha venido';

  @override
  String get clientsLoadMore => 'Ver más';

  @override
  String clientsLoadError(String theClients) {
    return 'No se han podido cargar $theClients.';
  }

  @override
  String clientBack(String clients) {
    return 'Volver a $clients';
  }

  @override
  String get clientTabSummary => 'Resumen';

  @override
  String get clientTabClinical => 'Ficha clínica';

  @override
  String get clientTabPhotos => 'Fotos';

  @override
  String get clientTabDocuments => 'Documentos';

  @override
  String get clinicalAlerts => 'ALERTAS';

  @override
  String get alertKindAllergy => 'Alergia';

  @override
  String get alertKindContraindication => 'Contraindicación';

  @override
  String get alertKindQuestionnaire => 'De su cuestionario de salud';

  @override
  String get alertAdd => 'Anotar una alerta';

  @override
  String get alertDescription => 'Qué hay que tener en cuenta';

  @override
  String get alertRemove => 'Retirar';

  @override
  String get alertRemoveAsk => '¿Retirarla? Deja de avisar, pero no se borra.';

  @override
  String get clinicalSave => 'Guardar';

  @override
  String get clinicalSaveError =>
      'No se ha podido guardar. Inténtalo de nuevo.';

  @override
  String get allergyAdd => 'Anotar una prueba';

  @override
  String get allergyDate => 'Fecha';

  @override
  String get allergySubstance => 'Producto o sustancia';

  @override
  String get allergyResult => 'Resultado';

  @override
  String get clinicalQuestionnaire => 'CUESTIONARIO DE SALUD';

  @override
  String get questionnaireValid => 'Vigente';

  @override
  String questionnaireValidUntil(String date) {
    return 'Vigente hasta el $date';
  }

  @override
  String get questionnaireExpired => 'Caducado';

  @override
  String get questionnaireMissing => 'Sin rellenar';

  @override
  String get clinicalNoAnswers => 'Sin respuestas todavía.';

  @override
  String get clinicalNotes => 'NOTAS DE SESIÓN';

  @override
  String get clinicalNoNotes => 'Ninguna todavía.';

  @override
  String get noteUnfinished => 'Sin terminar';

  @override
  String get clinicalDocuments => 'DOCUMENTOS FIRMADOS';

  @override
  String get clinicalNoDocuments => 'Ninguno todavía.';

  @override
  String get documentOpen => 'Ver';

  @override
  String get documentUnsealed => 'Sin cerrar';

  @override
  String documentValidUntil(String day) {
    return 'Vale hasta el $day';
  }

  @override
  String documentExpiredOn(String day) {
    return 'Caducó el $day';
  }

  @override
  String visitConsentCovered(String day) {
    return 'No firmó en esta cita: seguía vigente el del $day.';
  }

  @override
  String get visitTitle => 'Cita';

  @override
  String get visitBack => 'Volver a la ficha';

  @override
  String get visitGoTo => 'Ir a la cita';

  @override
  String get visitLoadError => 'No se ha podido cargar la cita.';

  @override
  String visitWith(String name) {
    return 'con $name';
  }

  @override
  String get visitServiceNotDone => 'No realizado';

  @override
  String visitReason(String reason) {
    return '«$reason»';
  }

  @override
  String visitClosedBy(String name, String when) {
    return 'lo apuntó $name, $when';
  }

  @override
  String visitClosedAt(String when) {
    return 'apuntado el $when';
  }

  @override
  String get visitServiceNothing => 'De este servicio no hay nada apuntado.';

  @override
  String get visitConsent => 'CONSENTIMIENTO';

  @override
  String visitConsentSigned(String day) {
    return 'Firmado el $day';
  }

  @override
  String get visitTreatmentAnswers => 'PREGUNTAS DEL TRATAMIENTO';

  @override
  String get visitNote => 'NOTA DE SESIÓN';

  @override
  String get visitQuestionnaire => 'CUESTIONARIO DE SALUD';

  @override
  String get visitQuestionnaireFull => 'Lo rellenó entero en esta cita.';

  @override
  String get visitQuestionnaireNoChange =>
      'Confirmó que nada había cambiado desde su último cuestionario.';

  @override
  String get visitQuestionnaireNone => 'En esta cita no se le pidió.';

  @override
  String get visitCharge => 'COBRO';

  @override
  String get visitChargeNone => 'No se ha cobrado nada de esta cita.';

  @override
  String get visitChargeDeposit => 'Adelanto';

  @override
  String get documentClose => 'Cerrar el documento';

  @override
  String get documentLoadError => 'No se ha podido cargar el documento.';

  @override
  String get documentConsent => 'Consentimiento';

  @override
  String get documentQuestionnaire => 'Cuestionario de salud';

  @override
  String documentWithGuardian(String name) {
    return 'firma también $name';
  }

  @override
  String get clinicalAllergies => 'PRUEBAS DE ALERGIA';

  @override
  String get clinicalNoAllergies => 'Ninguna anotada.';

  @override
  String get clientPhotosNone => 'Aún no tiene fotos de sus sesiones.';

  @override
  String get clientPhotosNoneThen => 'No se hicieron.';

  @override
  String get clientPhotoClose => 'Cerrar la foto';

  @override
  String get clientPhotoLoadError => 'No se ha podido cargar la foto.';

  @override
  String get completeDataAction => 'Completar sus datos';

  @override
  String get completeDataFirst =>
      'Antes de que firme, completa su documento y su fecha de nacimiento.';

  @override
  String get completeDataByReception =>
      'Antes de que firme hay que completar su documento y su fecha de nacimiento. Lo hace recepción o quien la atiende.';

  @override
  String get completeDataStillMissing =>
      'Guardado. A su ficha le sigue faltando el documento o la fecha de nacimiento.';

  @override
  String get completeDataError =>
      'Sus datos están guardados, pero el paso de la cita no se ha podido cerrar. Ábrela de nuevo.';

  @override
  String get clientEdit => 'Editar';

  @override
  String get clientBook => 'Nueva cita';

  @override
  String clientBirthAge(String date, int age) {
    return '$date · $age años';
  }

  @override
  String get clientMaintenanceAction => 'Mantenimiento y derechos';

  @override
  String get clientMaintenanceClose => 'Cerrar';

  @override
  String get clientGlanceVisits => 'VISITAS';

  @override
  String get clientGlanceLast => 'ÚLTIMA VISITA';

  @override
  String get clientGlanceNever => 'Nunca';

  @override
  String get clientGlanceNext => 'PRÓXIMA CITA';

  @override
  String get clientGlanceNone => 'Sin cita';

  @override
  String get clientGlanceCredit => 'SALDO A FAVOR';

  @override
  String get clientGlanceMissed => 'FALTAS';

  @override
  String get clientFormEditTitle => 'Editar sus datos';

  @override
  String get clientFormClose => 'Salir sin guardar';

  @override
  String get clientFormEssential => 'LO IMPRESCINDIBLE';

  @override
  String get clientFormName => 'Nombre y apellidos';

  @override
  String get clientFormNameMissing => 'Escribe su nombre.';

  @override
  String get clientFormPhone => 'Teléfono';

  @override
  String get clientFormPhoneHint => '987 654 321';

  @override
  String get clientFormPhoneInvalid =>
      'No parece un teléfono. Si es de otro país, escríbelo con su prefijo: +34 600 000 000.';

  @override
  String get clientFormForServices => 'PARA LOS SERVICIOS QUE LO PIDEN';

  @override
  String get clientFormNumber => 'Número de documento';

  @override
  String get clientFormDocumentInvalid =>
      'Ese número no vale para ese tipo de documento.';

  @override
  String get clientFormBirth => 'Fecha de nacimiento';

  @override
  String get clientFormBirthHint => '14/05/1994';

  @override
  String get clientFormBirthInvalid => 'Escríbela así: 14/05/1994.';

  @override
  String get dayNotReal => 'Esa fecha no existe.';

  @override
  String get dayFuture => 'Esa fecha todavía no ha llegado.';

  @override
  String get clientFormOptional => 'SI QUIERES';

  @override
  String get clientFormEmail => 'Correo';

  @override
  String get clientFormEmailInvalid => 'Ese correo no parece válido.';

  @override
  String get clientFormNotes => 'Nota interna (no es clínica)';

  @override
  String get clientFormTags => 'ETIQUETAS';

  @override
  String get clientCreditTitle => 'SALDO A FAVOR';

  @override
  String get clientNoCredit => 'No tiene saldo a favor.';

  @override
  String get clientCreditInvalid =>
      'Ese importe no vale: no puede pasar del saldo que tiene.';

  @override
  String get creditFromDeposit => 'De un adelanto';

  @override
  String get creditFromUnperformed => 'De un servicio que no se realizó';

  @override
  String get creditFromVoid => 'De una venta anulada o devuelta';

  @override
  String get creditUsed => 'Usado en una venta';

  @override
  String get creditRefunded => 'Devuelto en dinero';

  @override
  String get creditExpired => 'Caducado';

  @override
  String get creditRefundAction => 'Devolver en dinero';

  @override
  String get creditRefundAmount => 'Importe';

  @override
  String get creditRefundTooMuch => 'Más de lo que tiene';

  @override
  String get creditRefundConfirm => 'Devolver';

  @override
  String get creditRefundError =>
      'No se ha podido devolver. Inténtalo de nuevo.';

  @override
  String clientFormSave(String client) {
    return 'Guardar $client';
  }

  @override
  String get clientFormSaveChanges => 'Guardar los cambios';

  @override
  String get clientFormSaving => 'Guardando…';

  @override
  String get clientFormEnough => 'Con el nombre y el teléfono basta.';

  @override
  String get clientFormSaveError =>
      'No se ha podido guardar. Inténtalo de nuevo.';

  @override
  String get clientFormDuplicatesTitle => '¿YA TIENE FICHA?';

  @override
  String get clientFormDuplicatesBody =>
      'Ya hay alguien con ese teléfono. Si es la misma persona, abre su ficha en vez de crear otra.';

  @override
  String get clientFormDuplicateOpen => 'Es la misma persona: abrir su ficha';

  @override
  String get clientFormDuplicatesNote =>
      'Dos personas pueden compartir teléfono: es un aviso, no impide guardar.';

  @override
  String clientSince(String client, String month) {
    return '$client desde $month';
  }

  @override
  String get clientPhone => 'TELÉFONO';

  @override
  String get clientEmail => 'CORREO';

  @override
  String get clientDocument => 'DOCUMENTO';

  @override
  String get clientBirth => 'NACIMIENTO';

  @override
  String get clientNotes => 'NOTA INTERNA';

  @override
  String get clientMissingData =>
      'A su ficha le falta el documento o la fecha de nacimiento. Se piden cuando un servicio los necesita.';

  @override
  String get clientGone => 'Esta ficha ya no está disponible.';

  @override
  String get clientLoadError => 'No se ha podido preparar la tablet.';

  @override
  String get clientBlockError => 'No se ha podido cargar.';

  @override
  String get clientAlertsTitle => 'ALERTAS DE SU FICHA';

  @override
  String get clientNoAlerts => 'Sin alertas en su ficha';

  @override
  String get clientAlertsHidden =>
      'Tiene alertas en su ficha. Lo que dicen lo lee quien tiene permiso clínico.';

  @override
  String get clientAttendanceTitle => 'FALTAS';

  @override
  String clientFaults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count veces no se presentó o canceló tarde.',
      one: '1 vez no se presentó o canceló tarde.',
      zero: 'Ninguna: nunca ha faltado ni cancelado tarde.',
    );
    return '$_temp0';
  }

  @override
  String get clientDepositRequired =>
      'Por sus faltas, su próxima cita pide adelanto.';

  @override
  String get clientAuthTitle => 'LO QUE HA AUTORIZADO';

  @override
  String get authPrivacy => 'Política de privacidad';

  @override
  String get authPhotos => 'Fotos de sus sesiones';

  @override
  String get authMarketing => 'Recibir novedades y ofertas';

  @override
  String get authPublicity => 'Publicar su imagen';

  @override
  String get authPrivacyInTablet =>
      'Se le pide en la tablet cuando llega a una cita: la lee y la acepta ella.';

  @override
  String get authPhotosInTablet =>
      'Se le pregunta en la tablet cuando llega a una cita con un servicio que pide fotos. Después, se puede cambiar aquí.';

  @override
  String get authYes => 'Sí';

  @override
  String get authNo => 'No';

  @override
  String get authUnanswered => 'Sin responder';

  @override
  String get myDayList => 'TU DÍA';

  @override
  String get myDayToWrite => 'POR ESCRIBIR';

  @override
  String get myDaySchedule => 'Mi horario';

  @override
  String get ownScheduleCard => 'TU HORARIO';

  @override
  String ownScheduleToday(String day) {
    return 'Hoy, $day';
  }

  @override
  String get ownScheduleRest => 'Descanso';

  @override
  String get ownScheduleNone => 'No tienes horario puesto en estos días.';

  @override
  String get ownScheduleAbout =>
      'Tu horario y tus ausencias los lleva quien administra el centro.';

  @override
  String get myDayNothingToWrite => 'Todo al día.';

  @override
  String get myDayEmpty => 'Hoy no tienes citas';

  @override
  String get myDayEmptyHint => 'En cuanto te reserven una, saldrá aquí.';

  @override
  String get myDayNext => 'A CONTINUACIÓN';

  @override
  String myDayProgress(int done, int total) {
    return '$done de $total hechos';
  }

  @override
  String get myDayOpen => 'Abrir la cita';

  @override
  String get myDayLoadError => 'No se ha podido cargar tu día.';

  @override
  String get myMomentExpected => 'Aún no ha llegado';

  @override
  String get myMomentInReception => 'Falta algo en recepción';

  @override
  String get myMomentReady => 'Puede pasar';

  @override
  String get myMomentInProgress => 'En curso';

  @override
  String get myMomentNotesPending => 'Faltan las notas';

  @override
  String get myMomentPhotosPending => 'Faltan las fotos de después';

  @override
  String get myMomentDone => 'Finalizada';

  @override
  String get myMomentDropped => 'No realizada';

  @override
  String get sectionSettings => 'Ajustes';

  @override
  String get settingsGroupYou => 'TÚ';

  @override
  String get settingsGroupCenter => 'EL CENTRO';

  @override
  String get settingsGroupRules => 'REGLAS';

  @override
  String get settingsBusiness => 'Datos del negocio';

  @override
  String get settingsSchedule => 'Horario';

  @override
  String get scheduleWeek => 'LA SEMANA';

  @override
  String get scheduleDistinct => 'DÍAS DISTINTOS';

  @override
  String get scheduleDistinctNone =>
      'Ninguno por delante: el centro sigue su semana.';

  @override
  String scheduleDistinctOpens(String hours) {
    return 'Abre $hours';
  }

  @override
  String get scheduleDistinctShadowed =>
      'Ese día hay un cierre, y manda el cierre.';

  @override
  String get scheduleDistinctRemove => 'Quitar';

  @override
  String get scheduleDistinctAdd => 'Añadir un día distinto';

  @override
  String get scheduleDistinctKindClosed => 'Cierra';

  @override
  String get scheduleDistinctKindHours => 'Abre con otro horario';

  @override
  String get scheduleDistinctConfirm => 'Añadir';

  @override
  String get scheduleFrom => 'Desde';

  @override
  String get scheduleTo => 'Hasta';

  @override
  String get scheduleDay => 'Día';

  @override
  String get scheduleReason => 'Motivo (opcional)';

  @override
  String get scheduleHolidays => 'FERIADOS';

  @override
  String scheduleHolidaysNone(int year) {
    return 'Aún no hay feriados cargados para $year.';
  }

  @override
  String scheduleHolidayOpen(String weekday) {
    return 'Abre como un $weekday';
  }

  @override
  String get scheduleHolidayByClosure => 'Cerrado por un cierre';

  @override
  String get scheduleClosed => 'Cerrado';

  @override
  String get scheduleOpensAt => 'Hora de apertura';

  @override
  String get scheduleClosesAt => 'Hora de cierre';

  @override
  String get scheduleAddSlot => 'Añadir tramo';

  @override
  String get scheduleRemoveSlot => 'Quitar el tramo';

  @override
  String get scheduleSlotInvalid =>
      'Cada tramo cierra después de abrir, y dos tramos no pueden pisarse.';

  @override
  String scheduleCopy(String day) {
    return 'Copiar el $day a los demás días abiertos';
  }

  @override
  String scheduleAffectedInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count citas ya reservadas de esos días quedan fuera del horario.',
      one: '1 cita ya reservada de esos días queda fuera del horario.',
    );
    return '$_temp0 No se cancelan solas: revísalas en la agenda.';
  }

  @override
  String scheduleAffected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count citas de las próximas dos semanas quedan fuera del horario.',
      one: '1 cita de las próximas dos semanas queda fuera del horario.',
    );
    return '$_temp0 No se cancelan solas: revísalas en la agenda.';
  }

  @override
  String get settingsTeam => 'Equipo';

  @override
  String get teamCard => 'QUIÉN TRABAJA AQUÍ';

  @override
  String get teamAdd => 'Añadir a alguien';

  @override
  String get teamNoPin => 'Sin PIN';

  @override
  String get teamFormer => 'Ya no trabaja aquí';

  @override
  String teamShowFormer(int count) {
    return 'Ver también a quien ya no trabaja aquí ($count)';
  }

  @override
  String get teamHideFormer => 'Ocultar a quien ya no trabaja aquí';

  @override
  String get teamNew => 'NUEVA PERSONA';

  @override
  String get teamName => 'Nombre y apellidos';

  @override
  String get teamNameRequired => 'Escribe su nombre.';

  @override
  String get teamRoles => 'Qué hace en el centro';

  @override
  String get teamRolesRequired => 'Tiene que atender o llevar algo del centro.';

  @override
  String get teamAttendsHint =>
      'Hace servicios: se le pueden reservar y tiene su «Mi día».';

  @override
  String get teamDesk => 'Qué lleva del centro';

  @override
  String get teamDeskNone => 'Nada';

  @override
  String get teamDeskReceptionHint =>
      'La agenda de todo el equipo, Preparar, las fichas y la caja.';

  @override
  String get teamDeskAdminHint =>
      'Todo lo de recepción y caja y, además, la configuración del centro, anular y devolver, y aprobar descuentos.';

  @override
  String get teamRoleProfessional => 'Atiende';

  @override
  String get teamRoleReception => 'Recepción y caja';

  @override
  String get teamRoleAdmin => 'Administra';

  @override
  String get teamAsProfessional => 'Como profesional';

  @override
  String get teamColor => 'Color en la agenda';

  @override
  String get teamLevel => 'Nivel';

  @override
  String get teamNoLevel => 'Sin nivel';

  @override
  String get teamLicense => 'Número de colegiatura (opcional)';

  @override
  String get teamPermissions => 'Permisos';

  @override
  String get teamClinical => 'Ve la ficha clínica';

  @override
  String get teamClinicalHint =>
      'Alergias, cuestionarios, notas de sesión, fotos y lo que firma la clienta.';

  @override
  String get teamDocuments => 'Ve los documentos firmados';

  @override
  String get teamDocumentsHint =>
      'Los consentimientos que firma la clienta antes de un servicio.';

  @override
  String get teamScheduling => 'Puede reservar y mover citas';

  @override
  String get teamSchedulingHint => 'Sin esto, solo ve su agenda y atiende.';

  @override
  String get teamData => 'Sus datos';

  @override
  String get teamPhone => 'Teléfono';

  @override
  String get teamEmail => 'Correo';

  @override
  String get teamEmailAdminHint =>
      'Con él entra a administrar: ahí le llega la invitación.';

  @override
  String get teamEmailRequired => 'Quien administra necesita un correo.';

  @override
  String get teamEmailInvalid => 'Ese correo no parece válido.';

  @override
  String get teamDocumentNumber => 'Número de documento';

  @override
  String get teamDocumentTypeMissing => 'Marca qué documento es.';

  @override
  String get teamLeave => 'Ya no trabaja aquí';

  @override
  String get teamLeaveAsk =>
      'Dejará de salir en la agenda y no podrá entrar. Su historial se queda, y se la puede volver a dar de alta.';

  @override
  String get teamLeaveConfirm => 'Sí, ya no trabaja aquí';

  @override
  String get teamRejoin => 'Vuelve a trabajar aquí';

  @override
  String get teamPinCard => 'PIN';

  @override
  String get teamPinMissing => 'No puede entrar en la tablet.';

  @override
  String get teamPinHas => 'Tiene PIN';

  @override
  String get teamPinSet => 'Si lo ha olvidado, ponle uno nuevo.';

  @override
  String get teamPinSaved => 'PIN guardado.';

  @override
  String get teamPinNew => 'PIN nuevo';

  @override
  String get teamPinHint => 'De 4 a 6 cifras.';

  @override
  String get teamPinSave => 'Guardar PIN';

  @override
  String get teamEmailTaken =>
      'Ese correo ya lo usa otra persona para administrar un centro.';

  @override
  String get teamLastAdmin =>
      'El centro no puede quedarse sin nadie que lo administre.';

  @override
  String get teamDocumentInvalid =>
      'Ese número no vale para ese tipo de documento.';

  @override
  String get teamHasAppointments =>
      'Tiene citas por delante. Muévelas a otra persona o cancélalas antes.';

  @override
  String get teamPinTaken => 'Ese PIN ya lo tiene otra persona. Elige otro.';

  @override
  String get teamLevelsCard => 'NIVELES';

  @override
  String get teamLevelsHint =>
      'Si el precio de un servicio depende de quién lo hace (junior, senior…), define aquí los niveles y dile a cada profesional el suyo. Si no, déjalo vacío.';

  @override
  String teamLevelPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lo tienen $count personas',
      one: 'Lo tiene 1 persona',
      zero: 'Nadie lo tiene',
    );
    return '$_temp0';
  }

  @override
  String get teamLevelRename => 'Cambiar nombre';

  @override
  String get teamLevelRemove => 'Quitar';

  @override
  String get teamLevelNew => 'Nivel nuevo';

  @override
  String get teamLevelAdd => 'Añadir';

  @override
  String get teamLevelNameTaken => 'Ya hay un nivel con ese nombre.';

  @override
  String get teamLevelInUse =>
      'Lo tiene alguien del equipo: cámbiale el nivel antes.';

  @override
  String get teamShiftsCard => 'TURNOS';

  @override
  String get teamShiftsHint =>
      'Si no todo el mundo trabaja todas las horas que abre el centro, define aquí los turnos («Mañana», «Tarde», «Partido»…) y arma con ellos el horario de cada profesional, en su ficha.';

  @override
  String get teamShiftChange => 'Cambiar';

  @override
  String get teamShiftRemove => 'Quitar';

  @override
  String get teamShiftAdd => 'Añadir un turno';

  @override
  String get teamShiftName => 'Nombre del turno';

  @override
  String get teamShiftNameTaken => 'Ya hay un turno con ese nombre.';

  @override
  String get teamShiftInUse =>
      'Está en el horario de alguien del equipo: cámbiaselo antes.';

  @override
  String get teamScheduleCard => 'SU HORARIO';

  @override
  String get teamServicesCard => 'QUÉ SERVICIOS HACE';

  @override
  String get teamServicesHint =>
      'Marca todos los suyos. Es lo mismo que elegirla en cada servicio del catálogo.';

  @override
  String get teamServicesNone => 'Aún no hay servicios en el catálogo.';

  @override
  String get teamScheduleNowCenter => 'Ahora trabaja cuando abre el centro.';

  @override
  String get teamScheduleNowOwn => 'Ahora tiene un horario propio.';

  @override
  String get teamScheduleNowNone => 'Todavía no ha empezado.';

  @override
  String teamScheduleNextCenter(String day) {
    return 'Desde el $day trabajará cuando abra el centro.';
  }

  @override
  String teamScheduleNextOwn(String day) {
    return 'Desde el $day tendrá un horario propio.';
  }

  @override
  String get teamScheduleCenter => 'El del centro';

  @override
  String get teamScheduleOwn => 'Uno propio';

  @override
  String get teamScheduleNoShifts =>
      'Para un horario propio hacen falta turnos: defínelos en «Equipo», debajo de los niveles.';

  @override
  String get teamScheduleRepeats => 'Se repite cada';

  @override
  String teamScheduleWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semanas',
      one: '1 semana',
    );
    return '$_temp0';
  }

  @override
  String teamScheduleWeek(int number) {
    return 'Semana $number';
  }

  @override
  String get teamScheduleFirstWeek => 'Semana 1 · la del día en que empieza';

  @override
  String get teamScheduleFree => 'Libre';

  @override
  String get teamScheduleNoDays => 'Ponle un turno al menos a un día.';

  @override
  String get teamExceptionsCard => 'AUSENCIAS Y CAMBIOS';

  @override
  String get teamExceptionsNone => 'Nada por delante: sigue su horario.';

  @override
  String get teamExceptionAdd => 'Añadir una ausencia o un cambio';

  @override
  String get teamExceptionAway => 'No viene';

  @override
  String get teamExceptionOtherShift => 'Hace otro turno';

  @override
  String get teamExceptionExtra => 'Hace horas de más';

  @override
  String get teamExceptionVacation => 'Vacaciones';

  @override
  String get teamExceptionLeave => 'Permiso';

  @override
  String get teamExceptionDayOff => 'Día libre';

  @override
  String teamExceptionShift(String shift) {
    return 'Hace el turno $shift';
  }

  @override
  String teamExceptionExtraHours(String hours) {
    return 'Horas de más: $hours';
  }

  @override
  String get teamExceptionExtraFrom => 'De';

  @override
  String get teamExceptionExtraTo => 'A';

  @override
  String get teamExceptionExtraInvalid =>
      'Tiene que acabar después de empezar.';

  @override
  String get settingsResources => 'Espacios y máquinas';

  @override
  String get resourcesRoomsCard => 'ESPACIOS';

  @override
  String get resourcesRoomsHint =>
      'Donde se atiende: cabinas, sillones, consultorios. Un servicio que pide espacio solo se reserva si hay uno libre.';

  @override
  String get resourcesRoomNew => 'Espacio nuevo';

  @override
  String get resourcesEquipmentCard => 'MÁQUINAS';

  @override
  String get resourcesEquipmentHint =>
      'Lo que se comparte entre cabinas: el láser, el HIFU. Dos citas no pueden usar la misma a la vez.';

  @override
  String get resourcesEquipmentNew => 'Máquina nueva';

  @override
  String get settingsDocuments => 'Documentos';

  @override
  String get documentsEveryClientCard => 'LO QUE ACEPTA CADA CLIENTA';

  @override
  String get documentsEveryClientHint =>
      'Un texto de cada. Se le pregunta en la tablet la primera vez: la privacidad hay que aceptarla; a lo demás puede decir que no.';

  @override
  String get documentsConsentsCard => 'CONSENTIMIENTOS';

  @override
  String get documentsConsentsHint =>
      'Lo que firma antes de un tratamiento. Cada servicio dice cuál pide.';

  @override
  String get documentsAddConsent => 'Añadir un consentimiento';

  @override
  String get documentsNewConsent => 'Consentimiento nuevo';

  @override
  String get documentsOpen => 'Abrir';

  @override
  String get consentValidityCard => 'CADA CUÁNTO SE FIRMA';

  @override
  String get consentEveryVisit => 'En cada cita';

  @override
  String get consentEveryVisitDetail =>
      'Se firma cada vez que viene a hacérselo.';

  @override
  String get consentLasts => 'Una vez, y vale un tiempo';

  @override
  String get consentLastsDetail =>
      'Se firma la primera vez. Mientras siga vigente no se vuelve a pedir para ese servicio.';

  @override
  String get consentLastsBefore => 'Vale';

  @override
  String get consentMonths => 'Meses';

  @override
  String get consentLastsAfter => 'desde el día en que se firma';

  @override
  String consentMonthsRange(int max) {
    return 'De 1 a $max meses.';
  }

  @override
  String get consentValidityHint =>
      'Lo siguen todos los servicios que piden este documento, desde la siguiente llegada.';

  @override
  String consentLastsMonths(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'Vale $months meses',
      one: 'Vale 1 mes',
    );
    return '$_temp0';
  }

  @override
  String catalogConsentValidity(String rule) {
    return 'Cada cuánto se firma lo dice su documento: $rule. Se cambia en Ajustes › Documentos.';
  }

  @override
  String get documentsAdd => 'Añadir';

  @override
  String get documentsMissing => 'No tienes. Sin él no se le pregunta.';

  @override
  String documentsInUseVersion(int number) {
    return 'En uso · versión $number';
  }

  @override
  String documentsPublishedOn(String date) {
    return 'Publicada el $date';
  }

  @override
  String get documentsUnpublishedSingle => 'Aún no se le enseña a nadie';

  @override
  String get documentsUnpublishedConsent =>
      'Aún no se puede pedir en un servicio';

  @override
  String get documentsTreatmentCard => 'PREGUNTAS DE CADA TRATAMIENTO';

  @override
  String get documentsTreatmentHint =>
      'Lo que se le pregunta antes de ese tratamiento. Cada servicio dice cuáles pide.';

  @override
  String get documentsHealthCard => 'CUESTIONARIO DE SALUD';

  @override
  String get documentsHealthHint =>
      'Su historia de salud. Lo rellena una vez y vale para todos los servicios que lo piden, hasta que toca renovarlo.';

  @override
  String get documentsAddTreatmentQuestions =>
      'Añadir preguntas de un tratamiento';

  @override
  String get documentsNewTreatmentQuestions => 'Preguntas de un tratamiento';

  @override
  String get templateHealthQuestionnaire => 'Cuestionario de salud';

  @override
  String get templateTreatmentQuestions => 'Preguntas de un tratamiento';

  @override
  String get documentDraftHintQuestions =>
      'Cambia las preguntas con calma: la clienta no las ve hasta que lo publiques.';

  @override
  String get documentIntro => 'Introducción (opcional)';

  @override
  String questionLabel(int number) {
    return 'Pregunta $number';
  }

  @override
  String get questionUnwritten => 'Pregunta sin escribir';

  @override
  String questionOption(int number) {
    return 'Opción $number';
  }

  @override
  String get questionAddOption => 'Añadir opción';

  @override
  String get questionRequired => 'Hay que responderla para seguir';

  @override
  String get questionRequiredShort => 'Obligatoria';

  @override
  String get questionAlertHint => 'Avisa en su ficha si responde:';

  @override
  String questionAlertSummary(String answers) {
    return 'Avisa si responde: $answers';
  }

  @override
  String get questionChange => 'Cambiar';

  @override
  String get questionDone => 'Listo';

  @override
  String get questionAdd => 'Añadir una pregunta';

  @override
  String get questionMoveUp => 'Subir';

  @override
  String get questionMoveDown => 'Bajar';

  @override
  String get questionFlawText => 'Le falta el texto.';

  @override
  String get questionFlawOptions =>
      'Necesita al menos dos opciones, escritas y distintas.';

  @override
  String get answerYesNo => 'Sí o no';

  @override
  String get answerChoice => 'Elegir una opción';

  @override
  String get answerText => 'Texto libre';

  @override
  String answerChoiceOf(String options) {
    return 'Elegir una opción: $options';
  }

  @override
  String get answerYes => 'Sí';

  @override
  String get answerNo => 'No';

  @override
  String get documentsRetired => 'Retirado';

  @override
  String documentsRetiredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count que ya no se usan',
      one: '1 que ya no se usa',
    );
    return '$_temp0';
  }

  @override
  String get documentsFlagLibrary => 'Texto nuevo de la plataforma';

  @override
  String get documentsFlagPending => 'Cambios sin publicar';

  @override
  String get documentsChooseCard => 'DE QUÉ PARTIR';

  @override
  String get documentsChooseHint =>
      'Parte de un texto ya escrito y adáptalo, o empieza en blanco.';

  @override
  String get documentsUseThis => 'Usar este';

  @override
  String get documentsStartBlank => 'Empezar en blanco';

  @override
  String get documentsNameTaken =>
      'Ya hay otro documento de esa clase con ese nombre.';

  @override
  String get documentsInUseError =>
      'Hay servicios que lo piden. Quítaselo en el catálogo, en «Qué pide» de cada servicio, antes de dejar de usarlo.';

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
  String get templateFieldClientName => 'Nombre de la clienta';

  @override
  String get templateFieldClientDocument => 'Documento de la clienta';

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
  String get documentLibraryUpdate =>
      'La plataforma ha mejorado el texto del que partió este documento. Tráelo como borrador para revisarlo; el que está en uso no cambia hasta que publiques.';

  @override
  String get documentAdopt => 'Traer el texto nuevo';

  @override
  String get documentAdopted =>
      'Texto traído como borrador. Revísalo y publícalo cuando quieras.';

  @override
  String get documentCurrentCard => 'EN USO';

  @override
  String documentCurrentHint(int number, String date) {
    return 'Versión $number, publicada el $date. Es la que ve la clienta.';
  }

  @override
  String documentCurrentVersion(int number) {
    return 'Versión $number. Es la que ve la clienta.';
  }

  @override
  String get documentDraftCard => 'BORRADOR';

  @override
  String get documentDraftHint =>
      'Cambia el texto con calma: la clienta no lo ve hasta que lo publiques.';

  @override
  String get documentName => 'Nombre del documento';

  @override
  String get documentBody => 'Texto';

  @override
  String get documentFieldsHint =>
      'Se rellenan solos al enseñarlo. Toca uno para ponerlo donde está el cursor:';

  @override
  String get documentUndo => 'Deshacer cambios';

  @override
  String get documentSaveDraft => 'Guardar borrador';

  @override
  String get documentDraftSaved => 'Borrador guardado';

  @override
  String get documentValidated =>
      'Lo ha validado el responsable sanitario o legal del centro.';

  @override
  String documentPublishHint(int number) {
    return 'Al publicar pasa a ser la versión $number. Lo que ya se firmó o se respondió no cambia: guarda su versión. Queda apuntado quién lo confirmó.';
  }

  @override
  String get documentPublish => 'Publicar';

  @override
  String get documentPublished => 'Publicado: es el que se enseña desde ahora.';

  @override
  String get documentUseCard => 'USO';

  @override
  String get documentNameAndUseCard => 'NOMBRE Y USO';

  @override
  String get documentRetireHintSingle =>
      'Si dejas de usarlo, ya no se le enseña a nadie. No borra nada: lo que ya se aceptó o se respondió se conserva.';

  @override
  String get documentRetireHintConsent =>
      'Dejar de usarlo no borra nada: lo firmado se conserva. No se puede mientras un servicio lo pida.';

  @override
  String get documentRetiredNote =>
      'Lo que se aceptó o se firmó con él se conserva.';

  @override
  String get documentRetire => 'Dejar de usarlo';

  @override
  String get documentRestore => 'Volver a usarlo';

  @override
  String get documentDiscardHint =>
      'Nunca se ha publicado: nadie lo ha visto. Si no te sirve, descártalo y desaparece.';

  @override
  String get documentDiscard => 'Descartar';

  @override
  String get documentDiscardAsk => 'Se borra del todo y no se puede deshacer.';

  @override
  String get documentDiscardConfirm => 'Sí, descartar';

  @override
  String get documentPublishedError =>
      'Ya se ha publicado, así que no se puede descartar: lo firmado con él se conserva. Puedes dejar de usarlo.';

  @override
  String get notesCard => 'NOTAS DE SESIÓN';

  @override
  String get notesHint =>
      'Lo que la profesional apunta al terminar un servicio. Sin plantilla, la nota es un texto libre.';

  @override
  String get notesAdd => 'Añadir una plantilla de notas';

  @override
  String get notesNew => 'Plantilla de notas nueva';

  @override
  String get notesFieldsCard => 'QUÉ SE APUNTA';

  @override
  String get notesName => 'Nombre de la plantilla';

  @override
  String get notesRepeatedLabels => 'Dos campos se llaman igual.';

  @override
  String get notesRetireHint =>
      'Dejar de usarla no cambia las notas ya escritas. No se puede mientras un servicio la tenga.';

  @override
  String get notesRetiredNote =>
      'Ya no se usa. Las notas que se escribieron con ella se conservan.';

  @override
  String get notesRetire => 'Dejar de usarla';

  @override
  String get notesRestore => 'Volver a usarla';

  @override
  String noteFieldLabel(int number) {
    return 'Campo $number';
  }

  @override
  String get noteFieldUnnamed => 'Campo sin nombre';

  @override
  String get noteFieldAdd => 'Añadir un campo';

  @override
  String get noteFieldText => 'Texto';

  @override
  String get noteFieldNumber => 'Número';

  @override
  String get noteFieldSelect => 'Elegir de una lista';

  @override
  String noteFieldSelectOf(String options) {
    return 'Elegir de una lista: $options';
  }

  @override
  String get noteFieldProductLot => 'Producto y lote';

  @override
  String get noteFieldRequired =>
      'Hay que rellenarlo para terminar el servicio';

  @override
  String get noteFieldRequiredShort => 'Obligatorio';

  @override
  String get noteFieldFlawLabel => 'Le falta el nombre.';

  @override
  String get noteFieldFlawOptions =>
      'Necesita sus opciones, escritas y distintas.';

  @override
  String get skipReasonsCard => 'CUANDO UN PASO DE LA CITA NO SE HACE';

  @override
  String get skipReasonsHint =>
      'Si en una cita algo no se hace —no quiere fotos, no da tiempo a las notas—, quien atiende elige el motivo con un toque, sin escribir. Después lo ves en Informes, en «Cumplimiento».';

  @override
  String get skipReasonsAnyHint =>
      'Salen siempre, sea cual sea el paso. Si ninguno encaja, se puede escribir otro.';

  @override
  String skipReasonsStepHint(String step) {
    return 'Salen solo al saltarse «$step», junto a los de cualquier paso.';
  }

  @override
  String get skipReasonNew => 'Motivo nuevo';

  @override
  String get skipReasonTaken => 'Ese paso ya tiene un motivo con ese nombre.';

  @override
  String get skipStepAny => 'Para cualquier paso';

  @override
  String get skipStepRegistration => 'Datos de registro';

  @override
  String get skipStepPhotosBefore => 'Fotos de antes';

  @override
  String get skipStepSessionNotes => 'Notas de sesión';

  @override
  String get skipStepPhotosAfter => 'Fotos de después';

  @override
  String skipStepCount(String step, int count) {
    return '$step · $count';
  }

  @override
  String get skipReasonsSuggested => 'Habituales:';

  @override
  String get skipSuggestDeclined => 'Prefirió no hacerlo';

  @override
  String get skipSuggestNoTime => 'No dio tiempo';

  @override
  String get skipSuggestNotNeeded => 'No hacía falta esta vez';

  @override
  String get skipReasonsByStep => 'Solo para un paso concreto';

  @override
  String get skipReasonsByStepHint =>
      'Los que solo tienen sentido al saltarse un paso en particular.';

  @override
  String skipReasonsByStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count motivos propios de algún paso',
      one: '1 motivo propio de un paso',
    );
    return '$_temp0';
  }

  @override
  String listSuggestionAdd(String name) {
    return 'Añadir «$name»';
  }

  @override
  String get catalogRequiresSection => 'Qué pide';

  @override
  String get catalogRequiresHint =>
      'Lo que hace falta de la clienta antes de empezar, y lo que se apunta al terminar.';

  @override
  String get catalogRequiresRegistration => 'Registro de la clienta';

  @override
  String get catalogRequiresRegistrationHint =>
      'Qué hay que saber de ella para reservárselo.';

  @override
  String get catalogRegistrationNone => 'Sin registro';

  @override
  String get catalogRegistrationBasic => 'Nombre y teléfono';

  @override
  String get catalogRegistrationFull => 'Registro completo';

  @override
  String get catalogRegistrationForced =>
      'Con consentimiento hace falta el registro completo: documento y fecha de nacimiento.';

  @override
  String get catalogRequiresConsentHint =>
      'Lo firma en cada cita antes de empezar.';

  @override
  String get catalogConsentNone => 'Sin consentimiento';

  @override
  String get catalogRequiresNoConsents =>
      'No tienes ningún consentimiento publicado. Se añaden en Documentos.';

  @override
  String get catalogRequiresHealthHint =>
      'Responde el del centro y, si las tiene, las preguntas de este tratamiento.';

  @override
  String get catalogHealthNone => 'No lo pide';

  @override
  String get catalogHealthOnly => 'Solo el del centro';

  @override
  String catalogHealthWith(String name) {
    return 'El del centro + preguntas de «$name»';
  }

  @override
  String get catalogRequiresNoHealth =>
      'El centro no tiene un cuestionario de salud publicado: el paso saldría vacío. Se añade en Documentos.';

  @override
  String get catalogRequiresPhotos => 'Fotos de la sesión';

  @override
  String get catalogRequiresPhotosHint => 'De antes y de después.';

  @override
  String get catalogPhotosNone => 'No';

  @override
  String get catalogPhotosRecommended => 'Recomendadas';

  @override
  String get catalogPhotosRequired => 'Obligatorias';

  @override
  String get catalogRequiresNotesHint =>
      'Lo que la profesional apunta al terminar.';

  @override
  String get catalogNotesFree => 'Texto libre';

  @override
  String get settingsBookingRules => 'Citas y reservas';

  @override
  String get bookingRulesCard => 'RESERVAS Y FALTAS';

  @override
  String get bookingRulesSlot => 'Cada cuánto puede empezar una cita';

  @override
  String get bookingRulesSlotHint =>
      'Los huecos que se proponen al reservar van de tanto en tanto. Las citas ya reservadas no se mueven.';

  @override
  String bookingRulesMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get bookingRulesLate => 'Cancelar a tiempo';

  @override
  String get bookingRulesLateHint =>
      'Cancelar o cambiar la cita con menos antelación cuenta como cancelación tardía. Con 0, nunca cuenta.';

  @override
  String get bookingRulesLateHours => 'Horas de antelación';

  @override
  String get bookingRulesHold => 'Citas que esperan su adelanto';

  @override
  String get bookingRulesHoldHint =>
      'Cuánto se le guarda el hueco a una cita mientras no se paga su adelanto.';

  @override
  String get bookingRulesHoldHours => 'Horas que se guarda';

  @override
  String get bookingRulesNoShow => 'Pedir adelanto a quien falta';

  @override
  String get bookingRulesNoShowHint =>
      'A la clienta que acumula faltas o cancelaciones tardías sin justificar se le pide adelanto aunque el servicio no lo pida.';

  @override
  String get bookingRulesNoShowCount => 'Con cuántas';

  @override
  String get bookingRulesNoShowMonths => 'En los últimos meses';

  @override
  String get bookingRulesDepositFixed => 'Un importe';

  @override
  String get bookingRulesDepositPercent => 'Un porcentaje';

  @override
  String get bookingRulesDepositAmount => 'Importe';

  @override
  String get bookingRulesDepositShare => 'Porcentaje de la cita';

  @override
  String get bookingRulesNoShowIncomplete =>
      'Para encenderla hace falta decir con cuántas, en cuántos meses (hasta 60) y qué adelanto se pide.';

  @override
  String get bookingRulesReminders => 'Recordar las citas';

  @override
  String get bookingRulesRemindersHint =>
      'El día antes de la cita, a esa hora, sale el recordatorio por correo.';

  @override
  String get questionnaireRulesCard => 'CUESTIONARIO DE SALUD';

  @override
  String get questionnaireRulesHint =>
      'Durante ese tiempo, en cada visita la clienta solo confirma si algo ha cambiado. Pasado el plazo lo rellena entero de nuevo.';

  @override
  String get questionnaireRulesMonths => 'Meses que vale';

  @override
  String get resourceBlocksCard => 'BLOQUEOS';

  @override
  String get resourceBlocksHint =>
      'Para unos días o unas horas: una cabina en obras, una máquina en revisión. Mientras dura, no se reserva nada que lo necesite.';

  @override
  String get resourceBlockAdd => 'Bloquear un espacio o una máquina';

  @override
  String get resourceBlockAt => 'A las';

  @override
  String get resourceBlockInvalid => 'Tiene que acabar después de empezar.';

  @override
  String get resourceBlockConfirm => 'Bloquear';

  @override
  String get resourceBlockRoomGone => 'Un espacio que ya no está';

  @override
  String get resourceBlockEquipmentGone => 'Una máquina que ya no está';

  @override
  String resourceBlockAffected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count citas ya reservadas de esos días quedan sobre un bloqueo o fuera de horario.',
      one: '1 cita ya reservada de esos días queda sobre un bloqueo o fuera de horario.',
    );
    return '$_temp0 No se cancelan solas: revísalas en la agenda.';
  }

  @override
  String get resourcesNameTaken => 'Ya hay otro con ese nombre.';

  @override
  String get resourcesInUse =>
      'Lo necesita algún servicio que se ofrece: cámbialo antes en su ficha.';

  @override
  String get settingsCatalog => 'Catálogo';

  @override
  String get catalogServices => 'Servicios';

  @override
  String get catalogProducts => 'Productos';

  @override
  String get catalogBasicsCard => 'LO ESENCIAL';

  @override
  String get catalogNewService => 'Nuevo servicio';

  @override
  String get catalogNewProduct => 'Nuevo producto';

  @override
  String get catalogAddService => 'Añadir un servicio';

  @override
  String get catalogAddProduct => 'Añadir un producto';

  @override
  String get catalogFirstService => 'Añadir el primer servicio';

  @override
  String get catalogFirstProduct => 'Añadir el primer producto';

  @override
  String get catalogEmptyServicesTitle => 'Todavía no hay servicios';

  @override
  String get catalogEmptyServicesBody =>
      'Añade lo que hace el centro, con su precio y lo que dura. En cuanto tenga quién lo haga, se puede reservar.';

  @override
  String get catalogEmptyProductsTitle => 'Todavía no hay productos';

  @override
  String get catalogEmptyProductsBody =>
      'Añade lo que vende el centro, con su precio, para cobrarlo en la caja.';

  @override
  String catalogServicesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servicios',
      one: '1 servicio',
      zero: 'Sin servicios',
    );
    return '$_temp0';
  }

  @override
  String catalogProductsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count productos',
      one: '1 producto',
      zero: 'Sin productos',
    );
    return '$_temp0';
  }

  @override
  String get catalogSearchServices => 'Buscar un servicio';

  @override
  String get catalogSearchProducts => 'Buscar un producto';

  @override
  String catalogSearchNone(String text) {
    return 'Nada con «$text».';
  }

  @override
  String catalogCategoryEdit(String name) {
    return 'Cambiar la categoría $name';
  }

  @override
  String get catalogCategoryName => 'Nombre de la categoría';

  @override
  String get catalogCategoryRemove => 'Quitar la categoría';

  @override
  String get catalogCategoryKeep =>
      'Para quitarla, pasa antes lo que tiene a otra categoría, o retíralo.';

  @override
  String get catalogCategoryAdd => 'Nueva categoría';

  @override
  String get catalogCategoryCreate => 'Crear';

  @override
  String get catalogCategoryRequired => 'Elige su categoría.';

  @override
  String get catalogCategoryCreateFirst =>
      'Escribe su categoría y pulsa Crear.';

  @override
  String get catalogCategoryFirstHint =>
      'Las categorías ordenan el catálogo: «Faciales», «Manos y pies», «Cabello».';

  @override
  String get catalogMoreHint =>
      'Guárdalo y podrás ponerle variantes, tiempos, adelanto y lo que pide.';

  @override
  String get catalogSumNoVariants => 'Sin variantes';

  @override
  String get catalogSumSamePrice => 'El mismo para todo el equipo';

  @override
  String catalogSumOwnPrices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count precios distintos',
      one: '1 precio distinto',
    );
    return '$_temp0';
  }

  @override
  String catalogSumPhased(int minutes) {
    return 'Por fases, $minutes min';
  }

  @override
  String catalogSumCleanup(int minutes) {
    return 'limpieza de $minutes min';
  }

  @override
  String catalogSumMinDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días entre sesiones',
      one: '1 día entre sesiones',
    );
    return '$_temp0';
  }

  @override
  String catalogSumDepositPercent(String value) {
    return '$value % del precio';
  }

  @override
  String get catalogSumNoResources => 'No ocupa espacio ni máquinas';

  @override
  String get catalogSumOr => 'o';

  @override
  String get catalogSumNothing => 'No pide nada';

  @override
  String catalogShowRetired(int count) {
    return 'Ver también lo que ya no se ofrece ($count)';
  }

  @override
  String get catalogHideRetired => 'Ocultar lo que ya no se ofrece';

  @override
  String get catalogRetired => 'Retirado';

  @override
  String get catalogNoCategory => 'Sin categoría';

  @override
  String get catalogCategoryNew => 'Categoría nueva';

  @override
  String catalogRowMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get catalogRowPhased => 'Por fases';

  @override
  String get catalogRowVariants => 'Con variantes';

  @override
  String get catalogName => 'Nombre';

  @override
  String get catalogNameRequired => 'Ponle un nombre.';

  @override
  String get catalogCategory => 'Categoría';

  @override
  String catalogPrice(String symbol) {
    return 'Precio ($symbol)';
  }

  @override
  String get catalogPriceInvalid => 'Escribe el precio: 120 o 120,50.';

  @override
  String get catalogDuration => 'Duración (minutos)';

  @override
  String get catalogDurationInvalid => 'Di cuánto dura, en minutos.';

  @override
  String catalogPhased(int minutes) {
    return 'Va por fases: $minutes minutos en total.';
  }

  @override
  String catalogVariants(String names) {
    return 'Tiene variantes: $names.';
  }

  @override
  String get catalogWho => 'Quién lo hace';

  @override
  String get catalogWhoHint => 'Solo con quien marques se puede reservar.';

  @override
  String get catalogWhoNone =>
      'Sin nadie marcado, este servicio no se puede reservar.';

  @override
  String get catalogNote => 'Nota interna (opcional)';

  @override
  String get catalogRetire => 'Retirar del catálogo';

  @override
  String get catalogOfferAgain => 'Volver a ofrecer';

  @override
  String get catalogVariantsSection => 'Variantes';

  @override
  String get catalogVariantsHint =>
      'Si el mismo servicio se hace en zonas o tamaños distintos (axilas, piernas completas; corto, largo), cada variante lleva su duración y su precio. Al reservar se elige una.';

  @override
  String get catalogVariantAdd => 'Añadir una variante';

  @override
  String get catalogVariantName => 'Nombre de la variante';

  @override
  String get catalogVariantSameDuration => 'Vacía: la del servicio.';

  @override
  String get catalogVariantSamePrice => 'Vacío: el del servicio.';

  @override
  String get catalogVariantInherits => 'Como el servicio';

  @override
  String get catalogPricesSection => 'Precio según quién lo hace';

  @override
  String get catalogPricesHint =>
      'El precio del servicio vale para todo el mundo. Aquí se le pone otro a un nivel o a una persona concreta; el de la persona manda sobre el de su nivel.';

  @override
  String get catalogPricesByLevel => 'Por nivel';

  @override
  String get catalogPricesByPerson => 'Por persona';

  @override
  String get catalogPricesNoOne =>
      'Marca arriba quién lo hace y guarda: saldrán aquí.';

  @override
  String catalogPricesBase(String price) {
    return '$price · el del servicio';
  }

  @override
  String get catalogTimingSection => 'Tiempos';

  @override
  String get catalogTimingFlow => 'Cómo transcurre';

  @override
  String get catalogTimingStraight => 'De un tirón';

  @override
  String get catalogTimingPhased => 'Por fases';

  @override
  String get catalogTimingPhasedHint =>
      'Mientras algo actúa (un tinte, una mascarilla), quien atiende queda libre para otra cita. Se empieza y se acaba trabajando.';

  @override
  String get catalogPhaseWork => 'Trabajo';

  @override
  String get catalogPhaseWait => 'Espera';

  @override
  String get catalogPhaseMinutes => 'Minutos';

  @override
  String get catalogPhaseAdd => 'Añadir fase';

  @override
  String catalogPhasesTotal(int minutes) {
    return 'En total: $minutes minutos';
  }

  @override
  String get catalogPhasesInvalid =>
      'Cada fase necesita sus minutos, y la primera y la última son de trabajo.';

  @override
  String get catalogCleanup => 'Limpieza después (minutos)';

  @override
  String get catalogCleanupHint =>
      'Deja ocupados el espacio y la máquina. 0 si no hace falta.';

  @override
  String get catalogCleanupInvalid => 'De 0 a 240 minutos.';

  @override
  String get catalogCleanupBusy => 'También ocupa a quien atiende';

  @override
  String get catalogCleanupBusyHint =>
      'Si no, mientras se limpia puede empezar otra cita.';

  @override
  String get catalogMinDays => 'Días entre sesiones (opcional)';

  @override
  String get catalogMinDaysHint => 'Reservar antes avisa, no lo impide.';

  @override
  String get catalogMinDaysInvalid => 'De 1 día en adelante, o vacío.';

  @override
  String get catalogDepositSection => 'Adelanto';

  @override
  String get catalogDepositHint =>
      'Lo que se pide al reservar este servicio para guardar la hora.';

  @override
  String get catalogDepositNone => 'Sin adelanto';

  @override
  String get catalogDepositFixed => 'Un importe';

  @override
  String get catalogDepositPercent => 'Un porcentaje';

  @override
  String catalogDepositAmount(String symbol) {
    return 'Importe ($symbol)';
  }

  @override
  String get catalogDepositShare => 'Porcentaje (%)';

  @override
  String get catalogDepositAmountInvalid => 'Un importe mayor que cero.';

  @override
  String get catalogDepositShareInvalid => 'Más de 0 y hasta 100.';

  @override
  String get catalogResourcesSection => 'Dónde y con qué';

  @override
  String get catalogRooms => 'Dónde se hace';

  @override
  String get catalogRoomsHint =>
      'En cualquiera de los marcados que esté libre. Sin ninguno, no ocupa espacio.';

  @override
  String get catalogRoomsNone =>
      'El centro no tiene espacios dados de alta: este servicio no ocupa ninguno.';

  @override
  String get catalogEquipment => 'Qué necesita';

  @override
  String get catalogEquipmentHint =>
      'Todas las marcadas a la vez: dos citas no pueden compartirlas.';

  @override
  String get catalogEquipmentNone =>
      'El centro no tiene máquinas dadas de alta.';

  @override
  String get catalogNameTaken => 'Ya hay otro con ese nombre en esa categoría.';

  @override
  String get catalogCategoryInUse =>
      'Tiene servicios o productos dentro: quítalos o cámbialos de categoría antes.';

  @override
  String get businessCard => 'EL NEGOCIO';

  @override
  String get businessContactCard => 'DÓNDE ESTÁ Y CÓMO LLAMAR';

  @override
  String get businessAddress => 'Dirección';

  @override
  String get businessAddressHint => 'Sale en los recordatorios de cita.';

  @override
  String get businessPhone => 'Teléfono';

  @override
  String get businessWhatsapp => 'WhatsApp';

  @override
  String get businessWhatsappHint =>
      'Con el prefijo del país, empezando por +.';

  @override
  String get businessWhatsappInvalid =>
      'Le falta el prefijo del país, con su +.';

  @override
  String get businessTradeName => 'Nombre comercial';

  @override
  String get businessTradeNameRequired => 'Hace falta un nombre';

  @override
  String get businessLegalName => 'Razón social';

  @override
  String get businessTaxIdGeneric => 'Documento del contribuyente';

  @override
  String get businessRegime => 'Régimen tributario';

  @override
  String get businessRegimeHint => 'Decide qué comprobantes puede dar la caja.';

  @override
  String get businessType => 'A qué se dedica';

  @override
  String get businessTypeHint =>
      'Puede ser más de una cosa: marca todas las que haga el centro.';

  @override
  String businessTaxIdInvalid(String name) {
    return 'Revisa el número: no tiene el formato de un $name.';
  }

  @override
  String businessTaxIdTaken(String name) {
    return 'Ese $name ya lo tiene registrado otro centro.';
  }

  @override
  String get settingsAccount => 'Tu cuenta';

  @override
  String get settingsCash => 'Caja y métodos de pago';

  @override
  String get settingsSave => 'Guardar';

  @override
  String get settingsSaved => 'Guardado';

  @override
  String get unsavedTitle => 'Hay cambios sin guardar';

  @override
  String get unsavedBody => 'Si sales ahora, se pierde lo que has cambiado.';

  @override
  String get unsavedStay => 'Seguir aquí';

  @override
  String get unsavedLeave => 'Salir sin guardar';

  @override
  String get settingsSaveError =>
      'No se ha podido guardar. Inténtalo de nuevo.';

  @override
  String get settingsLoadError => 'No se ha podido cargar.';

  @override
  String get settingsInvalid => 'Esos valores no valen. Revísalos.';

  @override
  String get cashSettingsMethods => 'CON QUÉ SE PUEDE PAGAR';

  @override
  String get cashSettingsMethodsHint =>
      'Tiene que quedar al menos uno: el centro ha de poder cobrar.';

  @override
  String get cashSettingsMethodsOrder => 'La caja los ofrece en este orden.';

  @override
  String get cashSettingsFeeNone => 'Sin comisión';

  @override
  String cashSettingsFee(String fee) {
    return 'Comisión $fee';
  }

  @override
  String cashSettingsFeePercent(String percent) {
    return '$percent %';
  }

  @override
  String cashSettingsFeeFixed(String amount) {
    return '$amount por cobro';
  }

  @override
  String get cashSettingsFeeChange => 'Cambiar';

  @override
  String get cashSettingsFeeHint =>
      'Lo que tu proveedor te descuenta de cada cobro, con sus impuestos. La clienta paga lo mismo.';

  @override
  String get cashSettingsFeePercentLabel => 'Porcentaje';

  @override
  String cashSettingsFeePercentInvalid(String max) {
    return 'De 0 a $max';
  }

  @override
  String get cashSettingsFeeFixedLabel => 'Fijo por cobro (opcional)';

  @override
  String get cashSettingsFeeFixedInvalid =>
      'Escribe un importe, o déjalo vacío.';

  @override
  String cashSettingsFeeExample(String amount, String received) {
    return 'De un cobro de $amount te llegan $received.';
  }

  @override
  String get cashSettingsFeeExampleNone =>
      'Sin comisión: te llega todo lo que cobras.';

  @override
  String listMoveUp(String name) {
    return 'Subir $name';
  }

  @override
  String listMoveDown(String name) {
    return 'Bajar $name';
  }

  @override
  String get cashSettingsDiscount => 'Descuento que recepción aplica sola';

  @override
  String get cashSettingsDiscountHint =>
      'Por encima lo aprueba administración con su PIN.';

  @override
  String get cashSettingsDiscountLabel => 'Hasta';

  @override
  String get cashSettingsPercentInvalid => 'De 0 a 100';

  @override
  String get cashSettingsLate => 'El adelanto, si cancela tarde o no viene';

  @override
  String get cashSettingsLateRetain => 'Se lo queda el centro';

  @override
  String get cashSettingsLateCredit => 'Pasa a saldo a favor';

  @override
  String get cashSettingsCredit => 'El saldo a favor';

  @override
  String get cashSettingsCreditForever => 'No caduca';

  @override
  String get cashSettingsCreditExpires => 'Caduca';

  @override
  String get cashSettingsMonths => 'Meses';

  @override
  String cashSettingsMonthsRange(int max) {
    return 'De 1 a $max';
  }

  @override
  String get ticketPrinterCard => 'IMPRESORA DE TICKETS';

  @override
  String get ticketPrinterHint =>
      'Una impresora térmica de rollo en el mostrador. Con ella, el ticket se imprime desde la caja.';

  @override
  String get ticketPrinterNone => 'Sin impresora';

  @override
  String get ticketPrinterRoll58 => 'Rollo de 58 mm';

  @override
  String get ticketPrinterRoll80 => 'Rollo de 80 mm';

  @override
  String get ticketPrinterHost => 'Dirección en la red';

  @override
  String get ticketPrinterHostHint =>
      'La dirección IP de la impresora en la red del centro. Las tablets la necesitan para imprimir; un ordenador imprime con la impresora que tiene instalada.';

  @override
  String get ticketPrinterHostLabel => 'Dirección IP';

  @override
  String get ticketPrinterHostInvalid => 'Ejemplo: 192.168.1.50';

  @override
  String get ticketPrinterOnCharge => 'Imprimir al cobrar';

  @override
  String get ticketPrinterOnChargeHint =>
      'El ticket sale solo al cobrar, sin pedirlo.';

  @override
  String get ticketPrinterSample => 'Imprimir una prueba';

  @override
  String get ticketPrinterSampleError =>
      'La prueba no ha salido. Comprueba que la impresora está encendida y conectada, y que esa es su dirección.';

  @override
  String get agendaPreviousDay => 'Día anterior';

  @override
  String get agendaNextDay => 'Día siguiente';

  @override
  String get agendaToday => 'Hoy';

  @override
  String get agendaViewDay => 'Día';

  @override
  String get agendaViewWeek => 'Semana';

  @override
  String get agendaViewRooms => 'Espacios';

  @override
  String get agendaPreviousWeek => 'Semana anterior';

  @override
  String get agendaNextWeek => 'Semana siguiente';

  @override
  String get agendaWeekClosed => 'Cerrado';

  @override
  String get agendaWeekOff => 'Sin turno';

  @override
  String get agendaWeekEmpty => 'Nadie tiene turno esta semana.';

  @override
  String agendaWeekOpenDay(String day) {
    return 'Ver el $day';
  }

  @override
  String get agendaEmpty => 'No hay profesionales en turno este día.';

  @override
  String get nowWaiting => 'ESPERAN';

  @override
  String get nowToCharge => 'POR COBRAR';

  @override
  String get agendaClosed => 'El centro no abre este día.';

  @override
  String get agendaClosure => 'El centro cierra este día.';

  @override
  String agendaClosureBecause(String reason) {
    return 'El centro cierra este día: $reason.';
  }

  @override
  String agendaHolidayClosed(String name) {
    return 'Feriado: $name. El centro no abre.';
  }

  @override
  String agendaHolidayOpen(String name) {
    return 'Feriado: $name. El centro abre.';
  }

  @override
  String agendaOwnHours(String hours) {
    return 'Horario especial, $hours.';
  }

  @override
  String agendaOwnHoursBecause(String hours, String reason) {
    return 'Horario especial, $hours: $reason.';
  }

  @override
  String agendaHoursSpan(String from, String to) {
    return 'de $from a $to';
  }

  @override
  String agendaHoursAnd(String first, String last) {
    return '$first y $last';
  }

  @override
  String get agendaLoadError => 'No se ha podido cargar la agenda.';

  @override
  String agendaWalkIn(String client) {
    return '$client de paso';
  }

  @override
  String get agendaWait => 'Espera';

  @override
  String agendaServices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servicios',
      one: '1 servicio',
      zero: 'Sin servicios',
    );
    return '$_temp0';
  }

  @override
  String get statePendingDeposit => 'Falta el adelanto';

  @override
  String get stateBooked => 'Reservada';

  @override
  String get stateConfirmed => 'Confirmada';

  @override
  String get stateArrived => 'Llegó';

  @override
  String get stateToSign => 'Falta firma';

  @override
  String get stateInProgress => 'En curso';

  @override
  String get stateToCharge => 'Por cobrar';

  @override
  String get stateDone => 'Finalizada';

  @override
  String get stateServicePending => 'Pendiente';

  @override
  String get stateServiceDone => 'Finalizado';

  @override
  String get statusWithAccess => 'Con acceso';

  @override
  String get statusWithoutAccess => 'Sin acceso';

  @override
  String get statusDisabled => 'Desactivado';

  @override
  String get statusUnpublished => 'Sin publicar';

  @override
  String get statusOpen => 'Abierta';

  @override
  String get stateNotPerformed => 'No realizado';

  @override
  String get detailClose => 'Cerrar el detalle';

  @override
  String get detailArrived => 'Ha llegado';

  @override
  String get detailCharge => 'Cobrar';

  @override
  String get detailChargeDeposit => 'Cobrar el adelanto';

  @override
  String get detailConfirm => 'Confirmar';

  @override
  String get unconfirmAction => 'Quitar confirmación';

  @override
  String get detailNoShow => 'No se ha presentado';

  @override
  String get detailBack => 'Volver';

  @override
  String get detailCancelTitle => '¿Cancelar esta cita?';

  @override
  String cancelByClient(String client) {
    return '$client ha cancelado';
  }

  @override
  String cancelByClientLate(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Avisa con menos de $hours horas',
      one: 'Avisa con menos de 1 hora',
      zero: 'Avisa pasada su hora',
    );
    return '$_temp0: cuenta como falta.';
  }

  @override
  String get cancelByClientOnTime => 'Avisa a tiempo: no cuenta como falta.';

  @override
  String get cancelByCenter => 'Es cosa del centro o un error';

  @override
  String get cancelByCenterDetail =>
      'Se registró mal, está repetida o el centro no puede atenderla. Nunca cuenta como falta.';

  @override
  String get cancelLeaves => 'Se va sin hacerse nada';

  @override
  String get cancelLeavesDetail =>
      'Queda en su ficha como «No realizada», con el motivo. No cuenta como falta.';

  @override
  String get cancelLeavesDetailNoFile =>
      'Queda apuntada como «No realizada», con el motivo.';

  @override
  String get cancelMistake => 'Se registró por error';

  @override
  String get cancelMistakeDetail =>
      'No era esta persona, o no era para hoy. Se quita y no cuenta como falta.';

  @override
  String get cancelPaidNotice =>
      'Ya está cobrada. Después hay que devolver el dinero en Caja.';

  @override
  String get detailCancelReason => 'Motivo, si lo ha dicho';

  @override
  String get detailCancelConfirm => 'Sí, cancelar la cita';

  @override
  String get walkInCancelTitle => '¿Cancelar esta atención?';

  @override
  String get walkInCancelConfirm => 'Sí, cancelar la atención';

  @override
  String get undoArrivalAction => 'Deshacer la llegada';

  @override
  String get detailNoShowTitle => '¿No se ha presentado?';

  @override
  String get detailNoShowWarning =>
      'Su hueco queda libre y se le apunta una falta.';

  @override
  String get detailNoShowConfirm => 'Sí, no se ha presentado';

  @override
  String get detailCancelled => 'Cita cancelada.';

  @override
  String get detailCancelledLate =>
      'Cita cancelada fuera de plazo: cuenta como falta.';

  @override
  String get detailCancelledByCenter => 'Cita cancelada: no cuenta como falta.';

  @override
  String get detailNotPerformedDone => 'Apuntado: queda como «No realizada».';

  @override
  String get detailNoShowDone => 'Apuntado: no se ha presentado.';

  @override
  String get detailOutdated =>
      'Esta cita ha cambiado desde otra tablet. Así está ahora.';

  @override
  String detailDepositPending(String amount) {
    return 'Falta el adelanto de $amount. Se cobra antes de marcar la llegada.';
  }

  @override
  String detailServiceAt(String time, String professional) {
    return '$time · $professional';
  }

  @override
  String serviceStart(String service) {
    return 'Iniciar · $service';
  }

  @override
  String serviceFinish(String service) {
    return 'Finalizar · $service';
  }

  @override
  String get serviceStartShort => 'Iniciar';

  @override
  String get serviceFinishShort => 'Finalizar';

  @override
  String get serviceDrop => 'No se realiza';

  @override
  String serviceDropTitle(String service) {
    return '¿No se realiza $service?';
  }

  @override
  String get serviceDropWarning =>
      'Sale del importe de la cita y su hueco queda libre. Lo demás de la cita sigue.';

  @override
  String get serviceDropEndsVisit =>
      'Es lo único que quedaba y no se ha hecho nada: queda como «No realizada» y sale de la agenda.';

  @override
  String get serviceDropPaid =>
      'Este servicio ya está cobrado. Después hay que devolverlo en Caja.';

  @override
  String get serviceDropReason => 'Motivo';

  @override
  String get serviceDropConfirm => 'Sí, no se realiza';

  @override
  String get serviceNotes => 'Escribir las notas';

  @override
  String get finishBack => 'Volver a la cita';

  @override
  String notesTitle(String service) {
    return 'Notas · $service';
  }

  @override
  String get notesLabel => 'NOTAS DE LA SESIÓN';

  @override
  String get notesObservations => 'Observaciones';

  @override
  String get notesNumberInvalid => 'Escribe un número';

  @override
  String get notesMissing =>
      'Para darlas por terminadas faltan los campos con *.';

  @override
  String get notesEmpty => 'Escribe algo para darlas por terminadas.';

  @override
  String get notesLoadError =>
      'No se han podido cargar las notas de la sesión.';

  @override
  String get finishConfirm => 'Finalizar servicio';

  @override
  String get finishLater => 'Finalizar y dejar las notas para después';

  @override
  String get notesComplete => 'Dar las notas por terminadas';

  @override
  String get notesSaveDraft => 'Guardar sin terminar';

  @override
  String get finishDone => 'Servicio finalizado, con sus notas.';

  @override
  String get finishDoneLater =>
      'Servicio finalizado. Sus notas quedan pendientes.';

  @override
  String get notesDone => 'Notas terminadas.';

  @override
  String get notesSaved => 'Notas guardadas. Siguen pendientes de terminar.';

  @override
  String get servicePhotosBefore => 'Fotos de antes';

  @override
  String get servicePhotosAfter => 'Fotos de después';

  @override
  String get photosBefore => 'FOTOS DE ANTES';

  @override
  String get photosAfter => 'FOTOS DE DESPUÉS';

  @override
  String photosBeforeTitle(String service) {
    return 'Fotos de antes · $service';
  }

  @override
  String get photosTake => 'Hacer foto';

  @override
  String get photosTakeAnother => 'Hacer otra foto';

  @override
  String photoNumber(int number) {
    return 'Foto $number';
  }

  @override
  String get photosNote =>
      'Las fotos se guardan en su ficha clínica, no en la galería de la tablet.';

  @override
  String get photosSkip => 'Omitir las fotos, con motivo';

  @override
  String get photosSkipped => 'Se han omitido.';

  @override
  String get photosNotAuthorized => 'No ha autorizado fotos de sus sesiones.';

  @override
  String get photosAwaitAnswer =>
      'Falta su respuesta a la autorización de fotos. Hasta entonces no se le hacen.';

  @override
  String get photosSaveError =>
      'No se ha podido guardar la foto. Inténtalo de nuevo.';

  @override
  String get photosDone => 'Listo';

  @override
  String get finishPlain => 'Este servicio no lleva notas de sesión.';

  @override
  String get finishDonePlain => 'Servicio finalizado.';

  @override
  String get cameraShoot => 'Hacer la foto';

  @override
  String get cameraClose => 'Salir sin hacer la foto';

  @override
  String get cameraUse => 'Usar esta foto';

  @override
  String get cameraRetake => 'Repetir';

  @override
  String get cameraPrivacy =>
      'La foto va directa a su ficha. No se guarda en la galería ni en la tablet.';

  @override
  String get cameraDenied =>
      'La app no tiene permiso para usar la cámara. Dáselo en los ajustes de la tablet.';

  @override
  String get cameraMissing => 'Esta tablet no tiene cámara.';

  @override
  String get cameraFailed =>
      'No se ha podido usar la cámara. Sal y vuelve a intentarlo.';

  @override
  String get serviceConsentMissing => 'Falta firma';

  @override
  String serviceQuestionnaireFirst(String service) {
    return '$service no se inicia hasta que responda el cuestionario de salud. Si hoy no se le va a pedir, omítelo con su motivo.';
  }

  @override
  String get flowBeforeStart => 'ANTES DE EMPEZAR';

  @override
  String get flowLoadError => 'No se han podido cargar los pasos de la cita.';

  @override
  String get consentCoverTag => 'Vigente';

  @override
  String consentCoverDetail(String signed, String until) {
    return 'Firmado el $signed · vale hasta el $until';
  }

  @override
  String get consentAskAgain => 'Pedir que firme de nuevo';

  @override
  String get consentAskAgainTitle => '¿Pedir que firme de nuevo?';

  @override
  String consentAskAgainWarning(String service) {
    return 'El consentimiento de $service sigue vigente, pero volverá a firmarlo en esta cita antes de empezar. No se puede deshacer.';
  }

  @override
  String get consentAskAgainConfirm => 'Sí, pedir la firma';

  @override
  String get stepPhotosBefore => 'Fotos de antes';

  @override
  String get stepSessionNotes => 'Notas de la sesión';

  @override
  String get stepPhotosAfter => 'Fotos de después';

  @override
  String get stepRegistrationData => 'Datos personales';

  @override
  String get stepPrivacyPolicy => 'Política de privacidad';

  @override
  String get stepPhotoAuthorization => 'Autorización de fotos';

  @override
  String get stepHealthQuestionnaire => 'Cuestionario de salud';

  @override
  String stepConsent(String service) {
    return 'Consentimiento · $service';
  }

  @override
  String get stepDone => 'Hecho';

  @override
  String get stepSkipped => 'Omitido';

  @override
  String get stepByFrontDesk => 'Recepción';

  @override
  String handOver(String name) {
    return 'Entregar la tablet a $name';
  }

  @override
  String get handOverWalkIn => 'Entregar la tablet';

  @override
  String get skipAction => 'Omitir un paso';

  @override
  String get skipTitle => '¿Qué paso se omite?';

  @override
  String get skipWarning => 'Queda apuntado quién lo omitió y por qué.';

  @override
  String get skipReasonOther => 'Otro motivo';

  @override
  String get skipConfirm => 'Omitir el paso';

  @override
  String serviceConsentOwner(String professional, String service) {
    return 'Solo $professional puede iniciar $service, con su PIN.';
  }

  @override
  String get consentStartLabel => 'INICIAR SERVICIO';

  @override
  String get consentSigned => 'Consentimiento firmado en esta cita';

  @override
  String consentPinTitle(String name) {
    return '$name, tu PIN';
  }

  @override
  String get consentPinBody =>
      'Equivale a tu firma en el consentimiento. Solo tú puedes iniciar este servicio.';

  @override
  String clientStepOf(int step, int total) {
    return 'Paso $step de $total';
  }

  @override
  String get clientReturn => 'Devolver la tablet al personal';

  @override
  String clientHello(String name) {
    return 'Hola, $name';
  }

  @override
  String clientPermissionsLead(String which) {
    String _temp0 = intl.Intl.selectLogic(which, {
      'several': 'Antes de empezar, unas preguntas sobre tus datos.',
      'privacy': 'Antes de empezar, lee cómo cuidamos tus datos.',
      'photos': 'Antes de empezar, una pregunta sobre tus fotos.',
      'other': 'Antes de empezar, una pregunta rápida.',
    });
    return '$_temp0';
  }

  @override
  String clientPermissionsMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Elige una respuesta en cada una para continuar.',
      one: 'Elige una respuesta para continuar.',
    );
    return '$_temp0';
  }

  @override
  String get clientPrivacyRead =>
      'He leído y acepto la política de privacidad.';

  @override
  String get clientReadWhole => 'Leer entera';

  @override
  String get clientReadBack => 'Volver';

  @override
  String get clientAccept => 'Acepto';

  @override
  String get clientReject => 'No acepto';

  @override
  String get clientPrivacyRejectHint =>
      'Si no la aceptas, coméntalo en recepción antes de seguir.';

  @override
  String get clientPhotosTitle => '¿Nos dejas hacer fotos de tus sesiones?';

  @override
  String get clientPhotosBody =>
      'Sirven para seguir cómo va tu tratamiento. Se guardan en tu ficha, solo las ve el personal que te atiende y no se publican en ningún sitio.';

  @override
  String get clientPhotosHint =>
      'Las dos respuestas valen igual: tu tratamiento es el mismo. Puedes cambiarla cuando quieras en recepción.';

  @override
  String get clientOptionalLead =>
      'Esto es opcional: tu cita es la misma respondas lo que respondas, y puedes cambiarlo cuando quieras en recepción.';

  @override
  String get clientMarketingTitle =>
      '¿Quieres recibir nuestras novedades y promociones?';

  @override
  String get clientPublicityTitle =>
      '¿Nos dejas publicar tu imagen en redes y publicidad?';

  @override
  String get clientConfirmTitle =>
      '¿Ha cambiado algo en tu salud desde tu última visita?';

  @override
  String get clientConfirmBody =>
      'Esto es lo que nos contaste. Si todo sigue igual, no hace falta repetirlo.';

  @override
  String get clientConfirmSame => 'No, todo sigue igual';

  @override
  String get clientConfirmChange => 'Sí, quiero cambiar algo';

  @override
  String clientTreatmentLabel(String service) {
    return 'PARA TU SESIÓN DE HOY · $service';
  }

  @override
  String get clientQuestionnaireLead => 'Cuéntanos sobre tu salud.';

  @override
  String get clientQuestionnaireHint =>
      'Las preguntas con * hay que responderlas.';

  @override
  String get clientQuestionnairePrefilled =>
      'Hemos dejado lo que nos contaste la última vez. Cambia solo lo que ya no sea así. Las preguntas con * hay que responderlas.';

  @override
  String get clientMissingAnswers =>
      'Te falta responder alguna pregunta con *.';

  @override
  String get clientYes => 'Sí';

  @override
  String get clientNo => 'No';

  @override
  String get clientSignatureLabel => 'TU FIRMA';

  @override
  String get clientSignatureHint =>
      'Firma con el lápiz o con el dedo dentro del recuadro';

  @override
  String get clientSignatureTruth =>
      'Con tu firma confirmas que lo que has respondido es cierto.';

  @override
  String get clientSignatureTruthBoth =>
      'Con sus firmas confirman que lo respondido es cierto.';

  @override
  String get clientSignatureClear => 'Borrar y firmar otra vez';

  @override
  String get clientSignFinish => 'Firmar y terminar';

  @override
  String get clientSignTitle => 'Revisa y firma.';

  @override
  String get clientSignLead =>
      'Con una sola firma confirmas todo lo de esta lista. Toca cualquiera para leerlo entero.';

  @override
  String get clientSignLeadBoth =>
      'Con sus firmas confirman todo lo de esta lista. Toca cualquiera para leerlo entero.';

  @override
  String get clientSignQuestionnaire => 'Tu cuestionario de salud';

  @override
  String clientSignAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count respuestas',
      one: '1 respuesta',
    );
    return '$_temp0';
  }

  @override
  String get clientSignView => 'Ver';

  @override
  String get clientSignRead => 'Leer';

  @override
  String get clientSignRevise => 'Cambiar respuestas';

  @override
  String clientDoneTitle(String name) {
    return 'Gracias, $name';
  }

  @override
  String get clientDoneBody =>
      'Ya está todo. Devuelve la tablet a quien te está atendiendo.';

  @override
  String get clientDoneDeclinedBody =>
      'Devuelve la tablet a quien te está atendiendo y coméntale lo que necesites.';

  @override
  String get clientDoneLocked =>
      'La tablet queda bloqueada: para seguir usándola, el personal entra con su PIN.';

  @override
  String get clientStaff => 'Soy del personal';

  @override
  String get clientSaveError => 'No se ha podido guardar. Inténtalo de nuevo.';

  @override
  String get clientRecordIncomplete =>
      'Antes de firmar hay que completar tus datos en recepción. Devuelve la tablet, por favor.';

  @override
  String get clientBackToAgenda => 'Volver a la agenda';

  @override
  String clientGuardianTitle(String name) {
    return '$name es menor de edad';
  }

  @override
  String get clientGuardianLead =>
      'Su madre, su padre o su tutor también firma. ¿Quién viene hoy de acompañante?';

  @override
  String clientGuardianCard(String name) {
    return 'Quien firma con $name';
  }

  @override
  String get clientGuardianName => 'Nombre y apellidos';

  @override
  String get clientGuardianDocument => 'Documento de identidad';

  @override
  String clientGuardianNote(String name) {
    return 'Estos datos quedan junto a su firma en cada documento de $name. Se piden una sola vez.';
  }

  @override
  String get clientGuardianAlone =>
      'Si no viene nadie de acompañante, devuelve la tablet: sin esa firma no se puede seguir.';

  @override
  String clientGuardianRole(String name) {
    return 'Como madre, padre o tutor de $name.';
  }

  @override
  String get clientContinue => 'Continuar';

  @override
  String clientSignatureOf(String name) {
    return 'FIRMA DE $name';
  }

  @override
  String get alertsTitle => 'Antes de empezar';

  @override
  String alertsHidden(String professional) {
    return 'Su ficha tiene alertas. Avisa a $professional antes de empezar.';
  }

  @override
  String get alertsHiddenOwn =>
      'Su ficha tiene alertas y no tienes permiso para leerlas. Consúltalas con administración antes de empezar.';

  @override
  String get alertsReviewed => 'He revisado las alertas';

  @override
  String get alertsWarned => 'La he avisado';

  @override
  String get alertsConsulted => 'Las he consultado';

  @override
  String get alertsStart => 'Iniciar servicio';

  @override
  String get alertsPending =>
      'Su ficha tiene alertas que hay que tener en cuenta. Pulsa Iniciar otra vez para verlas.';

  @override
  String get detailMove => 'Cambiar';

  @override
  String get moveTitle => 'Cambiar la cita';

  @override
  String get moveClose => 'Cerrar sin cambiar nada';

  @override
  String moveNow(String day, String from, String to) {
    return 'Ahora: $day, de $from a $to';
  }

  @override
  String get moveStep => 'SUS SERVICIOS, EL DÍA Y LA HORA';

  @override
  String get moveNewTime => 'CÓMO QUEDA';

  @override
  String get moveTotal => 'Total';

  @override
  String get movePickSlot => 'Elige la hora.';

  @override
  String get moveCurrentSlot => 'Así es como ya está.';

  @override
  String get moveOtherDayWarning =>
      'Llevarla a otro día con menos antelación de la que pide el centro cuenta como falta.';

  @override
  String get moveSubmit => 'Guardar los cambios';

  @override
  String get moveDone => 'Cita cambiada.';

  @override
  String get moveNotify => 'Avisar por WhatsApp';

  @override
  String get moveNotifyError => 'No se ha podido abrir WhatsApp con el aviso.';

  @override
  String get moveNotMovable =>
      'Esta cita ya no se puede cambiar: se ha cancelado o ya se está atendiendo.';

  @override
  String get moveHere => 'Ponerla aquí';

  @override
  String get moveGoneBody =>
      'Se ha ocupado mientras la cambiabas. La cita sigue como estaba.';

  @override
  String get paymentUnpaid => 'Sin pagar';

  @override
  String get paymentDepositPaid => 'Adelanto pagado';

  @override
  String get paymentPaid => 'Pagada';

  @override
  String get bookingTitle => 'Nueva cita';

  @override
  String get bookingClose => 'Cerrar sin reservar';

  @override
  String bookingBack(String theClient) {
    return 'Volver a elegir $theClient';
  }

  @override
  String get bookingStepClient => 'PASO 1 DE 2 · ¿PARA QUIÉN ES?';

  @override
  String get bookingSearchLabel => 'Busca por nombre, teléfono o documento';

  @override
  String get bookingSearchHint => 'Escribe al menos dos letras para buscar.';

  @override
  String bookingSearchEmpty(String none, String query) {
    return 'No hay $none con «$query». Puedes dar el alta aquí al lado.';
  }

  @override
  String bookingSearchEmptyAskFrontDesk(String none, String query) {
    return 'No hay $none con «$query». Pide a recepción que dé el alta.';
  }

  @override
  String get bookingRegistrationFull => 'Registro completo';

  @override
  String get bookingRegistrationBasic => 'Registro básico';

  @override
  String get bookingFirstTimeTitle => '¿Es su primera vez?';

  @override
  String get bookingFirstTimeBody =>
      'Con nombre y teléfono basta para darle cita. El resto se le pide cuando llegue.';

  @override
  String get bookingNameLabel => 'Nombre y apellidos';

  @override
  String get bookingPhoneLabel => 'Teléfono';

  @override
  String get bookingPhoneHint => '987 654 321';

  @override
  String get bookingNameRequired => 'Escribe su nombre.';

  @override
  String get bookingPhoneInvalid =>
      'No parece un teléfono. Si es de otro país, escríbelo con su prefijo: +34 600 000 000.';

  @override
  String bookingDuplicate(String aClient) {
    return 'Ya hay $aClient con ese teléfono.';
  }

  @override
  String get bookingUseExisting => 'Usar esa ficha';

  @override
  String get bookingOtherPerson => 'Es otra persona';

  @override
  String get bookingRegister => 'Dar de alta y continuar';

  @override
  String get bookingStepServices =>
      'PASO 2 DE 2 · ¿QUÉ SE VA A HACER Y CUÁNDO?';

  @override
  String get bookingAddService => 'Añadir servicio';

  @override
  String get bookingAddAnother => 'Añadir otro servicio';

  @override
  String get bookingChange => 'Cambiar';

  @override
  String bookingRemove(String service) {
    return 'Quitar $service';
  }

  @override
  String get bookingNoServices =>
      'Elige el primer servicio para ver las horas libres.';

  @override
  String get bookingSlotsTitle => 'HORAS LIBRES';

  @override
  String get bookingNoSlots =>
      'Ese día la cita no cabe a ninguna hora. Prueba otro día.';

  @override
  String get bookingClosedDay => 'El centro no abre ese día. Prueba otro día.';

  @override
  String bookingClosedBecause(String reason) {
    return 'El centro cierra ese día: $reason. Prueba otro día.';
  }

  @override
  String bookingClosedHoliday(String name) {
    return 'Ese día es feriado ($name) y el centro no abre. Prueba otro día.';
  }

  @override
  String get bookingSummary => 'RESUMEN';

  @override
  String timeRange(String from, String to) {
    return 'De $from a $to';
  }

  @override
  String bookingLineAt(String professional, String from, String to) {
    return '$professional · $from a $to';
  }

  @override
  String get total => 'Total';

  @override
  String get bookingPriceNote => 'El precio queda fijado al reservar.';

  @override
  String bookingDeposit(String amount, int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours horas',
      one: '1 hora',
    );
    return 'Pide adelanto de $amount. La cita se guarda $_temp0 a la espera de cobrarlo.';
  }

  @override
  String get bookingNotesLabel => 'Nota para la cita';

  @override
  String get bookingNotesHint => 'Opcional';

  @override
  String get bookingSubmit => 'Reservar cita';

  @override
  String get bookingPickSlot => 'Elige una hora para reservar.';

  @override
  String clientClash(String when) {
    return 'Ya tiene cita $when ese día. Si es a propósito, dos servicios a la vez, sigue adelante.';
  }

  @override
  String clientClashTime(String from, String to) {
    return 'de $from a $to';
  }

  @override
  String clientClashTimeWith(String from, String to, String names) {
    return 'de $from a $to con $names';
  }

  @override
  String listLast(String rest, String last) {
    return '$rest y $last';
  }

  @override
  String get bookingGoneTitle => 'Ese hueco ya no está libre';

  @override
  String get bookingGoneBody =>
      'Se ha ocupado mientras reservabas. La cita no se ha guardado.';

  @override
  String get bookingNearest => 'LAS HORAS MÁS CERCANAS';

  @override
  String get bookingBookHere => 'Reservar aquí';

  @override
  String get bookingAllSlots => 'Ver todas las horas';

  @override
  String get bookingDone => 'Cita reservada.';

  @override
  String get bookingOutdated =>
      'Algo de la cita ha cambiado en el centro. Revisa los servicios y vuelve a intentarlo.';

  @override
  String get bookingPickService => '¿QUÉ SERVICIO?';

  @override
  String get bookingPickVariant => '¿CUÁL?';

  @override
  String get bookingPickProfessional => '¿CON QUIÉN?';

  @override
  String bookingWith(String professional) {
    return 'con $professional';
  }

  @override
  String get bookingNobody => 'Nadie del equipo tiene asignado este servicio.';

  @override
  String get bookingClosePicker => 'Cerrar';

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String durationHours(int hours) {
    return '$hours h';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String homeGreeting(String name) {
    return 'Hola, $name';
  }

  @override
  String get roleAdmin => 'Administración';

  @override
  String get roleReception => 'Recepción';

  @override
  String get roleProfessional => 'Profesional';

  @override
  String get permissionClinical => 'Permiso clínico';

  @override
  String get permissionDocuments => 'Documentos firmados';

  @override
  String get permissionScheduling => 'Permiso de agenda';

  @override
  String get lockAction => 'Bloquear';

  @override
  String get changePinAction => 'Cambiar mi PIN';

  @override
  String get changePinCurrent => 'PIN actual';

  @override
  String get changePinNew => 'PIN nuevo';

  @override
  String get changePinFormat => 'De 4 a 6 dígitos.';

  @override
  String get changePinSave => 'Guardar';

  @override
  String get changePinDone => 'PIN cambiado.';

  @override
  String get setPinAction => 'Poner mi PIN';

  @override
  String get setPinNew => 'Tu PIN';

  @override
  String get setPinDone => 'PIN puesto. Desde ahora entras con él.';

  @override
  String get setPinHint =>
      'Aún no tienes PIN. Con él entras en esta tablet sin tu correo y contraseña.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get termGenericSingular => 'cliente';

  @override
  String get termGenericPlural => 'clientes';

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
  String termNew(String gender, String term) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'f': 'Nueva $term',
      'other': 'Nuevo $term',
    });
    return '$_temp0';
  }

  @override
  String termNone(String gender, String term) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'f': 'ninguna $term',
      'other': 'ningún $term',
    });
    return '$_temp0';
  }

  @override
  String get businessTerm => 'Cómo llamas a quien atiendes';

  @override
  String get businessTermHint =>
      'Con esa palabra habla la app: en los títulos, los avisos y los informes.';

  @override
  String get settingsMessages => 'Mensajes';

  @override
  String get messagesCard => 'LO QUE RECIBE LA CLIENTA';

  @override
  String get messagesHint =>
      'Cada mensaje sale con el texto que la app propone hasta que escribes el tuyo. Los correos solo llegan a quien tiene correo en su ficha.';

  @override
  String get messageKindReminder => 'Recordatorio de cita';

  @override
  String get messageKindReschedule => 'Cambio de cita';

  @override
  String get messageKindReceipt => 'Comprobante de compra';

  @override
  String get messageKindSigned => 'Documento firmado';

  @override
  String get messageChannelEmail => 'Correo';

  @override
  String get messageChannelWhatsapp => 'WhatsApp';

  @override
  String get messageWhenReminderEmail => 'Sale solo el día antes.';

  @override
  String messageWhenReminderEmailAt(String time) {
    return 'Sale solo el día antes, a las $time.';
  }

  @override
  String get messageWhenReminderOff =>
      'Ahora no sale: los recordatorios están apagados en «Citas y reservas».';

  @override
  String get messageWhenReminderWhatsapp =>
      'Lo envía recepción, cita a cita, con el mensaje ya escrito.';

  @override
  String get messageWhenReschedule =>
      'Sale solo cuando una cita pasa a otro día.';

  @override
  String get messageWhenRescheduleWhatsapp =>
      'Lo envía recepción con un toque, después de cambiar una cita.';

  @override
  String get messageWhenReceipt =>
      'Acompaña al comprobante cuando se envía por correo.';

  @override
  String get messageWhenSigned =>
      'Sale solo cuando la clienta firma, con su copia adjunta.';

  @override
  String get messageProposed => 'Texto propuesto';

  @override
  String get messageOwn => 'Texto del centro';

  @override
  String messageTitle(String kind, String channel) {
    return '$kind · $channel';
  }

  @override
  String get messageTextCard => 'EL TEXTO';

  @override
  String get messageSubject => 'Asunto';

  @override
  String get messageBody => 'Mensaje';

  @override
  String get messageFieldsHint =>
      'Datos que se rellenan solos. Toca uno para ponerlo donde está el cursor.';

  @override
  String get messageFieldFirstName => 'Nombre';

  @override
  String get messageFieldFullName => 'Nombre y apellidos';

  @override
  String get messageFieldDate => 'Fecha';

  @override
  String get messageFieldTime => 'Hora';

  @override
  String get messageFieldServices => 'Servicios';

  @override
  String get messageFieldCenter => 'Centro';

  @override
  String get messageFieldAddress => 'Dirección';

  @override
  String get messageFieldPhone => 'Teléfono';

  @override
  String get messageFieldWhatsapp => 'WhatsApp';

  @override
  String get messageFieldLink => 'Enlace al comprobante';

  @override
  String get messageSampleLink => 'https://…/ticket';

  @override
  String get messageWhenReceiptWhatsapp =>
      'Lo abre quien cobra, desde la venta cobrada: lleva el enlace que abre el comprobante.';

  @override
  String get messagePreviewCard => 'ASÍ LE LLEGA';

  @override
  String get messagePreviewHint => 'Con datos de ejemplo y los de tu centro.';

  @override
  String get messageSampleClient => 'Ana Torres';

  @override
  String get messageSampleService => 'Limpieza facial';

  @override
  String get messageMissingAddress =>
      'Tu centro no tiene puesta la dirección: ese dato sale vacío. Se pone en «Datos del negocio».';

  @override
  String get messageMissingPhone =>
      'Tu centro no tiene puesto el teléfono: ese dato sale vacío. Se pone en «Datos del negocio».';

  @override
  String get messageMissingWhatsapp =>
      'Tu centro no tiene puesto el WhatsApp: ese dato sale vacío. Se pone en «Datos del negocio».';

  @override
  String messageFlawStrange(String what) {
    return '«$what» no es un dato de este mensaje. Quítalo o pon uno de la lista.';
  }

  @override
  String get messageFlawBraces =>
      'Hay unas llaves sueltas, de un dato a medio escribir. Bórralas o pon el dato de la lista.';

  @override
  String get messageReset => 'Volver al texto propuesto';

  @override
  String get messageResetConfirm =>
      'Se borra el texto de tu centro y el mensaje vuelve a salir con el propuesto.';

  @override
  String get messageResetYes => 'Sí, volver';

  @override
  String get messageResetDone =>
      'El mensaje vuelve a salir con el texto propuesto.';

  @override
  String get settingsGroupSecurity => 'SEGURIDAD Y DATOS';

  @override
  String get settingsDevices => 'Dispositivos';

  @override
  String get screenLockCard => 'BLOQUEO DE LA PANTALLA';

  @override
  String get screenLockHint =>
      'Quien coja la tablet tiene que entrar con su PIN. Con la tablet en manos de la clienta no se bloquea.';

  @override
  String get screenLockAfter => 'Tras un rato sin usarla';

  @override
  String screenLockMinutes(int count) {
    return '$count min';
  }

  @override
  String get screenLockOnScreenOff => 'Al apagarse la pantalla';

  @override
  String get screenLockOnScreenOffHint =>
      'Se bloquea en el momento, sin esperar a esos minutos. Elegir una foto o un archivo no la apaga.';

  @override
  String get devicesLinkedCard => 'CON ACCESO AL CENTRO';

  @override
  String get devicesLinkedHint =>
      'Desde estos se puede entrar con un PIN. Si uno se pierde o deja de usarse, desvincúlalo: pierde el acceso al instante.';

  @override
  String get devicesAddHint =>
      'Para añadir otro, abre la app en él y entra con tu cuenta de administración. Solo hace falta una vez.';

  @override
  String get devicesUnlinkedCard => 'YA SIN ACCESO';

  @override
  String get deviceTablet => 'Tablet';

  @override
  String get deviceWeb => 'Ordenador';

  @override
  String get deviceCurrent => 'El que estás usando';

  @override
  String deviceSince(String day) {
    return 'Desde el $day';
  }

  @override
  String get deviceUnlink => 'Desvincular';

  @override
  String get deviceUnlinkConfirm =>
      'Pierde el acceso al instante. Para volver a entrar desde él habrá que vincularlo de nuevo con una cuenta de administración.';

  @override
  String get deviceUnlinkCurrentConfirm =>
      'Es el que estás usando. Al desvincularlo se cierra la sesión y no se podrá usar hasta que alguien de administración lo vincule de nuevo.';

  @override
  String devicesShowEarlier(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver los $count anteriores',
      one: 'Ver el anterior',
    );
    return '$_temp0';
  }

  @override
  String momentToday(String time) {
    return 'hoy, $time';
  }

  @override
  String momentYesterday(String time) {
    return 'ayer, $time';
  }

  @override
  String momentOn(String day) {
    return 'el $day';
  }

  @override
  String deviceLastUse(String when) {
    return 'Último uso: $when';
  }

  @override
  String get settingsData => 'Copia de los datos';

  @override
  String get dataCenterCard => 'TODO LO DEL CENTRO';

  @override
  String get dataCenterHint =>
      'Un archivo con todo: fichas, citas, ventas y comprobantes en una hoja de Excel, y los documentos firmados y las fotos en sus carpetas. Son tus datos: puedes pedirlo cuando quieras.';

  @override
  String get dataSensitive =>
      'Lleva datos personales y de salud. Guárdalo donde solo llegues tú, y bórralo de la tablet cuando lo hayas copiado.';

  @override
  String get dataPrepare => 'Preparar una copia';

  @override
  String get dataPreparingHint =>
      'Se está preparando. Con fotos puede tardar unos minutos: puedes seguir trabajando y volver luego.';

  @override
  String get dataListCard => 'COPIAS PEDIDAS';

  @override
  String get dataListHint =>
      'Una copia se puede guardar durante 7 días. Después se borra del servidor y queda apuntado quién la pidió.';

  @override
  String get dataListEmpty => 'Todavía no se ha pedido ninguna.';

  @override
  String get dataWholeCenter => 'El centro entero';

  @override
  String dataClientFile(String name) {
    return 'La ficha de $name';
  }

  @override
  String get dataClientFileUnnamed => 'La ficha de una clienta';

  @override
  String dataRequestedBy(String who, String when) {
    return 'La pidió $who · $when';
  }

  @override
  String get dataStatePreparing => 'Preparándose…';

  @override
  String get dataStateReady => 'Lista';

  @override
  String dataReadyUntil(String size, String day) {
    return '$size · Se puede guardar hasta el $day';
  }

  @override
  String get dataStateFailed => 'No se pudo preparar';

  @override
  String get dataFailedHint => 'Pide otra.';

  @override
  String get dataStateExpired => 'Caducada';

  @override
  String get dataExpiredHint => 'Ya no se puede guardar: pasaron sus 7 días.';

  @override
  String get dataSave => 'Guardar';

  @override
  String dataDownloading(int percent) {
    return 'Descargando… $percent %';
  }

  @override
  String get dataDownloadingUnknown => 'Descargando…';

  @override
  String get dataSaved => 'Guardada';

  @override
  String dataShowEarlier(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver las $count anteriores',
      one: 'Ver la anterior',
    );
    return '$_temp0';
  }

  @override
  String get settingsSetup => 'Puesta en marcha';

  @override
  String get setupCard => 'CÓMO VA TU CENTRO';

  @override
  String setupPercent(int percent) {
    return '$percent %';
  }

  @override
  String get setupReady => 'Tu centro ya puede dar citas.';

  @override
  String setupNotReady(String what) {
    return 'Para dar citas falta: $what.';
  }

  @override
  String get setupHint =>
      'Lo que se puede comprobar se da por hecho solo, según lo vas configurando. Puedes dejarlo a medias y volver.';

  @override
  String get setupDone => 'Hecho';

  @override
  String get setupPending => 'Falta';

  @override
  String get setupNeeded => 'Falta para dar citas';

  @override
  String get setupSkipped => 'No se va a hacer';

  @override
  String get setupGo => 'Ir';

  @override
  String get setupMarkDone => 'Ya está';

  @override
  String get setupUnmark => 'Desmarcar';

  @override
  String get setupSkip => 'No lo voy a hacer';

  @override
  String get setupUnskip => 'Sí lo voy a hacer';

  @override
  String get setupBaseCatalog => 'Catálogo base';

  @override
  String get setupBusinessData => 'Datos del negocio';

  @override
  String get setupBusinessDataHint =>
      'Razón social, documento del contribuyente y régimen tributario.';

  @override
  String get setupCenterType => 'A qué se dedica el centro';

  @override
  String get setupCenterTypeHint =>
      'Dice qué partes de la app usa y qué catálogo se le propone.';

  @override
  String get setupOpeningHours => 'Horario';

  @override
  String get setupOpeningHoursHint => 'Cuándo abre el centro.';

  @override
  String get setupResources => 'Espacios';

  @override
  String get setupResourcesHint => 'Al menos una cabina o un puesto.';

  @override
  String get setupCatalog => 'Servicios';

  @override
  String get setupCatalogHint =>
      'Al menos un servicio que haga alguien del equipo.';

  @override
  String get setupTeam => 'Equipo';

  @override
  String get setupTeamHint => 'Al menos una profesional con horario.';

  @override
  String get setupDocuments => 'Consentimientos';

  @override
  String get setupDocumentsHint =>
      'Un consentimiento publicado, si el centro los pide.';

  @override
  String get setupCash => 'Caja y reglas';

  @override
  String get setupCashHint =>
      'Revisa con qué se paga, los descuentos y las reglas de reserva.';

  @override
  String get setupPrivacyPolicy => 'Política de privacidad';

  @override
  String get setupPrivacyPolicyHint => 'El texto que se acepta al registrarse.';

  @override
  String get baseCatalogTitle => 'Catálogo base';

  @override
  String get baseCatalogCard => 'SERVICIOS HABITUALES';

  @override
  String get baseCatalogHint =>
      'Servicios habituales en centros como el tuyo, con una duración orientativa. Marca los que haces y ponles tu precio; después se ajustan como cualquier otro.';

  @override
  String baseCatalogMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get baseCatalogOwned => 'Ya lo tienes';

  @override
  String get baseCatalogPrice => 'Precio';

  @override
  String get baseCatalogWho => 'Quién los hace';

  @override
  String get baseCatalogNoTeam =>
      'Aún no hay nadie que atienda. Los servicios se crean, y quién los hace se dice después en la ficha de cada uno.';

  @override
  String get baseCatalogNobody =>
      'Sin nadie se crean, pero no se podrán reservar hasta decir quién los hace en la ficha de cada uno.';

  @override
  String baseCatalogAdopt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Añadir $count servicios',
      one: 'Añadir 1 servicio',
      zero: 'Añadir servicios',
    );
    return '$_temp0';
  }

  @override
  String baseCatalogAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se han añadido $count servicios al catálogo.',
      one: 'Se ha añadido 1 servicio al catálogo.',
      zero: 'No se ha añadido ninguno: ya los tenías.',
    );
    return '$_temp0';
  }

  @override
  String get logoCard => 'LOGO';

  @override
  String get logoNone => 'Sin logo';

  @override
  String get logoHint =>
      'Sale arriba en el ticket que se le da o se le envía a quien compra. Vale una imagen PNG o JPG; si es grande, se reduce sola.';

  @override
  String get logoChoose => 'Elegir imagen';

  @override
  String get logoChange => 'Cambiar';

  @override
  String get logoRemove => 'Quitar';

  @override
  String get logoRemoveConfirm => 'El ticket volverá a salir sin logo.';

  @override
  String get logoUnreadable =>
      'Eso no se ha podido leer como imagen. Elige un PNG o un JPG.';

  @override
  String get sectionReminders => 'Preparar';

  @override
  String get remindersTitle => 'Preparar el día';

  @override
  String get remindersToday => 'Hoy';

  @override
  String get remindersTomorrow => 'Mañana';

  @override
  String get remindersNone => 'No hay citas por llegar ese día';

  @override
  String get remindersNoneHint =>
      'Las que se reserven para entonces saldrán aquí.';

  @override
  String get remindersFilterNone => 'Ninguna así: en eso está todo en orden.';

  @override
  String get remindersStatAll => 'Por llegar';

  @override
  String get remindersStatSettle => 'Por resolver';

  @override
  String get remindersWhatsapp => 'Enviar WhatsApp';

  @override
  String get remindersOpenAgain => 'Volver a abrir WhatsApp';

  @override
  String remindersSentAt(String time) {
    return 'Aviso enviado a las $time';
  }

  @override
  String get remindersConfirm => 'Marcar confirmada';

  @override
  String get remindersConfirmed => 'Confirmada';

  @override
  String get remindersGone =>
      'Esa cita ya no está para recordar: se ha cancelado o ya ha llegado.';

  @override
  String get remindersCannotOpen =>
      'No se ha podido abrir WhatsApp en este dispositivo.';

  @override
  String get remindersError => 'No se ha podido hacer. Inténtalo de nuevo.';

  @override
  String get remindersLoadError => 'No se han podido cargar los recordatorios.';

  @override
  String get remindersNotSent => 'Sin avisar';

  @override
  String get remindersNotConfirmed => 'Sin confirmar';

  @override
  String get remindersHint =>
      'Avisa por WhatsApp y deja listo lo que falte antes de que lleguen.';

  @override
  String get remindersFirstVisit => 'Primera visita';

  @override
  String get remindersIncompleteRecord =>
      'A su ficha le faltan el documento o la fecha de nacimiento, y un servicio de la cita los pide.';

  @override
  String get remindersCompleteData => 'Completar ficha';

  @override
  String get remindersUnpaidDeposit => 'El adelanto de la cita está sin pagar.';

  @override
  String get remindersChargeDeposit => 'Cobrar adelanto';

  @override
  String get waitlistTitle => 'Lista de espera';

  @override
  String get waitlistClose => 'Cerrar la lista de espera';

  @override
  String waitlistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esperando',
      one: '1 esperando',
      zero: 'Nadie espera',
    );
    return '$_temp0 · la que lleva más tiempo, primero';
  }

  @override
  String get waitlistEmpty =>
      'No hay nadie esperando un hueco. Se apunta a alguien al reservar, cuando la cita no cabe ese día.';

  @override
  String get waitlistLoadError => 'No se ha podido cargar la lista de espera.';

  @override
  String waitlistWith(String name) {
    return 'con $name';
  }

  @override
  String get waitlistWithAnyone => 'con quien sea';

  @override
  String get waitlistServiceGone => 'Un servicio que ya no se ofrece';

  @override
  String waitlistBetween(String from, String to) {
    return 'Le vale del $from al $to';
  }

  @override
  String waitlistOnDay(String day) {
    return 'Le vale el $day';
  }

  @override
  String waitlistNote(String text) {
    return 'Nota: $text';
  }

  @override
  String get waitlistBook => 'Reservar cita';

  @override
  String get waitlistRemove => 'Quitar de la lista';

  @override
  String get waitlistRemoveConfirm =>
      'Deja de esperar: ya no saldrá en la lista.';

  @override
  String get waitlistOfferTitle => '¿Le vale otro día cercano?';

  @override
  String waitlistOfferBody(String about) {
    return 'Apúntala en la lista de espera y, cuando se libere un hueco, la llamas. Queda apuntada para $about.';
  }

  @override
  String waitlistAbout(String service, String professional) {
    return '«$service» con $professional';
  }

  @override
  String waitlistAlso(String services) {
    return 'También: $services';
  }

  @override
  String get waitlistFrom => 'Le vale desde';

  @override
  String get waitlistTo => 'Le vale hasta';

  @override
  String waitlistFromDay(String day) {
    return 'Desde: $day';
  }

  @override
  String waitlistToDay(String day) {
    return 'Hasta: $day';
  }

  @override
  String get waitlistAdd => 'Apuntar en la lista de espera';

  @override
  String get waitlistAdded => 'Apuntada en la lista de espera.';

  @override
  String waitlistFreed(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de la lista de espera encajan',
      one: '1 de la lista de espera encaja',
    );
    return 'Se ha liberado un hueco el $when. $_temp0 en él.';
  }

  @override
  String waitlistFreedWhen(String day, String time) {
    return '$day a las $time';
  }

  @override
  String get waitlistSeeFitting => 'Ver quién encaja';

  @override
  String get waitlistDismissFreed => 'Cerrar el aviso';

  @override
  String waitlistFittingOnly(String when) {
    return 'Encajan en el hueco del $when.';
  }

  @override
  String get waitlistSeeAll => 'Ver toda la lista';

  @override
  String get waitlistNobodyFits =>
      'Ya no queda nadie esperando que encaje en ese hueco.';

  @override
  String waitlistPastCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ya pasaron su fecha: llámalas por si aún la quieren',
      one: '1 ya pasó su fecha: llámala por si aún la quiere',
    );
    return '$_temp0';
  }

  @override
  String get clientMaintenanceTitle => 'MANTENIMIENTO Y DERECHOS';

  @override
  String get clientExportTitle => 'Exportar sus datos';

  @override
  String get clientExportAbout =>
      'Un archivo con sus datos, citas, ventas, comprobantes, documentos firmados y fotos, por si te los pide.';

  @override
  String get clientExportAction => 'Preparar el archivo';

  @override
  String get clientExportRequested =>
      'El archivo se está preparando. Cuando esté listo se guarda desde Ajustes › Copia de los datos, y allí sigue 7 días.';

  @override
  String get clientExportSee => 'Ir a Copia de los datos';

  @override
  String get clientExportError => 'No se ha podido preparar el archivo.';

  @override
  String get clientMergeTitle => 'Fusionar con una ficha duplicada';

  @override
  String get clientMergeAbout =>
      'Si tiene dos fichas: quedan en una sola, con el historial de las dos.';

  @override
  String get clientMergeAction => 'Buscar la otra ficha';

  @override
  String get clientSuppressTitle => 'Suprimir sus datos personales';

  @override
  String get clientSuppressAbout =>
      'Si pide que se borren. Sus citas, comprobantes e información clínica se conservan sin su nombre.';

  @override
  String get clientSuppressAction => 'Suprimir sus datos';

  @override
  String clientSuppressQuestion(String name) {
    return '¿Suprimir los datos de $name?';
  }

  @override
  String get clientSuppressWarning =>
      'Se borran su nombre, teléfono, correo, documento, fecha de nacimiento, notas, etiquetas y datos fiscales. Sus citas, comprobantes e información clínica se conservan sin su nombre los plazos legales. No se puede deshacer.';

  @override
  String get clientSuppressConfirm => 'Sí, suprimir sus datos';

  @override
  String get clientSuppressError => 'No se han podido suprimir sus datos.';

  @override
  String get clientSuppressed => 'Datos suprimidos.';

  @override
  String get clientHasOpenAppointments =>
      'Tiene citas sin terminar. Cancélalas o ciérralas antes de suprimir sus datos.';

  @override
  String get clientIsWaiting =>
      'Sigue en la lista de espera. Hay que quitar su espera antes de suprimir sus datos.';

  @override
  String get clientHasCredit =>
      'Tiene saldo a favor. Hay que devolvérselo antes de suprimir sus datos.';

  @override
  String get clientMergeScreenTitle => 'Fusionar fichas';

  @override
  String get clientMergeClose => 'Cerrar sin fusionar';

  @override
  String get clientMergeSearchHint =>
      'Busca la otra ficha por nombre o teléfono';

  @override
  String get clientMergeSamePhone => 'CON SU MISMO TELÉFONO';

  @override
  String get clientMergeTypeHint =>
      'Escribe el nombre o el teléfono de la otra ficha.';

  @override
  String get clientMergeNoResults =>
      'No hay otra ficha con ese nombre o teléfono.';

  @override
  String get clientMergeSearchError => 'No se ha podido buscar.';

  @override
  String get clientMergeKept => 'SE CONSERVA';

  @override
  String get clientMergeAbsorbed => 'SE ABSORBE Y DEJA DE USARSE';

  @override
  String get clientMergeNoDocument => 'sin documento';

  @override
  String clientMergeSince(String day) {
    return 'Ficha creada el $day';
  }

  @override
  String get clientMergeWarning =>
      'Quedan el nombre, el teléfono y los demás datos de la que se conserva; de la otra solo se toman los que a esta le falten. Sus citas, ventas, saldo, documentos, fotos y notas pasan a esta. No se puede deshacer.';

  @override
  String clientMergePhoneLost(String phone) {
    return 'El teléfono $phone de la otra no se guarda.';
  }

  @override
  String get clientMergeSwap => 'Conservar la otra';

  @override
  String get clientMergeChooseAnother => 'Elegir otra ficha';

  @override
  String get clientMergeConfirm => 'Fusionar las fichas';

  @override
  String get clientMergeError => 'No se han podido fusionar las fichas.';

  @override
  String get clientMerged => 'Fichas fusionadas.';

  @override
  String get tagsTitle => 'Etiquetas';

  @override
  String get tagsClose => 'Cerrar las etiquetas';

  @override
  String tagsInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en uso',
      one: '1 en uso',
      zero: 'Ninguna en uso',
    );
    return '$_temp0';
  }

  @override
  String get tagsAbout =>
      'Sirven para clasificar las fichas: «VIP», «Piel sensible»… Se ponen desde los datos de cada ficha.';

  @override
  String get tagsNewName => 'Nombre de la etiqueta nueva';

  @override
  String get tagsAdd => 'Añadir etiqueta';

  @override
  String get tagsName => 'Nombre';

  @override
  String get tagsEdit => 'Editar';

  @override
  String get tagsSave => 'Guardar';

  @override
  String get tagsRetire => 'Dejar de ofrecer';

  @override
  String get tagsRestore => 'Volver a ofrecer';

  @override
  String get tagsRetiredTitle => 'YA NO SE OFRECEN';

  @override
  String get tagsRetiredAbout =>
      'No se pone a nadie más. Quien la tiene la conserva.';

  @override
  String get tagsEmpty => 'Todavía no hay ninguna etiqueta.';

  @override
  String get tagsLoadError => 'No se han podido cargar las etiquetas.';

  @override
  String get tagsSaveError => 'No se ha podido guardar la etiqueta.';

  @override
  String get tagNameTaken =>
      'Ya hay una etiqueta con ese nombre. Si dejó de ofrecerse, vuelve a ofrecerla desde «Etiquetas».';

  @override
  String get tagNoColor => 'Sin color';

  @override
  String tagColorOption(int number) {
    return 'Color $number';
  }

  @override
  String get clientFormNewTag => 'Etiqueta nueva';

  @override
  String get clientFormCreateTag => 'Crear y poner';

  @override
  String get clientFormAddTag => 'Nueva etiqueta';

  @override
  String get settingsImport => 'Importar fichas';

  @override
  String get importFileCard => 'DESDE UN ARCHIVO';

  @override
  String get importAbout =>
      'Trae de una vez las fichas que ya tienes en un Excel o en un CSV: una fila por persona, con los títulos en la primera. Hacen falta el nombre y el teléfono; el email, el documento, la fecha de nacimiento y las notas son opcionales. Hasta 2000 filas por archivo.';

  @override
  String get importAboutPreview =>
      'Antes de crear nada verás qué se va a importar.';

  @override
  String get importSaveTemplate => 'Guardar la plantilla';

  @override
  String get importTemplateSaved => 'Plantilla guardada.';

  @override
  String get importPick => 'Elegir el archivo';

  @override
  String get importPickAnother => 'Elegir otro archivo';

  @override
  String get importPreviewCard => 'LO QUE TRAE EL ARCHIVO';

  @override
  String importRowsRead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filas leídas',
      one: '1 fila leída',
    );
    return '$_temp0';
  }

  @override
  String importGroupInvalid(int count) {
    return 'No valen · $count';
  }

  @override
  String importGroupDuplicate(int count) {
    return 'Parecen repetidas · $count';
  }

  @override
  String importGroupValid(int count) {
    return 'Se importan · $count';
  }

  @override
  String get importGroupEmpty => 'Ninguna fila.';

  @override
  String importRowNumber(int number) {
    return 'Fila $number';
  }

  @override
  String get importStateInvalid => 'Con errores';

  @override
  String get importStateDuplicate => 'Repetida';

  @override
  String get importNoName => 'Sin nombre';

  @override
  String get importNoPhone => 'Sin teléfono';

  @override
  String importSameAsClient(String name) {
    return 'Mismo teléfono o documento que $name, que ya tiene ficha.';
  }

  @override
  String importSameAsRow(int number) {
    return 'Mismo teléfono o documento que la fila $number.';
  }

  @override
  String get importSameAsUnknown =>
      'Mismo teléfono o documento que una ficha que ya existe.';

  @override
  String importShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver $count más',
      one: 'Ver 1 más',
    );
    return '$_temp0';
  }

  @override
  String get importWithDuplicates =>
      'Importar también las que parecen repetidas';

  @override
  String get importWithDuplicatesHint =>
      'Si son personas distintas que comparten teléfono, también tendrán su ficha. Si no, se las salta.';

  @override
  String get importPrivacyHint =>
      'Quedan con la política de privacidad pendiente: se les pide en su próxima visita.';

  @override
  String get importNothing =>
      'No hay ninguna fila que se pueda importar. Corrige el archivo y vuelve a elegirlo.';

  @override
  String importConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importar $count fichas',
      one: 'Importar 1 ficha',
      zero: 'Importar',
    );
    return '$_temp0';
  }

  @override
  String get importDoneCard => 'IMPORTACIÓN HECHA';

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se han creado $count fichas',
      one: 'Se ha creado 1 ficha',
      zero: 'No se ha creado ninguna ficha',
    );
    return '$_temp0';
  }

  @override
  String importLeftInvalid(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filas no valían.',
      one: '1 fila no valía.',
    );
    return '$_temp0';
  }

  @override
  String importLeftSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parecían repetidas y no se han importado.',
      one: '1 parecía repetida y no se ha importado.',
    );
    return '$_temp0';
  }

  @override
  String get importFixAndRetry =>
      'Corrige el archivo y vuelve a subirlo: las que ya están no se repiten.';

  @override
  String get importFileInvalid =>
      'No se ha podido leer el archivo. Tiene que ser un Excel o un CSV, con alguna fila bajo los títulos y de menos de 5 MB.';

  @override
  String get importColumnsMissing =>
      'Al archivo le faltan las columnas «Nombre» o «Teléfono». Tienen que estar, con esos títulos, en la primera fila.';

  @override
  String get importTooManyRows =>
      'El archivo tiene más de 2000 filas. Pártelo en varios y súbelos uno a uno.';

  @override
  String get walkInTitle => 'Atender ahora';

  @override
  String get walkInStepClient => 'PASO 1 DE 2 · ¿A QUIÉN SE ATIENDE?';

  @override
  String get walkInStepServices => 'PASO 2 DE 2 · ¿QUÉ SE LE VA A HACER?';

  @override
  String get walkInAnonymousTitle => 'Alguien de paso';

  @override
  String get walkInAnonymousHint =>
      'No deja sus datos. Solo para los servicios que no piden ficha.';

  @override
  String get walkInAnonymousGo => 'Seguir sin ficha';

  @override
  String get walkInAnonymous => 'De paso, sin ficha';

  @override
  String get walkInNeedsRecord => 'Pide ficha';

  @override
  String get walkInToday => 'HOY';

  @override
  String get walkInNow => 'Ahora';

  @override
  String walkInNowAt(String time) {
    return 'Ahora · $time';
  }

  @override
  String walkInNotNow(int minutes) {
    return 'Ahora mismo no cabe. Puede esperar a una de estas horas, como mucho $minutes minutos.';
  }

  @override
  String walkInNoSlots(int minutes) {
    return 'No cabe ni ahora ni en los próximos $minutes minutos.';
  }

  @override
  String get walkInBookLater => 'Darle cita para más tarde';

  @override
  String get walkInBookLaterNeedsRecord =>
      'Para darle cita más tarde hace falta su ficha.';

  @override
  String get walkInNoLongerNow =>
      'Ha pasado demasiado rato y esa hora ya no es «ahora». Elige otra.';

  @override
  String get walkInPickSlot => 'Elige una hora de hoy.';

  @override
  String get walkInSubmitNow => 'Atender ahora';

  @override
  String walkInSubmitAt(String time) {
    return 'Atender a las $time';
  }

  @override
  String get walkInDone => 'Atención registrada.';

  @override
  String get repeatTitle => 'Repetir la cita';

  @override
  String get repeatEveryWeeks => 'Cada cuántas semanas';

  @override
  String get repeatOccurrences => 'Cuántas citas en total';

  @override
  String repeatLess(String what) {
    return 'Menos: $what';
  }

  @override
  String repeatMore(String what) {
    return 'Más: $what';
  }

  @override
  String repeatUntil(int weeks, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Cada $weeks semanas',
      one: 'Cada semana',
    );
    return '$_temp0, a la misma hora, hasta el $day.';
  }

  @override
  String repeatSubmit(int count) {
    return 'Reservar $count citas';
  }

  @override
  String seriesAllBooked(int count) {
    return 'Reservadas las $count citas';
  }

  @override
  String seriesSomeBooked(int booked, int count) {
    return 'Reservadas $booked de $count citas';
  }

  @override
  String seriesMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count no cabían. Resérvalas aparte, otro día o a otra hora.',
      one: 'Una no cabía. Resérvala aparte, otro día o a otra hora.',
    );
    return '$_temp0';
  }

  @override
  String seriesWhen(String day, String time) {
    return '$day · $time';
  }

  @override
  String get seriesBooked => 'Reservada';

  @override
  String get seriesNotBooked => 'No reservada';

  @override
  String get seriesNoRoom => 'Esa hora no está libre';

  @override
  String get seriesDone => 'Listo';

  @override
  String freeSlotTitle(String time) {
    return 'Libre a las $time';
  }

  @override
  String get freeSlotBook => 'Reservar una cita aquí';

  @override
  String get freeSlotBlock => 'Bloquear este rato';

  @override
  String bookingWantedMissed(String time) {
    return 'A las $time la cita no cabe. Elige otra hora.';
  }

  @override
  String bookingPreferredCannot(String name) {
    return '$name no hace este servicio. Elige con quién.';
  }

  @override
  String get blockNewTitle => 'Bloquear la agenda';

  @override
  String get blockFrom => 'Desde';

  @override
  String get blockTo => 'Hasta';

  @override
  String blockEarlier(String what) {
    return 'Antes: $what';
  }

  @override
  String blockLater(String what) {
    return 'Después: $what';
  }

  @override
  String get blockReason => 'Motivo';

  @override
  String get blockReasonHint => 'Reunión, formación, descanso…';

  @override
  String blockClashes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Tiene $count citas en ese rato. Siguen en pie: muévelas si hace falta.',
      one: 'Tiene 1 cita en ese rato. Sigue en pie: muévela si hace falta.',
    );
    return '$_temp0';
  }

  @override
  String get blockAdd => 'Bloquear';

  @override
  String get blockRemove => 'Quitar el bloqueo';

  @override
  String get blockClose => 'Cerrar';

  @override
  String get blockGone =>
      'Ese bloqueo ya no está: lo han quitado desde otra tablet.';

  @override
  String detailDepositUntil(String day, String time) {
    return 'Se le guarda el hueco hasta el $day, a las $time.';
  }

  @override
  String detailDepositExpired(String day, String time) {
    return 'El plazo venció el $day, a las $time. El hueco sigue guardado hasta que se cancele la cita.';
  }

  @override
  String get detailDepositExtend => 'Dar un día más';

  @override
  String get detailDepositOverdue => 'Plazo vencido';

  @override
  String faultOn(String what, String day) {
    return '$what · $day';
  }

  @override
  String get faultNoShow => 'No se presentó';

  @override
  String get faultLate => 'Canceló tarde';

  @override
  String get faultJustified => 'Justificada';

  @override
  String get faultJustify => 'Justificar';

  @override
  String get faultReason => 'Motivo';

  @override
  String get faultReasonHint =>
      'Sigue en su historial, pero deja de contar para pedirle adelanto.';

  @override
  String get faultJustifySubmit => 'Justificar la falta';

  @override
  String get faultJustifyError => 'No se ha podido justificar la falta.';

  @override
  String faultShowAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver $count más antiguas',
      one: 'Ver 1 más antigua',
    );
    return '$_temp0';
  }

  @override
  String get authChange => 'Cambiar';

  @override
  String get authChangeAbout =>
      'Apunta lo que dice ahora. Queda con la fecha de hoy, y lo anterior se conserva.';

  @override
  String get authSetYes => 'Apuntar que sí';

  @override
  String get authSetNo => 'Apuntar que no';

  @override
  String get authChangeError => 'No se ha podido apuntar la respuesta.';

  @override
  String get authTextMissing =>
      'El centro no tiene publicado el texto de esa autorización. Publícalo en Ajustes › Documentos.';

  @override
  String get authGuardianRequired =>
      'Es menor de edad: hace falta el nombre y el documento de su madre, padre o tutor.';

  @override
  String get authGuardianLead =>
      'Es menor de edad: apunta quién lo responde con ella.';

  @override
  String get authGuardianName => 'Su madre, padre o tutor';

  @override
  String get authGuardianDocument => 'Su documento';

  @override
  String get authNotAsked => 'No se pide';

  @override
  String get saleExtraAdd => 'Añadir un servicio que se le hizo';

  @override
  String get saleExtraTitle => 'UN SERVICIO QUE SE LE HIZO';

  @override
  String get saleExtraAbout =>
      'Algo que no estaba reservado y se hizo en la sesión. Queda también en la agenda, ya terminado.';

  @override
  String get saleExtraVariant => '¿Cuál?';

  @override
  String get saleExtraWho => '¿Quién lo hizo?';

  @override
  String get saleExtraNobody => 'Nadie del equipo hace este servicio.';

  @override
  String get saleExtraLoadError => 'No se han podido cargar los servicios.';

  @override
  String get saleExtraError =>
      'No se ha podido añadir el servicio. Uno con consentimiento hay que reservarlo y firmarlo antes de hacerlo.';

  @override
  String get saleClientCard => 'CLIENTA';

  @override
  String get saleClientWalkIn => 'De paso';

  @override
  String get saleClientWalkInHint =>
      'Ponla a nombre de alguien para que cuente en su historial.';

  @override
  String get saleClientAssign => 'Elegir clienta';

  @override
  String get saleClientChange => 'Cambiar';

  @override
  String get saleClientRemove => 'Quitar';

  @override
  String get saleClientCancel => 'Cancelar';

  @override
  String get saleClientTitle => '¿DE QUIÉN ES?';

  @override
  String get saleClientSearch => 'Nombre, teléfono o documento';

  @override
  String get saleClientNone => 'Nadie con esos datos.';

  @override
  String get saleClientSearchError => 'No se ha podido buscar.';

  @override
  String get saleClientError =>
      'No se ha podido cambiar de quién es la venta. Inténtalo de nuevo.';

  @override
  String get settingsGroupReports => 'CÓMO VA EL CENTRO';

  @override
  String get settingsReports => 'Informes';

  @override
  String get settingsAccesses => 'Accesos a fichas clínicas';

  @override
  String get settingsActivity => 'Registro de actividad';

  @override
  String get activityCard => 'QUIÉN CAMBIÓ QUÉ';

  @override
  String get activityAbout =>
      'Lo que se cambia en el centro queda apuntado solo: quién lo hizo y cuándo. No se puede borrar ni corregir.';

  @override
  String get activityEmpty => 'Todavía no hay nada apuntado.';

  @override
  String get activityPeriodAll => 'Todo';

  @override
  String get activityPeriodToday => 'Hoy';

  @override
  String get activityPeriodWeek => 'Últimos 7 días';

  @override
  String get activityPeriodMonth => 'Últimos 30 días';

  @override
  String get activityMore => 'Ver anteriores';

  @override
  String get activityByPlatform => 'El equipo de la plataforma';

  @override
  String get activityBySystem => 'Automático';

  @override
  String get activityByFormer => 'Alguien que ya no está en el equipo';

  @override
  String activityOther(String code) {
    return 'Otro cambio ($code)';
  }

  @override
  String get activityAdministratorInvitationReissued =>
      'Invitación de administración reenviada';

  @override
  String get activityAdministratorLoginEmailChanged =>
      'Cambio del correo de acceso de administración';

  @override
  String get activityAttendanceIncidentJustified => 'Falta justificada';

  @override
  String get activityBookingRulesChanged =>
      'Cambio en las reglas de citas y reservas';

  @override
  String get activityBranchClosureAdded => 'Cierre añadido al horario';

  @override
  String get activityBranchClosureRemoved => 'Cierre quitado del horario';

  @override
  String get activityBranchHolidayDecided => 'Decisión sobre un feriado';

  @override
  String get activityBranchOpeningHoursChanged =>
      'Cambio del horario de apertura';

  @override
  String get activityBranchSpecialDayRemoved =>
      'Día con horario propio quitado';

  @override
  String get activityBranchSpecialDaySaved => 'Día con horario propio guardado';

  @override
  String get activityBranchUpdated => 'Cambio en los datos de la sede';

  @override
  String get activityCashRulesChanged => 'Cambio en las reglas de caja';

  @override
  String get activityCashSessionClosed => 'Cierre de caja';

  @override
  String get activityCategoryCreated => 'Categoría del catálogo creada';

  @override
  String get activityCategoryUpdated => 'Categoría del catálogo cambiada';

  @override
  String get activityCenterBusinessDataChanged =>
      'Cambio en los datos del negocio';

  @override
  String get activityCenterCreated => 'Alta del centro';

  @override
  String get activityCenterModulesChanged => 'Cambio en los módulos del centro';

  @override
  String get activityCenterModulesProposed =>
      'Módulos encendidos por el tipo de centro';

  @override
  String get activityCenterStatusChanged => 'Cambio del estado del centro';

  @override
  String get activityCenterUpdated => 'Cambio en los datos del centro';

  @override
  String get activityClientsImported => 'Importación de fichas';

  @override
  String get activityClientsMerged => 'Fusión de dos fichas';

  @override
  String get activityClientAnonymized => 'Ficha suprimida';

  @override
  String get activityClientAuthorizationRecorded =>
      'Autorización de una ficha cambiada';

  @override
  String get activityClientCreditRefunded => 'Saldo a favor devuelto';

  @override
  String get activityClientRectified => 'Datos de una ficha rectificados';

  @override
  String get activityClientRegistered => 'Alta de una ficha';

  @override
  String get activityClientTagCreated => 'Etiqueta creada';

  @override
  String get activityClientTagUpdated => 'Etiqueta cambiada';

  @override
  String get activityClinicalPermissionGranted => 'Permiso clínico concedido';

  @override
  String get activityClinicalPermissionRevoked => 'Permiso clínico retirado';

  @override
  String get activityClinicalRulesChanged => 'Cambio en las reglas clínicas';

  @override
  String get activityDataExportDownloaded => 'Copia de los datos descargada';

  @override
  String get activityDataExportRequested => 'Copia de los datos pedida';

  @override
  String get activityDepositResolved =>
      'Adelanto de una cita que no se hizo, decidido';

  @override
  String get activityDeviceLinked => 'Dispositivo vinculado';

  @override
  String get activityDeviceUnlinked => 'Dispositivo desvinculado';

  @override
  String get activityEmployeeBlocked => 'Rato bloqueado en la agenda';

  @override
  String get activityEmployeeUnblocked => 'Bloqueo de la agenda quitado';

  @override
  String get activityEmployeeCreated => 'Alta en el equipo';

  @override
  String get activityEmployeeUpdated => 'Cambio en una ficha del equipo';

  @override
  String get activityEmployeeLevelCreated => 'Nivel del equipo creado';

  @override
  String get activityEmployeeLevelUpdated => 'Nivel del equipo cambiado';

  @override
  String get activityMessageTemplateChanged => 'Texto de un mensaje cambiado';

  @override
  String get activityMessageTemplateReset =>
      'Texto de un mensaje devuelto al propuesto';

  @override
  String get activityPaymentMethodsOrdered => 'Métodos de pago reordenados';

  @override
  String get activityPaymentMethodChanged =>
      'Método de pago aceptado o retirado';

  @override
  String get activityPaymentMethodFeeChanged =>
      'Comisión de un método de pago cambiada';

  @override
  String get activityPinChanged => 'Cambio de PIN';

  @override
  String get activityPinLocked => 'PIN bloqueado por intentos fallidos';

  @override
  String get activityPinReset => 'PIN restablecido';

  @override
  String get activityProductCreated => 'Producto creado';

  @override
  String get activityProductUpdated => 'Producto cambiado';

  @override
  String get activityResourceBlocked =>
      'Bloqueo puesto a un espacio o una máquina';

  @override
  String get activityResourceUnblocked =>
      'Bloqueo quitado a un espacio o una máquina';

  @override
  String get activitySaleClientAssigned => 'Venta asignada a una ficha';

  @override
  String get activitySaleDiscountApproved => 'Descuento aprobado';

  @override
  String get activitySalePartiallyRefunded =>
      'Devolución de parte de una venta';

  @override
  String get activitySaleVoided => 'Venta anulada';

  @override
  String get activityScheduleExceptionAdded =>
      'Ausencia o cambio de turno añadido';

  @override
  String get activityScheduleExceptionRemoved =>
      'Ausencia o cambio de turno quitado';

  @override
  String get activitySchedulePatternAssigned => 'Horario de trabajo asignado';

  @override
  String get activityServiceCreated => 'Servicio creado';

  @override
  String get activityServiceUpdated => 'Servicio cambiado';

  @override
  String get activityProfessionalServicesSet =>
      'Servicios de alguien del equipo cambiados';

  @override
  String get activitySessionNoteTemplateCreated => 'Plantilla de notas creada';

  @override
  String get activitySessionNoteTemplateUpdated =>
      'Plantilla de notas cambiada';

  @override
  String get activityShiftTemplateCreated => 'Turno creado';

  @override
  String get activityShiftTemplateUpdated => 'Turno cambiado';

  @override
  String get activityStepSkipped => 'Paso de una cita omitido';

  @override
  String get activityTemplateBaseAdopted => 'Texto base adoptado';

  @override
  String get activityTemplateCreated => 'Documento creado';

  @override
  String get activityTemplatePublished => 'Versión de un documento publicada';

  @override
  String get activityTemplateUpdated => 'Documento cambiado';

  @override
  String get activityTicketPrinterChanged =>
      'Cambio en la impresora de tickets';

  @override
  String get reportSales => 'Ventas';

  @override
  String get reportProfessionals => 'Profesionales';

  @override
  String get reportAgenda => 'Agenda';

  @override
  String get reportCompliance => 'Cumplimiento';

  @override
  String get reportCash => 'Caja';

  @override
  String get reportSpanDay => 'Día';

  @override
  String get reportSpanWeek => 'Semana';

  @override
  String get reportSpanMonth => 'Mes';

  @override
  String get reportSpanRange => 'Fechas';

  @override
  String get reportToday => 'Hoy';

  @override
  String get reportYesterday => 'Ayer';

  @override
  String get reportWeek => 'Esta semana';

  @override
  String get reportLastWeek => 'La semana pasada';

  @override
  String get reportMonth => 'Este mes';

  @override
  String get reportLastMonth => 'El mes pasado';

  @override
  String get reportEarlier => 'El periodo anterior';

  @override
  String get reportLater => 'El periodo siguiente';

  @override
  String reportVersus(String previous) {
    return 'comparado con $previous';
  }

  @override
  String reportUp(String value) {
    return 'Sube un $value %';
  }

  @override
  String reportDown(String value) {
    return 'Baja un $value %';
  }

  @override
  String get reportDetails => 'MÁS CIFRAS';

  @override
  String get reportNow => 'Ahora';

  @override
  String get reportBefore => 'Antes';

  @override
  String get reportQuiet => 'Nada más que contar de este periodo.';

  @override
  String reportPrevious(String value) {
    return 'Antes: $value';
  }

  @override
  String reportPercent(String value) {
    return '$value %';
  }

  @override
  String reportHours(String value) {
    return '$value h';
  }

  @override
  String get reportTableEmpty => 'Nada en este periodo.';

  @override
  String reportShowAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver $count filas más',
      one: 'Ver 1 fila más',
    );
    return '$_temp0';
  }

  @override
  String get reportSave => 'Guardar en Excel';

  @override
  String get reportSaved => 'Guardado.';

  @override
  String reportFileName(String block, String from, String to) {
    return 'informe-$block-$from-a-$to.xlsx';
  }

  @override
  String get reportLoadError => 'No se ha podido cargar el informe.';

  @override
  String get accessesCard => 'QUIÉN HA VISTO QUÉ';

  @override
  String get accessesAbout =>
      'Cada vez que alguien abre la ficha clínica de alguien, o un documento, una nota o una foto suya, queda apuntado aquí.';

  @override
  String get accessesEmpty => 'Todavía nadie ha abierto una ficha clínica.';

  @override
  String get accessesSomeone => 'Alguien del equipo';

  @override
  String accessesSaw(String what, String who) {
    return 'Vio $what de $who';
  }

  @override
  String get accessesRecord => 'la ficha clínica';

  @override
  String get accessesDocument => 'un documento firmado';

  @override
  String get accessesQuestionnaire => 'un cuestionario';

  @override
  String get accessesNote => 'una nota de sesión';

  @override
  String get accessesPhoto => 'una foto';

  @override
  String get accessesGone => 'una ficha suprimida';

  @override
  String get accessesMore => 'Ver más antiguos';

  @override
  String get offlineNotice =>
      'Sin conexión. La agenda se ve como estaba. Puedes marcar llegadas, e iniciar y finalizar servicios: se envían solos al volver la conexión. Lo demás tiene que esperar.';

  @override
  String offlineNoticePending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Sin conexión. Hay $count cosas apuntadas en la tablet: se envían solas al volver la conexión.',
      one: 'Sin conexión. Hay 1 cosa apuntada en la tablet: se envía sola al volver la conexión.',
    );
    return '$_temp0';
  }

  @override
  String offlineSending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Quedan $count cosas apuntadas sin conexión por enviar. Se envían solas.',
      one: 'Queda 1 cosa apuntada sin conexión por enviar. Se envía sola.',
    );
    return '$_temp0';
  }

  @override
  String offlineSynced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ha vuelto la conexión: se han enviado las $count cosas que se apuntaron sin ella.',
      one: 'Ha vuelto la conexión: se ha enviado lo que se apuntó sin ella.',
    );
    return '$_temp0';
  }

  @override
  String offlineSyncedSome(int applied, int rejected) {
    String _temp0 = intl.Intl.pluralLogic(
      applied,
      locale: localeName,
      other: 'Se han enviado $applied. ',
      one: 'Se ha enviado 1 cosa. ',
      zero: '',
    );
    String _temp1 = intl.Intl.pluralLogic(
      rejected,
      locale: localeName,
      other: '$rejected no se han podido aplicar:',
      one: '1 no se ha podido aplicar:',
    );
    return 'Ha vuelto la conexión. $_temp0$_temp1';
  }

  @override
  String offlineRejected(String what, String about, String why) {
    return '$what · $about: $why';
  }

  @override
  String get offlineArrived => 'La llegada';

  @override
  String get offlineStarted => 'El inicio';

  @override
  String get offlineFinished => 'El fin';

  @override
  String get offlineNoReason => 'el servidor no lo ha admitido';

  @override
  String get offlineDismiss => 'Entendido';

  @override
  String get alertsUnknown =>
      'Sin conexión no se puede saber si su ficha tiene alertas. Si las tiene, hay que tenerlas en cuenta antes de empezar.';

  @override
  String get alertsUnknownAck => 'Se ha tenido en cuenta';

  @override
  String get clientVisitsTitle => 'CITAS';

  @override
  String get clientVisitsUpcoming => 'POR DELANTE';

  @override
  String get clientVisitsNoUpcoming => 'Sin citas por delante';

  @override
  String get clientVisitsHistory => 'ANTERIORES';

  @override
  String get clientVisitsMore => 'Ver más';

  @override
  String clientVisitService(String service, String professional) {
    return '$service · $professional';
  }

  @override
  String clientVisitNotPerformed(String service) {
    return '$service (no realizado)';
  }

  @override
  String get clientVisitAwaitingDeposit => 'Falta el adelanto';

  @override
  String get clientVisitInCenter => 'Llegó';

  @override
  String get clientVisitCancelled => 'Cancelada';

  @override
  String get clientVisitCancelledByCenter => 'Cancelada por el centro';

  @override
  String get clientVisitNoShow => 'No se presentó';

  @override
  String get clientVisitNothingDone => 'No realizada';

  @override
  String get clientVisitUnclosed => 'Sin cerrar';

  @override
  String get myDayEmptyHintBooking =>
      'Si llega alguien sin cita, se le atiende desde aquí.';

  @override
  String get cashGlanceTitle => 'CAJA';

  @override
  String get cashGlanceClosed => 'Cerrada';

  @override
  String get cashGlanceNeedsOpening => 'Para cobrar hay que abrirla.';

  @override
  String get cashGlanceInCash => 'en efectivo';

  @override
  String cashGlanceOpenSince(String day) {
    return 'Abierta desde el $day';
  }

  @override
  String get cashGlanceStale =>
      'Se quedó abierta de otro día. Ciérrala y abre la de hoy.';

  @override
  String get cashGlanceDayOver => 'en efectivo. Todo atendido y cobrado.';

  @override
  String get cashGlanceError => 'No se ha podido consultar la caja.';

  @override
  String get teamCharging => 'Puede cobrar sus citas';

  @override
  String get teamChargingHint =>
      'Cobra lo que atiende. No abre ni cierra la caja, ni ve las ventas de las demás.';

  @override
  String get permissionCharging => 'Permiso de cobrar';

  @override
  String get activityChargingPermissionGranted => 'Permiso de cobrar concedido';

  @override
  String get activityChargingPermissionRevoked => 'Permiso de cobrar retirado';

  @override
  String scheduleAffectedFrom(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count citas ya reservadas de las dos semanas siguientes a ese día quedan fuera de su horario.',
      one: '1 cita ya reservada de las dos semanas siguientes a ese día queda fuera de su horario.',
    );
    return '$_temp0 No se cancelan solas: revísalas en la agenda.';
  }

  @override
  String get flowOfTheVisit => 'LO DE ANTES DE EMPEZAR';

  @override
  String get stepLeftUndone => 'No se hizo';

  @override
  String get documentDiscardDraft => 'Descartar los cambios';

  @override
  String get documentDiscardDraftHint =>
      'Hay cambios guardados que aún no se han publicado.';

  @override
  String get documentDiscardDraftAsk =>
      'Se pierden los cambios guardados. Lo que está en uso sigue como está.';

  @override
  String get activityTemplateDiscarded => 'Documento sin publicar descartado';

  @override
  String get activityTemplateDraftDiscarded =>
      'Cambios de un documento descartados';

  @override
  String saleSoldBy(String name) {
    return 'Lo vendió $name';
  }

  @override
  String get saleSellerAsk => '¿Quién lo vendió?';

  @override
  String get saleSellerNobody => 'Nadie en concreto';

  @override
  String get catalogTax => 'IMPUESTO';

  @override
  String myMomentLate(int minutes) {
    return '$minutes min tarde';
  }

  @override
  String myMomentOverrun(int minutes) {
    return 'Se alarga $minutes min';
  }

  @override
  String get activityEveryone => 'Todo el equipo';

  @override
  String get teamRosterCard => 'CUADRANTE';

  @override
  String get teamRosterPrevious => 'Semana anterior';

  @override
  String get teamRosterNext => 'Semana siguiente';

  @override
  String get teamRosterThisWeek => 'Esta semana';

  @override
  String get teamRosterNobody =>
      'Nadie atiende todavía. Cuando alguien tenga horario, saldrá aquí.';

  @override
  String teamHandoverCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tiene $count citas por venir.',
      one: 'Tiene 1 cita por venir.',
    );
    return '$_temp0';
  }

  @override
  String get teamHandoverAbout =>
      'Mientras las tenga no puede dejar de atender. Pásalas de una vez a otra persona: las que no quepan se quedan como están y te decimos cuáles son.';

  @override
  String get teamHandoverNobody =>
      'No hay nadie más que atienda a quien pasárselas: muévelas o cancélalas desde la agenda.';

  @override
  String get teamHandoverTo => 'PASARLAS A';

  @override
  String get teamHandoverDo => 'Pasar las citas';

  @override
  String teamHandoverMoved(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count citas pasadas a $name.',
      one: '1 cita pasada a $name.',
      zero: 'No se ha podido pasar ninguna cita a $name.',
    );
    return '$_temp0';
  }

  @override
  String teamHandoverLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Estas $count no han cabido y siguen como estaban. Muévelas desde la agenda:',
      one: 'Esta no ha cabido y sigue como estaba. Muévela desde la agenda:',
    );
    return '$_temp0';
  }

  @override
  String get catalogVariantNoPhases => 'Sin fases propias';

  @override
  String get catalogVariantOwnPhases => 'Con fases propias';

  @override
  String get catalogVariantByLevel =>
      'SU PRECIO SEGÚN EL NIVEL (EN BLANCO, EL DE LA VARIANTE)';

  @override
  String activityAbout2(String what, String subject) {
    return '$what: $subject';
  }
}
