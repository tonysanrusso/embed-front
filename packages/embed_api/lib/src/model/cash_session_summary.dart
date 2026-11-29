//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'cash_session_summary.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CashSessionSummary {
  /// Returns a new [CashSessionSummary] instance.
  CashSessionSummary({

    required  this.id,

    required  this.open,

    required  this.currency,

    required  this.openedBy,

    required  this.openedAt,

    required  this.openingFloat,

     this.closedBy,

     this.closedAt,

     this.expectedCash,

     this.countedCash,

     this.difference,

     this.closingNotes,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'open',
    required: true,
    includeIfNull: false,
  )


  final bool open;



  @JsonKey(
    
    name: r'currency',
    required: true,
    includeIfNull: false,
  )


  final String currency;



  @JsonKey(
    
    name: r'openedBy',
    required: true,
    includeIfNull: false,
  )


  final String openedBy;



  @JsonKey(
    
    name: r'openedAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime openedAt;



  @JsonKey(
    
    name: r'openingFloat',
    required: true,
    includeIfNull: false,
  )


  final num openingFloat;



  @JsonKey(
    
    name: r'closedBy',
    required: false,
    includeIfNull: false,
  )


  final String? closedBy;



  @JsonKey(
    
    name: r'closedAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? closedAt;



      /// Con la caja cerrada, lo que deberia haber habido en el cajon
  @JsonKey(
    
    name: r'expectedCash',
    required: false,
    includeIfNull: false,
  )


  final num? expectedCash;



  @JsonKey(
    
    name: r'countedCash',
    required: false,
    includeIfNull: false,
  )


  final num? countedCash;



      /// Lo contado menos lo esperado. Negativo - falta dinero.
  @JsonKey(
    
    name: r'difference',
    required: false,
    includeIfNull: false,
  )


  final num? difference;



  @JsonKey(
    
    name: r'closingNotes',
    required: false,
    includeIfNull: false,
  )


  final String? closingNotes;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CashSessionSummary &&
      other.id == id &&
      other.open == open &&
      other.currency == currency &&
      other.openedBy == openedBy &&
      other.openedAt == openedAt &&
      other.openingFloat == openingFloat &&
      other.closedBy == closedBy &&
      other.closedAt == closedAt &&
      other.expectedCash == expectedCash &&
      other.countedCash == countedCash &&
      other.difference == difference &&
      other.closingNotes == closingNotes;

    @override
    int get hashCode =>
        id.hashCode +
        open.hashCode +
        currency.hashCode +
        openedBy.hashCode +
        openedAt.hashCode +
        openingFloat.hashCode +
        closedBy.hashCode +
        closedAt.hashCode +
        expectedCash.hashCode +
        countedCash.hashCode +
        difference.hashCode +
        closingNotes.hashCode;

  factory CashSessionSummary.fromJson(Map<String, dynamic> json) => _$CashSessionSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$CashSessionSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

