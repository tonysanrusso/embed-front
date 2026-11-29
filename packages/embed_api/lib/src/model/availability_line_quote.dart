//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'availability_line_quote.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AvailabilityLineQuote {
  /// Returns a new [AvailabilityLineQuote] instance.
  AvailabilityLineQuote({

    required  this.price,

    required  this.durationMinutes,
  });

  @JsonKey(
    
    name: r'price',
    required: true,
    includeIfNull: false,
  )


  final num price;



      /// Duracion del servicio, sin la limpieza
  @JsonKey(
    
    name: r'durationMinutes',
    required: true,
    includeIfNull: false,
  )


  final int durationMinutes;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AvailabilityLineQuote &&
      other.price == price &&
      other.durationMinutes == durationMinutes;

    @override
    int get hashCode =>
        price.hashCode +
        durationMinutes.hashCode;

  factory AvailabilityLineQuote.fromJson(Map<String, dynamic> json) => _$AvailabilityLineQuoteFromJson(json);

  Map<String, dynamic> toJson() => _$AvailabilityLineQuoteToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

