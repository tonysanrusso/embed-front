//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'page_metadata.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PageMetadata {
  /// Returns a new [PageMetadata] instance.
  PageMetadata({

    required  this.number,

    required  this.size,

    required  this.totalElements,

    required  this.totalPages,
  });

      /// Indice de la pagina actual (base 0)
  @JsonKey(
    
    name: r'number',
    required: true,
    includeIfNull: false,
  )


  final int number;



      /// Tamano de la pagina
  @JsonKey(
    
    name: r'size',
    required: true,
    includeIfNull: false,
  )


  final int size;



      /// Numero total de elementos
  @JsonKey(
    
    name: r'totalElements',
    required: true,
    includeIfNull: false,
  )


  final int totalElements;



      /// Numero total de paginas
  @JsonKey(
    
    name: r'totalPages',
    required: true,
    includeIfNull: false,
  )


  final int totalPages;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PageMetadata &&
      other.number == number &&
      other.size == size &&
      other.totalElements == totalElements &&
      other.totalPages == totalPages;

    @override
    int get hashCode =>
        number.hashCode +
        size.hashCode +
        totalElements.hashCode +
        totalPages.hashCode;

  factory PageMetadata.fromJson(Map<String, dynamic> json) => _$PageMetadataFromJson(json);

  Map<String, dynamic> toJson() => _$PageMetadataToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

