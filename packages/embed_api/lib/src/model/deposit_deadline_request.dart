//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'deposit_deadline_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DepositDeadlineRequest {
  /// Returns a new [DepositDeadlineRequest] instance.
  DepositDeadlineRequest({

    required  this.dueAt,
  });

      /// Hasta cuando se guarda el hueco. Posterior a este momento.
  @JsonKey(
    
    name: r'dueAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime dueAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DepositDeadlineRequest &&
      other.dueAt == dueAt;

    @override
    int get hashCode =>
        dueAt.hashCode;

  factory DepositDeadlineRequest.fromJson(Map<String, dynamic> json) => _$DepositDeadlineRequestFromJson(json);

  Map<String, dynamic> toJson() => _$DepositDeadlineRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

