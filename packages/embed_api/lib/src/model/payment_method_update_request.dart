//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'payment_method_update_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PaymentMethodUpdateRequest {
  /// Returns a new [PaymentMethodUpdateRequest] instance.
  PaymentMethodUpdateRequest({

    required  this.enabled,
  });

  @JsonKey(
    
    name: r'enabled',
    required: true,
    includeIfNull: false,
  )


  final bool enabled;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PaymentMethodUpdateRequest &&
      other.enabled == enabled;

    @override
    int get hashCode =>
        enabled.hashCode;

  factory PaymentMethodUpdateRequest.fromJson(Map<String, dynamic> json) => _$PaymentMethodUpdateRequestFromJson(json);

  Map<String, dynamic> toJson() => _$PaymentMethodUpdateRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

