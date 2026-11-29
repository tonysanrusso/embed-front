import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/client_mode_failure.dart';
import '../domain/model/client_step.dart';
import '../domain/model/consent_document.dart';
import '../domain/model/guardian.dart';
import '../domain/model/questionnaire_answers.dart';
import '../domain/port/client_mode_gateway.dart';
import 'client_mode_ports.dart';
import 'client_mode_state.dart';

/// La cita cuya clienta tiene la tablet, y su ficha.
typedef ClientModeKey = ({String appointmentId, String clientId});

final clientModeControllerProvider = NotifierProvider.autoDispose
    .family<ClientModeController, ClientModeState, ClientModeKey>(
      ClientModeController.new,
    );

/// Algo que se guarda en el servidor: cómo guardarlo, si ya entró y cómo queda apuntado.
typedef _Saving = ({
  bool Function() done,
  Future<void> Function() save,
  ClientModeState Function() saved,
});

/// Lleva a la clienta por lo que le queda por hacer: sus datos, el cuestionario y una sola
/// firma al final, que se guarda con cada documento.
///
/// Lo que no pide firma se guarda al salir de su pantalla. El cuestionario relleno entero
/// espera a la firma: hasta entonces vive aquí.
///
/// Lo que le queda se carga una vez, al entregarle la tablet: así sabe desde el principio
/// cuántas pantallas son.
class ClientModeController extends Notifier<ClientModeState> {
  ClientModeController(this._key);

  final ClientModeKey _key;

  ClientModeGateway get _gateway => ref.read(clientModeGatewayProvider);

  @override
  ClientModeState build() {
    unawaited(_load());
    return const ClientModeState();
  }

  /// Vuelve a cargar lo que queda por hacer, tras no haber podido.
  Future<void> retry() {
    state = const ClientModeState();
    return _load();
  }

  /// Quien acompaña a una clienta menor de edad se identifica. No se guarda por sí solo:
  /// desde aquí va con cada respuesta y con cada firma.
  void identifyGuardian(Guardian guardian) {
    if (state.step is GuardianStep && !state.busy) {
      state = state.copyWith(
        guardian: guardian,
        index: state.index + 1,
        failure: null,
      );
    }
  }

  /// Responde a lo que se le pide sobre sus datos y sigue. [privacy] y [photos] son `null`
  /// si eso no se le preguntaba; [optional] trae lo opcional que ha respondido.
  ///
  /// Si no acepta la política de privacidad queda apuntado y ya no sigue sola: devuelve la
  /// tablet para comentarlo en recepción. Lo demás, entonces, no se guarda.
  Future<void> answerPermissions({
    bool? privacy,
    bool? photos,
    Map<OptionalPermission, bool> optional = const {},
  }) {
    final rejected = privacy == false;
    return _save([
      if (privacy != null)
        _part(
          SavedPart.privacy,
          () => _gateway.answerPrivacy(
            _key.appointmentId,
            accepted: privacy,
            guardian: state.guardian,
          ),
        ),
      if (photos != null && !rejected)
        _part(
          SavedPart.photos,
          () => _gateway.answerPhotos(
            _key.appointmentId,
            accepted: photos,
            guardian: state.guardian,
          ),
        ),
      if (!rejected)
        for (final MapEntry(key: permission, value: accepted)
            in optional.entries)
          _part(
            SavedPart.ofOptional(permission),
            () => _gateway.answerOptional(
              _key.appointmentId,
              permission,
              accepted: accepted,
              guardian: state.guardian,
            ),
          ),
    ], ends: rejected);
  }

  /// Confirma que nada ha cambiado en su salud, con las respuestas a las preguntas de sus
  /// tratamientos de hoy. No pide firma: se guarda ya.
  Future<void> confirmQuestionnaire(
    Map<String, Map<String, String>> treatments,
  ) => _save([
    _part(
      SavedPart.questionnaire,
      () => _gateway.confirmQuestionnaire(
        _key.appointmentId,
        treatments: treatments,
      ),
    ),
  ]);

  /// Tenía un cuestionario vigente pero algo ha cambiado: lo rellena de nuevo, y entonces
  /// lo firma al final.
  void refillQuestionnaire() {
    if (state.step is QuestionnaireStep && !state.busy) {
      state = state.copyWith(refilling: true, failure: null);
    }
  }

  /// Ha rellenado el cuestionario entero. Sus respuestas esperan a la firma del final.
  void keepAnswers(QuestionnaireAnswers answers) {
    if (state.step is QuestionnaireStep && !state.busy) {
      state = state.copyWith(
        answers: answers,
        index: state.index + 1,
        failure: null,
      );
    }
  }

  /// Antes de firmar quiere cambiar alguna respuesta: vuelve al cuestionario, con lo que
  /// respondió puesto. Si el cuestionario ya está guardado, no hay nada que cambiar.
  void reviseAnswers() {
    final step = state.step;
    if (step is SignStep &&
        step.questionnaire &&
        !state.busy &&
        !state.saved.contains(SavedPart.questionnaire)) {
      state = state.copyWith(index: state.index - 1, failure: null);
    }
  }

  /// Firma todo lo que tiene delante: la misma firma se guarda con el cuestionario, si lo
  /// ha rellenado, y con el consentimiento de cada servicio. Si es menor de edad,
  /// [guardianSignature] es la firma de quien la acompaña.
  Future<void> sign(Uint8List signature, {Uint8List? guardianSignature}) {
    final step = state.step;
    if (step is! SignStep) {
      return Future.value();
    }
    final answers = state.answers;
    return _save([
      if (step.questionnaire && answers != null)
        _part(
          SavedPart.questionnaire,
          () => _gateway.submitQuestionnaire(
            _key.appointmentId,
            answers: answers.general,
            treatments: answers.treatments,
            signature: signature,
            guardian: state.guardian,
            guardianSignature: guardianSignature,
          ),
        ),
      for (final consent in step.consents)
        _consent(
          consent,
          () => _gateway.signConsent(
            _key.appointmentId,
            consent.lineId,
            signature: signature,
            guardian: state.guardian,
            guardianSignature: guardianSignature,
          ),
        ),
    ]);
  }

  Future<void> _load() async {
    try {
      final visit = await _gateway.load(
        appointmentId: _key.appointmentId,
        clientId: _key.clientId,
      );
      if (ref.mounted) {
        state = ClientModeState(visit: visit);
      }
    } on ClientModeFailure catch (failure) {
      if (ref.mounted) {
        state = ClientModeState(failure: failure);
      }
    }
  }

  _Saving _part(SavedPart part, Future<void> Function() save) => (
    done: () => state.saved.contains(part),
    save: save,
    saved: () => state.copyWith(saved: {...state.saved, part}, failure: null),
  );

  _Saving _consent(ConsentDocument consent, Future<void> Function() save) => (
    done: () => state.signedConsents.contains(consent.lineId),
    save: save,
    saved: () => state.copyWith(
      signedConsents: {...state.signedConsents, consent.lineId},
      failure: null,
    ),
  );

  /// Guarda, en orden, lo que la clienta acaba de responder o firmar y pasa a la pantalla
  /// siguiente, o da por acabado el modo clienta si [ends].
  ///
  /// Si algo falla se queda donde está. Lo que ya había entrado queda apuntado y, al
  /// reintentar, no se repite.
  Future<void> _save(List<_Saving> savings, {bool ends = false}) async {
    if (state.busy || state.step == null) {
      return;
    }
    state = state.copyWith(busy: true, failure: null);
    for (final saving in savings) {
      if (saving.done()) {
        continue;
      }
      try {
        await saving.save();
      } on ClientModeFailure catch (failure) {
        // Si ya estaba resuelto no hay nada que repetir: se da por guardado.
        if (failure.reason != ClientModeFailureReason.alreadyResolved) {
          if (ref.mounted) {
            state = state.copyWith(busy: false, failure: failure);
          }
          return;
        }
      }
      if (!ref.mounted) {
        return;
      }
      state = saving.saved();
    }
    state = state.copyWith(
      busy: false,
      index: ends ? null : state.index + 1,
      ended: ends,
      failure: null,
    );
  }
}
