//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/sale_payment_item.dart';
import 'package:embed_api/src/model/sale_document_request.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sale_payment_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SalePaymentRequest {
  /// Returns a new [SalePaymentRequest] instance.
  SalePaymentRequest({

     this.payments,

     this.document,
  });

      /// Uno por metodo. Vacia si el adelanto y el saldo a favor cubren todo.
  @JsonKey(
    
    name: r'payments',
    required: false,
    includeIfNull: false,
  )


  final List<SalePaymentItem>? payments;



  @JsonKey(
    
    name: r'document',
    required: false,
    includeIfNull: false,
  )


  final SaleDocumentRequest? document;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SalePaymentRequest &&
      other.payments == payments &&
      other.document == document;

    @override
    int get hashCode =>
        payments.hashCode +
        document.hashCode;

  factory SalePaymentRequest.fromJson(Map<String, dynamic> json) => _$SalePaymentRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SalePaymentRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

