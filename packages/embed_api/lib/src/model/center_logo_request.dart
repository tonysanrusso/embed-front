//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'center_logo_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CenterLogoRequest {
  /// Returns a new [CenterLogoRequest] instance.
  CenterLogoRequest({

    required  this.image,
  });

      /// La imagen, PNG o JPEG, en base64
  @JsonKey(
    
    name: r'image',
    required: true,
    includeIfNull: false,
  )


  final String image;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CenterLogoRequest &&
      other.image == image;

    @override
    int get hashCode =>
        image.hashCode;

  factory CenterLogoRequest.fromJson(Map<String, dynamic> json) => _$CenterLogoRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CenterLogoRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

