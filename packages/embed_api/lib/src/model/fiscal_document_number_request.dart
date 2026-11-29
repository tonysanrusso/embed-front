//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'fiscal_document_number_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class FiscalDocumentNumberRequest {
  /// Returns a new [FiscalDocumentNumberRequest] instance.
  FiscalDocumentNumberRequest({

    required  this.series,

    required  this.number,

     this.issuedAt,
  });

  @JsonKey(
    
    name: r'series',
    required: true,
    includeIfNull: false,
  )


  final String series;



  @JsonKey(
    
    name: r'number',
    required: true,
    includeIfNull: false,
  )


  final String number;



      /// Cuando se emitio. Sin el, este momento.
  @JsonKey(
    
    name: r'issuedAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? issuedAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is FiscalDocumentNumberRequest &&
      other.series == series &&
      other.number == number &&
      other.issuedAt == issuedAt;

    @override
    int get hashCode =>
        series.hashCode +
        number.hashCode +
        issuedAt.hashCode;

  factory FiscalDocumentNumberRequest.fromJson(Map<String, dynamic> json) => _$FiscalDocumentNumberRequestFromJson(json);

  Map<String, dynamic> toJson() => _$FiscalDocumentNumberRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

