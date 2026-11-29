//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'cash_opening_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CashOpeningRequest {
  /// Returns a new [CashOpeningRequest] instance.
  CashOpeningRequest({

    required  this.openingFloat,
  });

      /// Fondo inicial de efectivo
          // minimum: 0
  @JsonKey(
    
    name: r'openingFloat',
    required: true,
    includeIfNull: false,
  )


  final num openingFloat;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CashOpeningRequest &&
      other.openingFloat == openingFloat;

    @override
    int get hashCode =>
        openingFloat.hashCode;

  factory CashOpeningRequest.fromJson(Map<String, dynamic> json) => _$CashOpeningRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CashOpeningRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

