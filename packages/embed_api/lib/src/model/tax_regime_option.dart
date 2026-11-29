//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'tax_regime_option.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TaxRegimeOption {
  /// Returns a new [TaxRegimeOption] instance.
  TaxRegimeOption({

    required  this.code,

    required  this.name,
  });

  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  )


  final String code;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TaxRegimeOption &&
      other.code == code &&
      other.name == name;

    @override
    int get hashCode =>
        code.hashCode +
        name.hashCode;

  factory TaxRegimeOption.fromJson(Map<String, dynamic> json) => _$TaxRegimeOptionFromJson(json);

  Map<String, dynamic> toJson() => _$TaxRegimeOptionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

