//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/category_kind.dart';
import 'package:json_annotation/json_annotation.dart';

part 'category_create_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CategoryCreateRequest {
  /// Returns a new [CategoryCreateRequest] instance.
  CategoryCreateRequest({

    required  this.kind,

    required  this.name,

     this.sortOrder = 0,

     this.active = true,
  });

  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  )


  final CategoryKind kind;



      /// Unico entre las categorias de su tipo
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
    bool operator ==(Object other) => identical(this, other) || other is CategoryCreateRequest &&
      other.kind == kind &&
      other.name == name &&
      other.sortOrder == sortOrder &&
      other.active == active;

    @override
    int get hashCode =>
        kind.hashCode +
        name.hashCode +
        sortOrder.hashCode +
        active.hashCode;

  factory CategoryCreateRequest.fromJson(Map<String, dynamic> json) => _$CategoryCreateRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryCreateRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

