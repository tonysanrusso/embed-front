//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/client_tag_response.dart';
import 'package:json_annotation/json_annotation.dart';

part 'appointment_client.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AppointmentClient {
  /// Returns a new [AppointmentClient] instance.
  AppointmentClient({

    required  this.id,

     this.fullName,

     this.phone,

    required  this.tags,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



      /// Falta si la ficha se suprimio
  @JsonKey(
    
    name: r'fullName',
    required: false,
    includeIfNull: false,
  )


  final String? fullName;



  @JsonKey(
    
    name: r'phone',
    required: false,
    includeIfNull: false,
  )


  final String? phone;



      /// Sus etiquetas (VIP, sensible al dolor), por nombre, para tenerlas a la vista al atenderla. Tambien las que el centro ya no ofrece: quien la tiene la conserva. 
  @JsonKey(
    
    name: r'tags',
    required: true,
    includeIfNull: false,
  )


  final List<ClientTagResponse> tags;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AppointmentClient &&
      other.id == id &&
      other.fullName == fullName &&
      other.phone == phone &&
      other.tags == tags;

    @override
    int get hashCode =>
        id.hashCode +
        fullName.hashCode +
        phone.hashCode +
        tags.hashCode;

  factory AppointmentClient.fromJson(Map<String, dynamic> json) => _$AppointmentClientFromJson(json);

  Map<String, dynamic> toJson() => _$AppointmentClientToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

