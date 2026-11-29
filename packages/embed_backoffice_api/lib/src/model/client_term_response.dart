//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'client_term_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClientTermResponse {
  /// Returns a new [ClientTermResponse] instance.
  ClientTermResponse({

    required  this.code,

    required  this.singular,

    required  this.plural,

    required  this.feminine,

    required  this.sortOrder,

    required  this.active,
  });

  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  )


  final String code;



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



      /// Genero gramatical del termino, para concordar. El masculino hace de generico.
  @JsonKey(
    
    name: r'feminine',
    required: true,
    includeIfNull: false,
  )


  final bool feminine;



  @JsonKey(
    
    name: r'sortOrder',
    required: true,
    includeIfNull: false,
  )


  final int sortOrder;



      /// En uso, se ofrece a los centros. Retirarlo no cambia a los que ya lo tienen.
  @JsonKey(
    
    name: r'active',
    required: true,
    includeIfNull: false,
  )


  final bool active;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClientTermResponse &&
      other.code == code &&
      other.singular == singular &&
      other.plural == plural &&
      other.feminine == feminine &&
      other.sortOrder == sortOrder &&
      other.active == active;

    @override
    int get hashCode =>
        code.hashCode +
        singular.hashCode +
        plural.hashCode +
        feminine.hashCode +
        sortOrder.hashCode +
        active.hashCode;

  factory ClientTermResponse.fromJson(Map<String, dynamic> json) => _$ClientTermResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ClientTermResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

