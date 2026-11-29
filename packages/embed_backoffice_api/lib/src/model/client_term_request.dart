//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'client_term_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClientTermRequest {
  /// Returns a new [ClientTermRequest] instance.
  ClientTermRequest({

    required  this.singular,

    required  this.plural,

    required  this.feminine,

     this.sortOrder,

     this.active = true,
  });

  @JsonKey(
    
    name: r'singular',
    required: true,
    includeIfNull: false,
  )


  final String singular;



  @JsonKey(
    
    name: r'plural',
    required: true,
    includeIfNull: false,
  )


  final String plural;



  @JsonKey(
    
    name: r'feminine',
    required: true,
    includeIfNull: false,
  )


  final bool feminine;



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
    bool operator ==(Object other) => identical(this, other) || other is ClientTermRequest &&
      other.singular == singular &&
      other.plural == plural &&
      other.feminine == feminine &&
      other.sortOrder == sortOrder &&
      other.active == active;

    @override
    int get hashCode =>
        singular.hashCode +
        plural.hashCode +
        feminine.hashCode +
        sortOrder.hashCode +
        active.hashCode;

  factory ClientTermRequest.fromJson(Map<String, dynamic> json) => _$ClientTermRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ClientTermRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

