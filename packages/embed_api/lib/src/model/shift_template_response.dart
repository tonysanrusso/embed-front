//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/time_range.dart';
import 'package:json_annotation/json_annotation.dart';

part 'shift_template_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ShiftTemplateResponse {
  /// Returns a new [ShiftTemplateResponse] instance.
  ShiftTemplateResponse({

    required  this.id,

    required  this.name,

    required  this.segments,

    required  this.active,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



      /// Ordenados por hora de inicio
  @JsonKey(
    
    name: r'segments',
    required: true,
    includeIfNull: false,
  )


  final List<TimeRange> segments;



  @JsonKey(
    
    name: r'active',
    required: true,
    includeIfNull: false,
  )


  final bool active;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ShiftTemplateResponse &&
      other.id == id &&
      other.name == name &&
      other.segments == segments &&
      other.active == active;

    @override
    int get hashCode =>
        id.hashCode +
        name.hashCode +
        segments.hashCode +
        active.hashCode;

  factory ShiftTemplateResponse.fromJson(Map<String, dynamic> json) => _$ShiftTemplateResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ShiftTemplateResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

