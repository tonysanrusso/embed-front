//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/ticket_paper.dart';
import 'package:json_annotation/json_annotation.dart';

part 'ticket_printer_setup.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TicketPrinterSetup {
  /// Returns a new [TicketPrinterSetup] instance.
  TicketPrinterSetup({

    required  this.paper,

     this.host,

    required  this.printOnCharge,
  });

  @JsonKey(
    
    name: r'paper',
    required: true,
    includeIfNull: false,
  )


  final TicketPaper paper;



      /// Su direccion en la red del centro, una IP o un nombre. A ella le envian el ticket las tablets, por el puerto 9100. Sin ella solo se imprime desde un ordenador, con la impresora que tenga instalada. 
  @JsonKey(
    
    name: r'host',
    required: false,
    includeIfNull: false,
  )


  final String? host;



      /// El ticket sale solo al cobrar, sin pedirlo
  @JsonKey(
    
    name: r'printOnCharge',
    required: true,
    includeIfNull: false,
  )


  final bool printOnCharge;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TicketPrinterSetup &&
      other.paper == paper &&
      other.host == host &&
      other.printOnCharge == printOnCharge;

    @override
    int get hashCode =>
        paper.hashCode +
        host.hashCode +
        printOnCharge.hashCode;

  factory TicketPrinterSetup.fromJson(Map<String, dynamic> json) => _$TicketPrinterSetupFromJson(json);

  Map<String, dynamic> toJson() => _$TicketPrinterSetupToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

