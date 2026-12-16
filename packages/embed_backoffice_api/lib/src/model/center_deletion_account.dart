//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'center_deletion_account.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CenterDeletionAccount {
  /// Returns a new [CenterDeletionAccount] instance.
  CenterDeletionAccount({

    required  this.email,

    required  this.fullName,

    required  this.kept,
  });

  @JsonKey(
    
    name: r'email',
    required: true,
    includeIfNull: false,
  )


  final String email;



  @JsonKey(
    
    name: r'fullName',
    required: true,
    includeIfNull: false,
  )


  final String fullName;



      /// `true` si la cuenta no se elimina porque es tambien la de un usuario del panel: esa persona seguiria entrando al panel con ella. 
  @JsonKey(
    
    name: r'kept',
    required: true,
    includeIfNull: false,
  )


  final bool kept;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CenterDeletionAccount &&
      other.email == email &&
      other.fullName == fullName &&
      other.kept == kept;

    @override
    int get hashCode =>
        email.hashCode +
        fullName.hashCode +
        kept.hashCode;

  factory CenterDeletionAccount.fromJson(Map<String, dynamic> json) => _$CenterDeletionAccountFromJson(json);

  Map<String, dynamic> toJson() => _$CenterDeletionAccountToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

