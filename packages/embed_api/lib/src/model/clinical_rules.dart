//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'clinical_rules.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClinicalRules {
  /// Returns a new [ClinicalRules] instance.
  ClinicalRules({

    required  this.questionnaireValidityMonths,
  });

      /// Meses que vale un cuestionario de salud completo. En cada visita la clienta solo confirma si algo ha cambiado; pasado el plazo lo rellena entero de nuevo. 
  @JsonKey(
    
    name: r'questionnaireValidityMonths',
    required: true,
    includeIfNull: false,
  )


  final int questionnaireValidityMonths;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClinicalRules &&
      other.questionnaireValidityMonths == questionnaireValidityMonths;

    @override
    int get hashCode =>
        questionnaireValidityMonths.hashCode;

  factory ClinicalRules.fromJson(Map<String, dynamic> json) => _$ClinicalRulesFromJson(json);

  Map<String, dynamic> toJson() => _$ClinicalRulesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

