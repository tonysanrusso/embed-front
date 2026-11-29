//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_backoffice_api/src/model/center_module_code.dart';
import 'package:json_annotation/json_annotation.dart';

part 'center_type_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CenterTypeResponse {
  /// Returns a new [CenterTypeResponse] instance.
  CenterTypeResponse({

    required  this.modules,

    required  this.code,

    required  this.name,

    required  this.sortOrder,

    required  this.active,
  });

      /// Los modulos que propone a los centros que lo eligen. Un centro los recibe encendidos salvo que la plataforma ya haya decidido sobre ellos; apagarlos es cosa de la plataforma. 
  @JsonKey(
    
    name: r'modules',
    required: true,
    includeIfNull: false,
  )


  final List<CenterModuleCode> modules;



      /// Codigo estable. Es lo que guardan el centro y el catalogo base.
  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  )


  final String code;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



      /// Orden en que se ofrece a los centros
  @JsonKey(
    
    name: r'sortOrder',
    required: true,
    includeIfNull: false,
  )


  final int sortOrder;



      /// En uso, se ofrece a los centros. Retirarlo no cambia a los que ya lo tienen.
  @JsonKey(
    
    name: r'active',
    required: true,
    includeIfNull: false,
  )


  final bool active;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CenterTypeResponse &&
      other.modules == modules &&
      other.code == code &&
      other.name == name &&
      other.sortOrder == sortOrder &&
      other.active == active;

    @override
    int get hashCode =>
        modules.hashCode +
        code.hashCode +
        name.hashCode +
        sortOrder.hashCode +
        active.hashCode;

  factory CenterTypeResponse.fromJson(Map<String, dynamic> json) => _$CenterTypeResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CenterTypeResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

