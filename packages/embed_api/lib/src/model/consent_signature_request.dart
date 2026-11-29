//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/guardian_signature.dart';
import 'package:json_annotation/json_annotation.dart';

part 'consent_signature_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConsentSignatureRequest {
  /// Returns a new [ConsentSignatureRequest] instance.
  ConsentSignatureRequest({

    required  this.signature,

     this.guardian,
  });

      /// Firma de la clienta hecha con el lapiz, en PNG o JPEG
  @JsonKey(
    
    name: r'signature',
    required: true,
    includeIfNull: false,
  )


  final String signature;



  @JsonKey(
    
    name: r'guardian',
    required: false,
    includeIfNull: false,
  )


  final GuardianSignature? guardian;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ConsentSignatureRequest &&
      other.signature == signature &&
      other.guardian == guardian;

    @override
    int get hashCode =>
        signature.hashCode +
        guardian.hashCode;

  factory ConsentSignatureRequest.fromJson(Map<String, dynamic> json) => _$ConsentSignatureRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ConsentSignatureRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

