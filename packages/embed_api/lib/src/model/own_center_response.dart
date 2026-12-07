//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/ticket_printer_setup.dart';
import 'package:embed_api/src/model/own_center_status.dart';
import 'package:embed_api/src/model/own_center_module.dart';
import 'package:embed_api/src/model/client_term_option.dart';
import 'package:json_annotation/json_annotation.dart';

part 'own_center_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OwnCenterResponse {
  /// Returns a new [OwnCenterResponse] instance.
  OwnCenterResponse({

    required  this.id,

    required  this.tradeName,

    required  this.countryCode,

    required  this.locale,

    required  this.currency,

    required  this.status,

     this.trialEndsOn,

    required  this.enabledModules,

    required  this.sessionLockMinutes,

    required  this.lockOnScreenOff,

    required  this.phonePrefix,

    required  this.clientTerm,

     this.ticketPrinter,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'tradeName',
    required: true,
    includeIfNull: false,
  )


  final String tradeName;



  @JsonKey(
    
    name: r'countryCode',
    required: true,
    includeIfNull: false,
  )


  final String countryCode;



      /// Idioma y region con los que la app muestra textos, fechas y numeros
  @JsonKey(
    
    name: r'locale',
    required: true,
    includeIfNull: false,
  )


  final String locale;



      /// Moneda ISO 4217
  @JsonKey(
    
    name: r'currency',
    required: true,
    includeIfNull: false,
  )


  final String currency;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final OwnCenterStatus status;



  @JsonKey(
    
    name: r'trialEndsOn',
    required: false,
    includeIfNull: false,
  )


  final String? trialEndsOn;



      /// Solo los modulos en vigor: los que la plataforma ha encendido, menos el que necesita a otro apagado (las fotos clinicas, sin la ficha clinica). Vuelve solo al encender ese otro. 
  @JsonKey(
    
    name: r'enabledModules',
    required: true,
    includeIfNull: false,
  )


  final List<OwnCenterModule> enabledModules;



      /// Minutos sin uso tras los que la sesion vuelve a la pantalla de bloqueo
  @JsonKey(
    
    name: r'sessionLockMinutes',
    required: true,
    includeIfNull: false,
  )


  final int sessionLockMinutes;



      /// Ademas, la sesion vuelve a la pantalla de bloqueo en cuanto la tablet apaga la pantalla, sin esperar a esos minutos 
  @JsonKey(
    
    name: r'lockOnScreenOff',
    required: true,
    includeIfNull: false,
  )


  final bool lockOnScreenOff;



      /// Prefijo telefonico internacional del pais del centro, con su signo. La app se lo pone a los telefonos que se escriben sin el; el servidor los guarda siempre con prefijo. 
  @JsonKey(
    
    name: r'phonePrefix',
    required: true,
    includeIfNull: false,
  )


  final String phonePrefix;



      /// Como llama el centro a quien atiende. De el salen los textos de la app.
  @JsonKey(
    
    name: r'clientTerm',
    required: true,
    includeIfNull: false,
  )


  final ClientTermOption clientTerm;



      /// La impresora de tickets del centro. Sin ella, la app no ofrece imprimir: el ticket se ve, o se envia por email o por WhatsApp. 
  @JsonKey(
    
    name: r'ticketPrinter',
    required: false,
    includeIfNull: false,
  )


  final TicketPrinterSetup? ticketPrinter;





    @override
    bool operator ==(Object other) => identical(this, other) || other is OwnCenterResponse &&
      other.id == id &&
      other.tradeName == tradeName &&
      other.countryCode == countryCode &&
      other.locale == locale &&
      other.currency == currency &&
      other.status == status &&
      other.trialEndsOn == trialEndsOn &&
      other.enabledModules == enabledModules &&
      other.sessionLockMinutes == sessionLockMinutes &&
      other.lockOnScreenOff == lockOnScreenOff &&
      other.phonePrefix == phonePrefix &&
      other.clientTerm == clientTerm &&
      other.ticketPrinter == ticketPrinter;

    @override
    int get hashCode =>
        id.hashCode +
        tradeName.hashCode +
        countryCode.hashCode +
        locale.hashCode +
        currency.hashCode +
        status.hashCode +
        trialEndsOn.hashCode +
        enabledModules.hashCode +
        sessionLockMinutes.hashCode +
        lockOnScreenOff.hashCode +
        phonePrefix.hashCode +
        clientTerm.hashCode +
        ticketPrinter.hashCode;

  factory OwnCenterResponse.fromJson(Map<String, dynamic> json) => _$OwnCenterResponseFromJson(json);

  Map<String, dynamic> toJson() => _$OwnCenterResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

