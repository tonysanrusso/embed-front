//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/time_range.dart';
import 'package:json_annotation/json_annotation.dart';

part 'shift_template_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ShiftTemplateRequest {
  /// Returns a new [ShiftTemplateRequest] instance.
  ShiftTemplateRequest({

    required  this.name,

    required  this.segments,

     this.active = true,
  });

      /// Unico en el centro
  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



      /// Tramos del turno. No pueden pisarse.
  @JsonKey(
    
    name: r'segments',
    required: true,
    includeIfNull: false,
  )


  final List<TimeRange> segments;



  @JsonKey(
    defaultValue: true,
    name: r'active',
    required: false,
    includeIfNull: false,
  )


  final bool? active;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ShiftTemplateRequest &&
      other.name == name &&
      other.segments == segments &&
      other.active == active;

    @override
    int get hashCode =>
        name.hashCode +
        segments.hashCode +
        active.hashCode;

  factory ShiftTemplateRequest.fromJson(Map<String, dynamic> json) => _$ShiftTemplateRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ShiftTemplateRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

