//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/client_visit_response.dart';
import 'package:json_annotation/json_annotation.dart';

part 'client_visits_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClientVisitsResponse {
  /// Returns a new [ClientVisitsResponse] instance.
  ClientVisitsResponse({

    required  this.upcoming,

    required  this.history,

    required  this.historyTotal,

    required  this.completed,

     this.lastCompletedAt,
  });

      /// Las que siguen en pie y no han acabado, la mas cercana primero
  @JsonKey(
    
    name: r'upcoming',
    required: true,
    includeIfNull: false,
  )


  final List<ClientVisitResponse> upcoming;



      /// Las demas, de la mas reciente a la mas antigua; como mucho `historyLimit`
  @JsonKey(
    
    name: r'history',
    required: true,
    includeIfNull: false,
  )


  final List<ClientVisitResponse> history;



      /// Cuantas hay en el historial en total
  @JsonKey(
    
    name: r'historyTotal',
    required: true,
    includeIfNull: false,
  )


  final int historyTotal;



      /// Las veces que ha venido y se la ha atendido
  @JsonKey(
    
    name: r'completed',
    required: true,
    includeIfNull: false,
  )


  final int completed;



      /// Cuando empezo la ultima de esas. Falta si todavia no ha venido nunca.
  @JsonKey(
    
    name: r'lastCompletedAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? lastCompletedAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClientVisitsResponse &&
      other.upcoming == upcoming &&
      other.history == history &&
      other.historyTotal == historyTotal &&
      other.completed == completed &&
      other.lastCompletedAt == lastCompletedAt;

    @override
    int get hashCode =>
        upcoming.hashCode +
        history.hashCode +
        historyTotal.hashCode +
        completed.hashCode +
        lastCompletedAt.hashCode;

  factory ClientVisitsResponse.fromJson(Map<String, dynamic> json) => _$ClientVisitsResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ClientVisitsResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

