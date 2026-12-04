//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/sale_kind.dart';
import 'package:json_annotation/json_annotation.dart';

part 'cash_sale_entry.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CashSaleEntry {
  /// Returns a new [CashSaleEntry] instance.
  CashSaleEntry({

    required  this.id,

    required  this.number,

    required  this.items,

     this.appointmentStartsAt,

    required  this.walkIn,

    required  this.paymentMethods,

    required  this.soldByName,

     this.documentName,

     this.documentNumber,

    required  this.kind,

    required  this.voided,

    required  this.soldAt,

     this.clientName,

    required  this.currency,

    required  this.total,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



      /// Numero de ticket, correlativo en el centro
  @JsonKey(
    
    name: r'number',
    required: true,
    includeIfNull: false,
  )


  final int number;



      /// Lo que se vendio, en el orden de la venta
  @JsonKey(
    
    name: r'items',
    required: true,
    includeIfNull: false,
  )


  final List<String> items;



      /// Cuando es la cita que se cobra, o la del adelanto. Falta en una venta rapida.
  @JsonKey(
    
    name: r'appointmentStartsAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? appointmentStartsAt;



      /// La cita es una atencion sin cita
  @JsonKey(
    
    name: r'walkIn',
    required: true,
    includeIfNull: false,
  )


  final bool walkIn;



      /// Con que se pago, sin repetir y en el orden en que se cobro
  @JsonKey(
    
    name: r'paymentMethods',
    required: true,
    includeIfNull: false,
  )


  final List<String> paymentMethods;



      /// Quien la cobro
  @JsonKey(
    
    name: r'soldByName',
    required: true,
    includeIfNull: false,
  )


  final String soldByName;



      /// El comprobante que se pidio al cobrarla, por su nombre. Falta si no tiene.
  @JsonKey(
    
    name: r'documentName',
    required: false,
    includeIfNull: false,
  )


  final String? documentName;



      /// Su serie y su numero. Falta mientras el centro no lo anota.
  @JsonKey(
    
    name: r'documentNumber',
    required: false,
    includeIfNull: false,
  )


  final String? documentNumber;



  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  )


  final SaleKind kind;



      /// Se cobro y despues se anulo
  @JsonKey(
    
    name: r'voided',
    required: true,
    includeIfNull: false,
  )


  final bool voided;



  @JsonKey(
    
    name: r'soldAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime soldAt;



      /// Falta en una venta de paso, sin ficha
  @JsonKey(
    
    name: r'clientName',
    required: false,
    includeIfNull: false,
  )


  final String? clientName;



  @JsonKey(
    
    name: r'currency',
    required: true,
    includeIfNull: false,
  )


  final String currency;



  @JsonKey(
    
    name: r'total',
    required: true,
    includeIfNull: false,
  )


  final num total;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CashSaleEntry &&
      other.id == id &&
      other.number == number &&
      other.items == items &&
      other.appointmentStartsAt == appointmentStartsAt &&
      other.walkIn == walkIn &&
      other.paymentMethods == paymentMethods &&
      other.soldByName == soldByName &&
      other.documentName == documentName &&
      other.documentNumber == documentNumber &&
      other.kind == kind &&
      other.voided == voided &&
      other.soldAt == soldAt &&
      other.clientName == clientName &&
      other.currency == currency &&
      other.total == total;

    @override
    int get hashCode =>
        id.hashCode +
        number.hashCode +
        items.hashCode +
        appointmentStartsAt.hashCode +
        walkIn.hashCode +
        paymentMethods.hashCode +
        soldByName.hashCode +
        documentName.hashCode +
        documentNumber.hashCode +
        kind.hashCode +
        voided.hashCode +
        soldAt.hashCode +
        clientName.hashCode +
        currency.hashCode +
        total.hashCode;

  factory CashSaleEntry.fromJson(Map<String, dynamic> json) => _$CashSaleEntryFromJson(json);

  Map<String, dynamic> toJson() => _$CashSaleEntryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

