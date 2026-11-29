//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/cash_method_total.dart';
import 'package:embed_api/src/model/cash_movement_response.dart';
import 'package:json_annotation/json_annotation.dart';

part 'cash_session_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CashSessionResponse {
  /// Returns a new [CashSessionResponse] instance.
  CashSessionResponse({

    required  this.id,

    required  this.open,

    required  this.currency,

    required  this.openedBy,

    required  this.openedAt,

    required  this.openingFloat,

     this.closedBy,

     this.closedAt,

    required  this.expectedCash,

     this.countedCash,

     this.difference,

     this.closingNotes,

    required  this.byMethod,

    required  this.movements,

    required  this.sales,

    required  this.pendingDocuments,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'open',
    required: true,
    includeIfNull: false,
  )


  final bool open;



  @JsonKey(
    
    name: r'currency',
    required: true,
    includeIfNull: false,
  )


  final String currency;



      /// Responsable de la sesion
  @JsonKey(
    
    name: r'openedBy',
    required: true,
    includeIfNull: false,
  )


  final String openedBy;



  @JsonKey(
    
    name: r'openedAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime openedAt;



  @JsonKey(
    
    name: r'openingFloat',
    required: true,
    includeIfNull: false,
  )


  final num openingFloat;



  @JsonKey(
    
    name: r'closedBy',
    required: false,
    includeIfNull: false,
  )


  final String? closedBy;



  @JsonKey(
    
    name: r'closedAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? closedAt;



      /// Efectivo que deberia haber en el cajon: el fondo, mas lo cobrado en efectivo y las entradas, menos lo devuelto en efectivo y las salidas. 
  @JsonKey(
    
    name: r'expectedCash',
    required: true,
    includeIfNull: false,
  )


  final num expectedCash;



  @JsonKey(
    
    name: r'countedCash',
    required: false,
    includeIfNull: false,
  )


  final num? countedCash;



      /// Lo contado menos lo esperado. Negativo - falta dinero.
  @JsonKey(
    
    name: r'difference',
    required: false,
    includeIfNull: false,
  )


  final num? difference;



  @JsonKey(
    
    name: r'closingNotes',
    required: false,
    includeIfNull: false,
  )


  final String? closingNotes;



      /// Resumen por metodo de pago
  @JsonKey(
    
    name: r'byMethod',
    required: true,
    includeIfNull: false,
  )


  final List<CashMethodTotal> byMethod;



      /// Entradas y salidas de efectivo que no son ventas
  @JsonKey(
    
    name: r'movements',
    required: true,
    includeIfNull: false,
  )


  final List<CashMovementResponse> movements;



      /// Ventas cobradas en la sesion
  @JsonKey(
    
    name: r'sales',
    required: true,
    includeIfNull: false,
  )


  final int sales;



      /// Ventas de la sesion cuyo comprobante aun no tiene numero
  @JsonKey(
    
    name: r'pendingDocuments',
    required: true,
    includeIfNull: false,
  )


  final int pendingDocuments;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CashSessionResponse &&
      other.id == id &&
      other.open == open &&
      other.currency == currency &&
      other.openedBy == openedBy &&
      other.openedAt == openedAt &&
      other.openingFloat == openingFloat &&
      other.closedBy == closedBy &&
      other.closedAt == closedAt &&
      other.expectedCash == expectedCash &&
      other.countedCash == countedCash &&
      other.difference == difference &&
      other.closingNotes == closingNotes &&
      other.byMethod == byMethod &&
      other.movements == movements &&
      other.sales == sales &&
      other.pendingDocuments == pendingDocuments;

    @override
    int get hashCode =>
        id.hashCode +
        open.hashCode +
        currency.hashCode +
        openedBy.hashCode +
        openedAt.hashCode +
        openingFloat.hashCode +
        closedBy.hashCode +
        closedAt.hashCode +
        expectedCash.hashCode +
        countedCash.hashCode +
        difference.hashCode +
        closingNotes.hashCode +
        byMethod.hashCode +
        movements.hashCode +
        sales.hashCode +
        pendingDocuments.hashCode;

  factory CashSessionResponse.fromJson(Map<String, dynamic> json) => _$CashSessionResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CashSessionResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

