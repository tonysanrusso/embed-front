//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/message_channel.dart';
import 'package:embed_api/src/model/message_kind.dart';
import 'package:json_annotation/json_annotation.dart';

part 'message_template_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MessageTemplateResponse {
  /// Returns a new [MessageTemplateResponse] instance.
  MessageTemplateResponse({

    required  this.kind,

    required  this.channel,

     this.subject,

    required  this.body,

    required  this.custom,
  });

  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  )


  final MessageKind kind;



  @JsonKey(
    
    name: r'channel',
    required: true,
    includeIfNull: false,
  )


  final MessageChannel channel;



      /// Asunto. Solo en un email.
  @JsonKey(
    
    name: r'subject',
    required: false,
    includeIfNull: false,
  )


  final String? subject;



  @JsonKey(
    
    name: r'body',
    required: true,
    includeIfNull: false,
  )


  final String body;



      /// Es el texto del centro. Si no, es el que la plataforma propone por defecto.
  @JsonKey(
    
    name: r'custom',
    required: true,
    includeIfNull: false,
  )


  final bool custom;





    @override
    bool operator ==(Object other) => identical(this, other) || other is MessageTemplateResponse &&
      other.kind == kind &&
      other.channel == channel &&
      other.subject == subject &&
      other.body == body &&
      other.custom == custom;

    @override
    int get hashCode =>
        kind.hashCode +
        channel.hashCode +
        subject.hashCode +
        body.hashCode +
        custom.hashCode;

  factory MessageTemplateResponse.fromJson(Map<String, dynamic> json) => _$MessageTemplateResponseFromJson(json);

  Map<String, dynamic> toJson() => _$MessageTemplateResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

