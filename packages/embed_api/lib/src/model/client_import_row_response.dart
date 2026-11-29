//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/client_import_row_status.dart';
import 'package:json_annotation/json_annotation.dart';

part 'client_import_row_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClientImportRowResponse {
  /// Returns a new [ClientImportRowResponse] instance.
  ClientImportRowResponse({

    required  this.number,

     this.fullName,

     this.phone,

     this.email,

     this.documentType,

     this.documentNumber,

     this.birthDate,

     this.notes,

    required  this.status,

    required  this.problems,

     this.duplicateOfClientId,

     this.duplicateOfName,

     this.duplicateOfRow,
  });

      /// Numero de la fila en el archivo, contando la de titulos
  @JsonKey(
    
    name: r'number',
    required: true,
    includeIfNull: false,
  )


  final int number;



  @JsonKey(
    
    name: r'fullName',
    required: false,
    includeIfNull: false,
  )


  final String? fullName;



      /// Ya con el prefijo del pais del centro, si la fila no lo traia
  @JsonKey(
    
    name: r'phone',
    required: false,
    includeIfNull: false,
  )


  final String? phone;



  @JsonKey(
    
    name: r'email',
    required: false,
    includeIfNull: false,
  )


  final String? email;



  @JsonKey(
    
    name: r'documentType',
    required: false,
    includeIfNull: false,
  )


  final String? documentType;



  @JsonKey(
    
    name: r'documentNumber',
    required: false,
    includeIfNull: false,
  )


  final String? documentNumber;



  @JsonKey(
    
    name: r'birthDate',
    required: false,
    includeIfNull: false,
  )


  final String? birthDate;



  @JsonKey(
    
    name: r'notes',
    required: false,
    includeIfNull: false,
  )


  final String? notes;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final ClientImportRowStatus status;



      /// Por que la fila no vale. Vacio si vale.
  @JsonKey(
    
    name: r'problems',
    required: true,
    includeIfNull: false,
  )


  final List<String> problems;



      /// Clienta que ya existe con ese telefono o ese documento
  @JsonKey(
    
    name: r'duplicateOfClientId',
    required: false,
    includeIfNull: false,
  )


  final String? duplicateOfClientId;



  @JsonKey(
    
    name: r'duplicateOfName',
    required: false,
    includeIfNull: false,
  )


  final String? duplicateOfName;



      /// Fila anterior del archivo con ese telefono o ese documento
  @JsonKey(
    
    name: r'duplicateOfRow',
    required: false,
    includeIfNull: false,
  )


  final int? duplicateOfRow;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClientImportRowResponse &&
      other.number == number &&
      other.fullName == fullName &&
      other.phone == phone &&
      other.email == email &&
      other.documentType == documentType &&
      other.documentNumber == documentNumber &&
      other.birthDate == birthDate &&
      other.notes == notes &&
      other.status == status &&
      other.problems == problems &&
      other.duplicateOfClientId == duplicateOfClientId &&
      other.duplicateOfName == duplicateOfName &&
      other.duplicateOfRow == duplicateOfRow;

    @override
    int get hashCode =>
        number.hashCode +
        fullName.hashCode +
        phone.hashCode +
        email.hashCode +
        documentType.hashCode +
        documentNumber.hashCode +
        birthDate.hashCode +
        notes.hashCode +
        status.hashCode +
        problems.hashCode +
        duplicateOfClientId.hashCode +
        duplicateOfName.hashCode +
        duplicateOfRow.hashCode;

  factory ClientImportRowResponse.fromJson(Map<String, dynamic> json) => _$ClientImportRowResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ClientImportRowResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

