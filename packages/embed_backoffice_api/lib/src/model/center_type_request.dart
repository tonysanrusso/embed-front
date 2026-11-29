//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_backoffice_api/src/model/center_module_code.dart';
import 'package:json_annotation/json_annotation.dart';

part 'center_type_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CenterTypeRequest {
  /// Returns a new [CenterTypeRequest] instance.
  CenterTypeRequest({

     this.modules,

    required  this.name,

     this.sortOrder,

     this.active = true,
  });

      /// Los modulos que propone: la ficha clinica y las fotos clinicas (la facturacion gestionada se contrata, no se propone). Guardar el tipo sustituye la lista: sin ella, no propone ninguno. 
  @JsonKey(
    
    name: r'modules',
    required: false,
    includeIfNull: false,
  )


  final List<CenterModuleCode>? modules;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



      /// Sin el, conserva el que tenia o va detras del ultimo.
          // minimum: 0
          // maximum: 1000
  @JsonKey(
    
    name: r'sortOrder',
    required: false,
    includeIfNull: false,
  )


  final int? sortOrder;



  @JsonKey(
    defaultValue: true,
    name: r'active',
    required: false,
    includeIfNull: false,
  )


  final bool? active;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CenterTypeRequest &&
      other.modules == modules &&
      other.name == name &&
      other.sortOrder == sortOrder &&
      other.active == active;

    @override
    int get hashCode =>
        modules.hashCode +
        name.hashCode +
        sortOrder.hashCode +
        active.hashCode;

  factory CenterTypeRequest.fromJson(Map<String, dynamic> json) => _$CenterTypeRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CenterTypeRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

