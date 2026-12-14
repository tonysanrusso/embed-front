//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'consent_cover.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConsentCover {
  /// Returns a new [ConsentCover] instance.
  ConsentCover({

    required  this.documentId,

    required  this.signedAt,

    required  this.validUntil,
  });

      /// El documento firmado, para abrirlo
  @JsonKey(
    
    name: r'documentId',
    required: true,
    includeIfNull: false,
  )


  final String documentId;



  @JsonKey(
    
    name: r'signedAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime signedAt;



      /// Ultimo dia en que vale, en la fecha local de la sede
  @JsonKey(
    
    name: r'validUntil',
    required: true,
    includeIfNull: false,
  )


  final String validUntil;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ConsentCover &&
      other.documentId == documentId &&
      other.signedAt == signedAt &&
      other.validUntil == validUntil;

    @override
    int get hashCode =>
        documentId.hashCode +
        signedAt.hashCode +
        validUntil.hashCode;

  factory ConsentCover.fromJson(Map<String, dynamic> json) => _$ConsentCoverFromJson(json);

  Map<String, dynamic> toJson() => _$ConsentCoverToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

