//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'center_type_option.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CenterTypeOption {
  /// Returns a new [CenterTypeOption] instance.
  CenterTypeOption({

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
    bool operator ==(Object other) => identical(this, other) || other is CenterTypeOption &&
      other.code == code &&
      other.name == name;

    @override
    int get hashCode =>
        code.hashCode +
        name.hashCode;

  factory CenterTypeOption.fromJson(Map<String, dynamic> json) => _$CenterTypeOptionFromJson(json);

  Map<String, dynamic> toJson() => _$CenterTypeOptionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

