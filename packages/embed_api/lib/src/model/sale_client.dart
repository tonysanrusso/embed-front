//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'sale_client.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SaleClient {
  /// Returns a new [SaleClient] instance.
  SaleClient({

    required  this.id,

     this.fullName,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'fullName',
    required: false,
    includeIfNull: false,
  )


  final String? fullName;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SaleClient &&
      other.id == id &&
      other.fullName == fullName;

    @override
    int get hashCode =>
        id.hashCode +
        fullName.hashCode;

  factory SaleClient.fromJson(Map<String, dynamic> json) => _$SaleClientFromJson(json);

  Map<String, dynamic> toJson() => _$SaleClientToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

