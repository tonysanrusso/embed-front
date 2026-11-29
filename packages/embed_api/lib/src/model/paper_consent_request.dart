//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/guardian_signature.dart';
import 'package:json_annotation/json_annotation.dart';

part 'paper_consent_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PaperConsentRequest {
  /// Returns a new [PaperConsentRequest] instance.
  PaperConsentRequest({

    required  this.photo,

     this.guardian,
  });

      /// Foto del documento firmado en papel, en PNG o JPEG
  @JsonKey(
    
    name: r'photo',
    required: true,
    includeIfNull: false,
  )


  final String photo;



  @JsonKey(
    
    name: r'guardian',
    required: false,
    includeIfNull: false,
  )


  final GuardianSignature? guardian;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PaperConsentRequest &&
      other.photo == photo &&
      other.guardian == guardian;

    @override
    int get hashCode =>
        photo.hashCode +
        guardian.hashCode;

  factory PaperConsentRequest.fromJson(Map<String, dynamic> json) => _$PaperConsentRequestFromJson(json);

  Map<String, dynamic> toJson() => _$PaperConsentRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

