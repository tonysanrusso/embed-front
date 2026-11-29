//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/template_content.dart';
import 'package:json_annotation/json_annotation.dart';

part 'template_version_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TemplateVersionResponse {
  /// Returns a new [TemplateVersionResponse] instance.
  TemplateVersionResponse({

    required  this.id,

    required  this.versionNumber,

    required  this.published,

    required  this.content,

     this.publishedAt,

     this.validatedBy,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'versionNumber',
    required: true,
    includeIfNull: false,
  )


  final int versionNumber;



      /// Una version publicada no se modifica nunca
  @JsonKey(
    
    name: r'published',
    required: true,
    includeIfNull: false,
  )


  final bool published;



  @JsonKey(
    
    name: r'content',
    required: true,
    includeIfNull: false,
  )


  final TemplateContent content;



  @JsonKey(
    
    name: r'publishedAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? publishedAt;



      /// Administrador que confirmo la validacion del texto al publicar
  @JsonKey(
    
    name: r'validatedBy',
    required: false,
    includeIfNull: false,
  )


  final String? validatedBy;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TemplateVersionResponse &&
      other.id == id &&
      other.versionNumber == versionNumber &&
      other.published == published &&
      other.content == content &&
      other.publishedAt == publishedAt &&
      other.validatedBy == validatedBy;

    @override
    int get hashCode =>
        id.hashCode +
        versionNumber.hashCode +
        published.hashCode +
        content.hashCode +
        publishedAt.hashCode +
        validatedBy.hashCode;

  factory TemplateVersionResponse.fromJson(Map<String, dynamic> json) => _$TemplateVersionResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TemplateVersionResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

