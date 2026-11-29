//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/late_cancellation_policy.dart';
import 'package:json_annotation/json_annotation.dart';

part 'cash_rules.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CashRules {
  /// Returns a new [CashRules] instance.
  CashRules({

    required  this.discountLimitPercent,

    required  this.lateCancellationPolicy,

     this.creditExpiryMonths,
  });

      /// Descuento maximo que recepcion aplica sola, en porcentaje del importe. Por encima lo aprueba un administrador con su PIN. 
          // minimum: 0
          // maximum: 100
  @JsonKey(
    
    name: r'discountLimitPercent',
    required: true,
    includeIfNull: false,
  )


  final num discountLimitPercent;



  @JsonKey(
    
    name: r'lateCancellationPolicy',
    required: true,
    includeIfNull: false,
  )


  final LateCancellationPolicy lateCancellationPolicy;



      /// Meses tras los que caduca el saldo a favor. Sin el, no caduca.
          // minimum: 1
          // maximum: 120
  @JsonKey(
    
    name: r'creditExpiryMonths',
    required: false,
    includeIfNull: false,
  )


  final int? creditExpiryMonths;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CashRules &&
      other.discountLimitPercent == discountLimitPercent &&
      other.lateCancellationPolicy == lateCancellationPolicy &&
      other.creditExpiryMonths == creditExpiryMonths;

    @override
    int get hashCode =>
        discountLimitPercent.hashCode +
        lateCancellationPolicy.hashCode +
        creditExpiryMonths.hashCode;

  factory CashRules.fromJson(Map<String, dynamic> json) => _$CashRulesFromJson(json);

  Map<String, dynamic> toJson() => _$CashRulesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

