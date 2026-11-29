//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'consent_form.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConsentForm {
  /// Returns a new [ConsentForm] instance.
  ConsentForm({

    required  this.lineId,

    required  this.serviceName,

    required  this.title,

    required  this.text,
  });

  @JsonKey(
    
    name: r'lineId',
    required: true,
    includeIfNull: false,
  )


  final String lineId;



  @JsonKey(
    
    name: r'serviceName',
    required: true,
    includeIfNull: false,
  )


  final String serviceName;



  @JsonKey(
    
    name: r'title',
    required: true,
    includeIfNull: false,
  )


  final String title;



      /// El texto ya relleno con los datos de la clienta, el tratamiento, la fecha y la profesional
  @JsonKey(
    
    name: r'text',
    required: true,
    includeIfNull: false,
  )


  final String text;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ConsentForm &&
      other.lineId == lineId &&
      other.serviceName == serviceName &&
      other.title == title &&
      other.text == text;

    @override
    int get hashCode =>
        lineId.hashCode +
        serviceName.hashCode +
        title.hashCode +
        text.hashCode;

  factory ConsentForm.fromJson(Map<String, dynamic> json) => _$ConsentFormFromJson(json);

  Map<String, dynamic> toJson() => _$ConsentFormToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

