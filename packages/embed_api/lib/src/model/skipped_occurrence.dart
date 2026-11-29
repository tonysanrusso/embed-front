//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'skipped_occurrence.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SkippedOccurrence {
  /// Returns a new [SkippedOccurrence] instance.
  SkippedOccurrence({

    required  this.startsAt,

    required  this.code,

    required  this.reason,
  });

      /// Cuando habria empezado
  @JsonKey(
    
    name: r'startsAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime startsAt;



      /// Codigo del motivo, el mismo que daria reservarla sola
  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  )


  final String code;



  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: false,
  )


  final String reason;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SkippedOccurrence &&
      other.startsAt == startsAt &&
      other.code == code &&
      other.reason == reason;

    @override
    int get hashCode =>
        startsAt.hashCode +
        code.hashCode +
        reason.hashCode;

  factory SkippedOccurrence.fromJson(Map<String, dynamic> json) => _$SkippedOccurrenceFromJson(json);

  Map<String, dynamic> toJson() => _$SkippedOccurrenceToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

