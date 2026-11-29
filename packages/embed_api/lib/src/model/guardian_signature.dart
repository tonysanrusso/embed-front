//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'guardian_signature.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GuardianSignature {
  /// Returns a new [GuardianSignature] instance.
  GuardianSignature({

    required  this.name,

    required  this.document,

     this.signature,
  });

  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'document',
    required: true,
    includeIfNull: false,
  )


  final String document;



      /// Su firma en la tablet. No hace falta si el documento se firmo en papel.
  @JsonKey(
    
    name: r'signature',
    required: false,
    includeIfNull: false,
  )


  final String? signature;





    @override
    bool operator ==(Object other) => identical(this, other) || other is GuardianSignature &&
      other.name == name &&
      other.document == document &&
      other.signature == signature;

    @override
    int get hashCode =>
        name.hashCode +
        document.hashCode +
        signature.hashCode;

  factory GuardianSignature.fromJson(Map<String, dynamic> json) => _$GuardianSignatureFromJson(json);

  Map<String, dynamic> toJson() => _$GuardianSignatureToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

