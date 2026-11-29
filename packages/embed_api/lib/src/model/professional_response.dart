//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'professional_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProfessionalResponse {
  /// Returns a new [ProfessionalResponse] instance.
  ProfessionalResponse({

    required  this.id,

    required  this.fullName,

     this.color,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'fullName',
    required: true,
    includeIfNull: false,
  )


  final String fullName;



      /// Color con el que aparece en la agenda, si el centro se lo ha puesto
  @JsonKey(
    
    name: r'color',
    required: false,
    includeIfNull: false,
  )


  final String? color;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProfessionalResponse &&
      other.id == id &&
      other.fullName == fullName &&
      other.color == color;

    @override
    int get hashCode =>
        id.hashCode +
        fullName.hashCode +
        color.hashCode;

  factory ProfessionalResponse.fromJson(Map<String, dynamic> json) => _$ProfessionalResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ProfessionalResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

