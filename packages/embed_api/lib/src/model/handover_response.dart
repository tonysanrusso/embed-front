//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/handover_left_response.dart';
import 'package:json_annotation/json_annotation.dart';

part 'handover_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class HandoverResponse {
  /// Returns a new [HandoverResponse] instance.
  HandoverResponse({

    required  this.moved,

    required  this.left,
  });

      /// Citas que han pasado a la otra profesional
  @JsonKey(
    
    name: r'moved',
    required: true,
    includeIfNull: false,
  )


  final int moved;



      /// Las que no se han podido pasar, por hora
  @JsonKey(
    
    name: r'left',
    required: true,
    includeIfNull: false,
  )


  final List<HandoverLeftResponse> left;





    @override
    bool operator ==(Object other) => identical(this, other) || other is HandoverResponse &&
      other.moved == moved &&
      other.left == left;

    @override
    int get hashCode =>
        moved.hashCode +
        left.hashCode;

  factory HandoverResponse.fromJson(Map<String, dynamic> json) => _$HandoverResponseFromJson(json);

  Map<String, dynamic> toJson() => _$HandoverResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

