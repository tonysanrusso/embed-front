//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'cash_breakdown.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CashBreakdown {
  /// Returns a new [CashBreakdown] instance.
  CashBreakdown({

    required  this.openingFloat,

    required  this.charged,

    required  this.refunded,

    required  this.movedIn,

    required  this.movedOut,
  });

      /// El fondo con el que se abrio
  @JsonKey(
    
    name: r'openingFloat',
    required: true,
    includeIfNull: false,
  )


  final num openingFloat;



      /// Lo cobrado en efectivo
  @JsonKey(
    
    name: r'charged',
    required: true,
    includeIfNull: false,
  )


  final num charged;



      /// Lo devuelto en efectivo
  @JsonKey(
    
    name: r'refunded',
    required: true,
    includeIfNull: false,
  )


  final num refunded;



      /// Las entradas de efectivo que no son ventas
  @JsonKey(
    
    name: r'movedIn',
    required: true,
    includeIfNull: false,
  )


  final num movedIn;



      /// Las salidas de efectivo que no son devoluciones
  @JsonKey(
    
    name: r'movedOut',
    required: true,
    includeIfNull: false,
  )


  final num movedOut;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CashBreakdown &&
      other.openingFloat == openingFloat &&
      other.charged == charged &&
      other.refunded == refunded &&
      other.movedIn == movedIn &&
      other.movedOut == movedOut;

    @override
    int get hashCode =>
        openingFloat.hashCode +
        charged.hashCode +
        refunded.hashCode +
        movedIn.hashCode +
        movedOut.hashCode;

  factory CashBreakdown.fromJson(Map<String, dynamic> json) => _$CashBreakdownFromJson(json);

  Map<String, dynamic> toJson() => _$CashBreakdownToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

