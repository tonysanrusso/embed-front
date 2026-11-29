//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Lo que una clienta acepta o rechaza, cada cosa por separado. PRIVACY_POLICY: politica de privacidad. CLINICAL_PHOTOS: fotos de sus sesiones. MARKETING: comunicaciones comerciales. PHOTO_PUBLICITY: uso de sus fotos en publicidad. 
enum AuthorizationType {
  @JsonValue(r'PRIVACY_POLICY')
  PRIVACY_POLICY(r'PRIVACY_POLICY'),
  @JsonValue(r'CLINICAL_PHOTOS')
  CLINICAL_PHOTOS(r'CLINICAL_PHOTOS'),
  @JsonValue(r'MARKETING')
  MARKETING(r'MARKETING'),
  @JsonValue(r'PHOTO_PUBLICITY')
  PHOTO_PUBLICITY(r'PHOTO_PUBLICITY');

  const AuthorizationType(this.value);

  final String value;

  @override
  String toString() => value;
}
