//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'client_term_option.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClientTermOption {
  /// Returns a new [ClientTermOption] instance.
  ClientTermOption({

    required  this.code,

    required  this.singular,

    required  this.plural,

    required  this.feminine,
  });

  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  )


  final String code;



      /// En minusculas
  @JsonKey(
    
    name: r'singular',
    required: true,
    includeIfNull: false,
  )


  final String singular;



  @JsonKey(
    
    name: r'plural',
    required: true,
    includeIfNull: false,
  )


  final String plural;



      /// Genero gramatical del termino. El masculino hace de generico.
  @JsonKey(
    
    name: r'feminine',
    required: true,
    includeIfNull: false,
  )


  final bool feminine;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClientTermOption &&
      other.code == code &&
      other.singular == singular &&
      other.plural == plural &&
      other.feminine == feminine;

    @override
    int get hashCode =>
        code.hashCode +
        singular.hashCode +
        plural.hashCode +
        feminine.hashCode;

  factory ClientTermOption.fromJson(Map<String, dynamic> json) => _$ClientTermOptionFromJson(json);

  Map<String, dynamic> toJson() => _$ClientTermOptionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

