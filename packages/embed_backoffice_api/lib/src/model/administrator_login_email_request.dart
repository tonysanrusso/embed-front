//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'administrator_login_email_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdministratorLoginEmailRequest {
  /// Returns a new [AdministratorLoginEmailRequest] instance.
  AdministratorLoginEmailRequest({

    required  this.email,
  });

  @JsonKey(
    
    name: r'email',
    required: true,
    includeIfNull: false,
  )


  final String email;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdministratorLoginEmailRequest &&
      other.email == email;

    @override
    int get hashCode =>
        email.hashCode;

  factory AdministratorLoginEmailRequest.fromJson(Map<String, dynamic> json) => _$AdministratorLoginEmailRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AdministratorLoginEmailRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

