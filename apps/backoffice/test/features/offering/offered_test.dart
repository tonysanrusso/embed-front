import 'package:embed_backoffice/features/offering/domain/model/center_type.dart';
import 'package:embed_backoffice/features/offering/domain/model/client_term.dart';
import 'package:embed_backoffice/features/offering/domain/model/offered.dart';
import 'package:embed_backoffice/features/offering/domain/model/reference_code.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('el código de algo nuevo', () {
    test(
      'sale de su nombre: sin acentos, en mayúsculas y con guiones bajos',
      () {
        expect(
          referenceCodeFor('Peluquería y barbería', const []),
          'PELUQUERIA_Y_BARBERIA',
        );
        expect(referenceCodeFor('  huésped ', const []), 'HUESPED');
        expect(
          referenceCodeFor('Uñas & pestañas (spa)', const []),
          'UNAS_PESTANAS_SPA',
        );
      },
    );

    test('empieza por letra y tiene al menos dos caracteres', () {
      expect(referenceCodeFor('24 horas', const []), 'X24_HORAS');
      expect(referenceCodeFor('A', const []), 'AX');
      expect(referenceCodeFor('···', const []), 'XX');
    });

    test('no repite uno que ya hay: guardaría encima de eso otro', () {
      expect(referenceCodeFor('Spa', const ['SPA']), 'SPA_2');
      expect(referenceCodeFor('spa', const ['SPA', 'SPA_2']), 'SPA_3');
    });

    test('no pasa de cuarenta caracteres, tampoco con el sufijo', () {
      final long = 'Centro de ${'muy ' * 12}larga denominación';

      final code = referenceCodeFor(long, const []);
      expect(code.length, 40);

      final second = referenceCodeFor(long, [code]);
      expect(second.length, 40);
      expect(second, endsWith('_2'));
      expect(second, isNot(code));
    });
  });

  group('el orden', () {
    CenterType type(String code, int order) => CenterType(
      code: code,
      order: order,
      data: CenterTypeData(name: code),
    );

    test('solo se toca lo que no está en su sitio', () {
      // Como están hoy en el servidor: 1, 2 y 4.
      final aesthetic = type('AESTHETIC', 1);
      final medical = type('MEDICAL', 2);
      final hair = type('HAIR', 4);

      // Subir la peluquería un puesto.
      expect(ordersFor([aesthetic, hair, medical]), {'HAIR': 2, 'MEDICAL': 3});
      // Tal como están solo hay que cerrar el hueco.
      expect(ordersFor([aesthetic, medical, hair]), {'HAIR': 3});
      expect(ordersFor([aesthetic, medical]), isEmpty);
    });
  });

  group('un término', () {
    test('se guarda sin espacios de más y en minúsculas', () {
      final term = const ClientTermData(
        singular: ' Huésped ',
        plural: 'HUÉSPEDES',
        feminine: false,
      ).normalized;

      expect(term.singular, 'huésped');
      expect(term.plural, 'huéspedes');
      expect(term.feminine, isFalse);
      expect(term.active, isTrue);
    });

    test('necesita su singular y su plural', () {
      ClientTermData term(String singular, String plural) =>
          ClientTermData(singular: singular, plural: plural, feminine: true);

      expect(term('clienta', 'clientas').valid, isTrue);
      expect(term('clienta', ' ').valid, isFalse);
      expect(term('', 'clientas').valid, isFalse);
    });
  });
}
