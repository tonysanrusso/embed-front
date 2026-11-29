//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'template_publication_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TemplatePublicationRequest {
  /// Returns a new [TemplatePublicationRequest] instance.
  TemplatePublicationRequest({

    required  this.validated,
  });

      /// El administrador confirma que el texto lo ha validado el responsable sanitario o legal del centro. Tiene que ser true. 
  @JsonKey(
    
    name: r'validated',
    required: true,
    includeIfNull: false,
  )


  final bool validated;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TemplatePublicationRequest &&
      other.validated == validated;

    @override
    int get hashCode =>
        validated.hashCode;

  factory TemplatePublicationRequest.fromJson(Map<String, dynamic> json) => _$TemplatePublicationRequestFromJson(json);

  Map<String, dynamic> toJson() => _$TemplatePublicationRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

