//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'cash_closing_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CashClosingRequest {
  /// Returns a new [CashClosingRequest] instance.
  CashClosingRequest({

    required  this.countedCash,

     this.notes,
  });

      /// El efectivo que recepcion ha contado en el cajon
          // minimum: 0
  @JsonKey(
    
    name: r'countedCash',
    required: true,
    includeIfNull: false,
  )


  final num countedCash;



  @JsonKey(
    
    name: r'notes',
    required: false,
    includeIfNull: false,
  )


  final String? notes;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CashClosingRequest &&
      other.countedCash == countedCash &&
      other.notes == notes;

    @override
    int get hashCode =>
        countedCash.hashCode +
        notes.hashCode;

  factory CashClosingRequest.fromJson(Map<String, dynamic> json) => _$CashClosingRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CashClosingRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

