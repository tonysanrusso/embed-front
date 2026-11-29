//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'client_import_confirmation_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClientImportConfirmationRequest {
  /// Returns a new [ClientImportConfirmationRequest] instance.
  ClientImportConfirmationRequest({

     this.includeDuplicates = false,
  });

      /// Crea tambien las fichas de las filas que parecen duplicadas. Si no, se las salta.
  @JsonKey(
    defaultValue: false,
    name: r'includeDuplicates',
    required: false,
    includeIfNull: false,
  )


  final bool? includeDuplicates;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClientImportConfirmationRequest &&
      other.includeDuplicates == includeDuplicates;

    @override
    int get hashCode =>
        includeDuplicates.hashCode;

  factory ClientImportConfirmationRequest.fromJson(Map<String, dynamic> json) => _$ClientImportConfirmationRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ClientImportConfirmationRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

