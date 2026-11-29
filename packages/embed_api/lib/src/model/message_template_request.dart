//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'message_template_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MessageTemplateRequest {
  /// Returns a new [MessageTemplateRequest] instance.
  MessageTemplateRequest({

     this.subject,

    required  this.body,
  });

      /// Asunto. Obligatorio en un email; un WhatsApp no lleva.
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





    @override
    bool operator ==(Object other) => identical(this, other) || other is MessageTemplateRequest &&
      other.subject == subject &&
      other.body == body;

    @override
    int get hashCode =>
        subject.hashCode +
        body.hashCode;

  factory MessageTemplateRequest.fromJson(Map<String, dynamic> json) => _$MessageTemplateRequestFromJson(json);

  Map<String, dynamic> toJson() => _$MessageTemplateRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

