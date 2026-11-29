//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'sale_client_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SaleClientRequest {
  /// Returns a new [SaleClientRequest] instance.
  SaleClientRequest({

    required  this.clientId,
  });

  @JsonKey(
    
    name: r'clientId',
    required: true,
    includeIfNull: false,
  )


  final String clientId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SaleClientRequest &&
      other.clientId == clientId;

    @override
    int get hashCode =>
        clientId.hashCode;

  factory SaleClientRequest.fromJson(Map<String, dynamic> json) => _$SaleClientRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SaleClientRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

