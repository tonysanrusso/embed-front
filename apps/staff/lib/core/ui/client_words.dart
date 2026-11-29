import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';

/// Cómo llama el centro a quien atiende: clienta, cliente, paciente. Lleva lo que hace
/// falta para escribir con ello: singular, plural y género gramatical.
class ClientNoun {
  const ClientNoun({
    required this.singular,
    required this.plural,
    required this.feminine,
  });

  /// En minúsculas: «paciente».
  final String singular;
  final String plural;

  /// Género gramatical del nombre. El masculino hace de genérico.
  final bool feminine;

  @override
  bool operator ==(Object other) =>
      other is ClientNoun &&
      other.singular == singular &&
      other.plural == plural &&
      other.feminine == feminine;

  @override
  int get hashCode => Object.hash(singular, plural, feminine);
}

/// Pone al alcance de las pantallas la palabra con la que el centro llama a quien atiende.
class ClientNounScope extends InheritedWidget {
  const ClientNounScope({required this.noun, required super.child, super.key});

  final ClientNoun noun;

  @override
  bool updateShouldNotify(ClientNounScope oldWidget) => oldWidget.noun != noun;
}

/// Las formas con las que la app habla de la clientela del centro, ya concordadas con su
/// palabra: «Nueva clienta», «Ningún paciente», «los clientes».
///
/// Solo para hablar en general. Lo que se dice de una persona concreta se escribe sin
/// género, porque el centro no guarda el de cada persona.
class ClientWords {
  const ClientWords._(this._l10n, this._noun);

  /// Las del centro de quien tiene la sesión; sin sesión, las genéricas.
  factory ClientWords.of(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scope = context.dependOnInheritedWidgetOfExactType<ClientNounScope>();
    return ClientWords._(
      l10n,
      scope?.noun ??
          ClientNoun(
            singular: l10n.termGenericSingular,
            plural: l10n.termGenericPlural,
            feminine: false,
          ),
    );
  }

  final AppLocalizations _l10n;
  final ClientNoun _noun;

  String get _gender => _noun.feminine ? 'f' : 'm';

  /// «clienta».
  String get singular => _noun.singular;

  /// «clientas».
  String get plural => _noun.plural;

  /// «Clienta»: un título o el principio de una frase.
  String get singularTitle => sentence(_noun.singular);

  /// «Clientas».
  String get pluralTitle => sentence(_noun.plural);

  /// «la clienta», «el paciente».
  String get the => _l10n.termThe(_gender, _noun.singular);

  /// «las clientas», «los pacientes».
  String get thePlural => _l10n.termThePlural(_gender, _noun.plural);

  /// «una clienta», «un paciente».
  String get a => _l10n.termA(_gender, _noun.singular);

  /// «Nueva clienta», «Nuevo paciente».
  String get newOne => _l10n.termNew(_gender, _noun.singular);

  /// «ninguna clienta», «ningún paciente».
  String get none => _l10n.termNone(_gender, _noun.singular);

  /// Con la primera letra en mayúscula, para empezar una frase con una de estas formas.
  static String sentence(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
}
