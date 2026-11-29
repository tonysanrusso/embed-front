//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'quick_sale_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class QuickSaleRequest {
  /// Returns a new [QuickSaleRequest] instance.
  QuickSaleRequest({

     this.clientId,
  });

      /// Sin el, es una venta de paso, sin ficha
  @JsonKey(
    
    name: r'clientId',
    required: false,
    includeIfNull: false,
  )


  final String? clientId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is QuickSaleRequest &&
      other.clientId == clientId;

    @override
    int get hashCode =>
        clientId.hashCode;

  factory QuickSaleRequest.fromJson(Map<String, dynamic> json) => _$QuickSaleRequestFromJson(json);

  Map<String, dynamic> toJson() => _$QuickSaleRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

