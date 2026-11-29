//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'category_update_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CategoryUpdateRequest {
  /// Returns a new [CategoryUpdateRequest] instance.
  CategoryUpdateRequest({

    required  this.name,

     this.sortOrder = 0,

     this.active = true,
  });

  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



          // minimum: 0
          // maximum: 999
  @JsonKey(
    defaultValue: 0,
    name: r'sortOrder',
    required: false,
    includeIfNull: false,
  )


  final int? sortOrder;



  @JsonKey(
    defaultValue: true,
    name: r'active',
    required: false,
    includeIfNull: false,
  )


  final bool? active;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CategoryUpdateRequest &&
      other.name == name &&
      other.sortOrder == sortOrder &&
      other.active == active;

    @override
    int get hashCode =>
        name.hashCode +
        sortOrder.hashCode +
        active.hashCode;

  factory CategoryUpdateRequest.fromJson(Map<String, dynamic> json) => _$CategoryUpdateRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryUpdateRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

