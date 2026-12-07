import 'package:embed_staff/features/cash/domain/model/payment_split.dart';
import 'package:embed_staff/features/cash/domain/model/sale.dart';
import 'package:embed_staff/features/cash/domain/model/sale_content.dart';
import 'package:embed_staff/features/cash/domain/model/sale_document.dart';
import 'package:flutter_test/flutter_test.dart';

/// Las cuentas y las reglas del cobro que no dependen de la pantalla.
void main() {
  group('el resto que se lleva el último método', () {
    test('es lo que se debe menos lo escrito, sin errores de céntimos', () {
      expect(restAfter(80, [50.5]), 29.5);
      expect(restAfter(0.3, [0.1, 0.1]), 0.1);
      expect(restAfter(100, const []), 100);
    });

    test('un importe sin escribir cuenta como cero', () {
      expect(restAfter(80, [null, 30]), 50);
    });

    test('sale negativo si lo escrito pasa de lo que se debe', () {
      expect(restAfter(80, [90]), -10);
    });
  });

  group('el saldo a favor que se puede usar', () {
    Sale sale({
      required double available,
      double applied = 0,
      double deposit = 0,
    }) => Sale(
      id: 'venta',
      clientId: 'clienta',
      currency: 'PEN',
      lines: const [],
      discount: null,
      discountTotal: 0,
      needsApproval: false,
      taxBase: 67.8,
      taxAmount: 12.2,
      total: 80,
      depositApplied: deposit,
      creditApplied: applied,
      availableCredit: available,
      balanceDue: 80 - deposit - applied,
      paid: false,
      changeGiven: 0,
    );

    test('es todo el que tiene si no llega a lo que debe', () {
      expect(sale(available: 30).usableCredit, 30);
    });

    test('no pasa de lo que queda por cobrar tras el adelanto', () {
      expect(sale(available: 200, deposit: 20).usableCredit, 60);
    });

    test('lo que ya usa en la venta sigue contando como usable', () {
      expect(sale(available: 200, applied: 80).usableCredit, 80);
    });
  });

  group('el contenido de una venta, que viaja entero con cada cambio', () {
    const sale = Sale(
      id: 'venta',
      clientId: 'clienta',
      currency: 'PEN',
      lines: [
        SaleLine(
          id: 'l1',
          description: 'Limpieza facial',
          total: 81,
          discounted: 19,
          appointmentLineId: 'linea-1',
          professionalId: 'carla',
          ownDiscount: 10,
        ),
        SaleLine(
          id: 'l2',
          description: 'Manicure',
          total: 45,
          discounted: 5,
          appointmentLineId: 'linea-2',
          professionalId: 'marta',
        ),
        SaleLine(
          id: 'l3',
          description: 'Sérum',
          total: 180,
          discounted: 20,
          productId: 'serum',
          professionalId: 'carla',
          quantity: 2,
        ),
      ],
      discount: SaleDiscount.percent(10),
      discountTotal: 44,
      needsApproval: false,
      taxBase: 259.32,
      taxAmount: 46.68,
      total: 306,
      depositApplied: 0,
      creditApplied: 25,
      availableCredit: 40,
      balanceDue: 281,
      paid: false,
      changeGiven: 0,
      notes: 'Clienta habitual',
    );

    test('una línea enseña lo que valía antes de los descuentos', () {
      expect(sale.lines.first.gross, 100);
      expect(sale.lines.last.gross, 200);
    });

    test('sale de la venta tal como está, sin perder nada', () {
      final content = sale.content;
      expect(content.discount, const SaleDiscount.percent(10));
      expect(content.credit, 25);
      expect(content.notes, 'Clienta habitual');
      // El descuento propio de un servicio vuelve como importe; el que no tiene, no va.
      expect(content.serviceDiscounts, {
        'linea-1': const SaleDiscount.amount(10),
      });
      final product = content.products.single;
      expect(product.productId, 'serum');
      expect(product.quantity, 2);
      expect(product.professionalId, 'carla');
      expect(product.discount, isNull);
    });

    test('quién vendió un producto se apunta sin tocar el saldo, y se puede quitar', () {
      final withCredit = sale.content.withCredit(40);

      final byMarta = withCredit.withSeller('serum', 'marta');
      expect(byMarta.products.single.professionalId, 'marta');
      expect(byMarta.products.single.quantity, 2);
      // No cambia ningún importe: el saldo a favor que se usaba sigue puesto.
      expect(byMarta.credit, 40);
      expect(
        byMarta.withSeller('serum', null).products.single.professionalId,
        isNull,
      );

      // Uno nuevo nace vendido por quien se diga; sin decirlo, por nadie.
      expect(
        sale.content
            .withProduct('crema', 1, seller: 'carla')
            .products
            .last
            .professionalId,
        'carla',
      );
      expect(
        sale.content.withProduct('crema', 1).products.last.professionalId,
        isNull,
      );
      // Los servicios de esta venta los hicieron dos personas: no se da por hecho quién
      // vendió lo que se lleva.
      expect(sale.soleProfessionalId, isNull);
    });

    test('usar el saldo a favor no toca lo demás', () {
      final content = sale.content.withCredit(40);
      expect(content.credit, 40);
      expect(content.discount, const SaleDiscount.percent(10));
      expect(content.products, hasLength(1));
      expect(content.serviceDiscounts, hasLength(1));
      expect(content.notes, 'Clienta habitual');
    });

    test(
      'un producto se añade, cambia de cantidad y se quita, soltando el saldo',
      () {
        final added = sale.content.withProduct('crema', 1);
        expect(added.products.map((product) => product.productId), [
          'serum',
          'crema',
        ]);
        expect(added.credit, 0);
        expect(added.discount, const SaleDiscount.percent(10));
        expect(added.serviceDiscounts, hasLength(1));

        // Al cambiar la cantidad sigue constando quién lo vendió.
        final more = added.withProduct('serum', 3);
        expect(more.products.first.quantity, 3);
        expect(more.products.first.professionalId, 'carla');
        expect(more.products, hasLength(2));

        final removed = more.withProduct('serum', 0);
        expect(removed.products.single.productId, 'crema');
        // Quitar uno que no está no cambia nada.
        expect(removed.withProduct('serum', 0).products, hasLength(1));
      },
    );

    test('cambiar el descuento suelta el saldo, y nada más', () {
      final content = sale.content.withDiscount(null);
      expect(content.discount, isNull);
      expect(content.credit, 0);
      expect(content.products, hasLength(1));
      expect(content.serviceDiscounts, hasLength(1));
      expect(content.notes, 'Clienta habitual');
    });
  });

  group('lo que un comprobante pide de quien compra', () {
    const receipt = SaleDocumentType(
      code: 'BOLETA',
      name: 'Boleta de venta',
      requiresTaxpayer: false,
      identityAbove: 700,
      preferred: true,
    );
    const invoice = SaleDocumentType(
      code: 'FACTURA',
      name: 'Factura',
      requiresTaxpayer: true,
      identityAbove: null,
      preferred: false,
    );

    test(
      'una boleta no pide nada hasta su importe, y por encima el documento',
      () {
        expect(receipt.needFor(700), BuyerNeed.none);
        expect(receipt.needFor(700.01), BuyerNeed.identity);
      },
    );

    test('una factura pide siempre los datos de contribuyente', () {
      expect(invoice.needFor(10), BuyerNeed.taxpayer);
    });

    test('sale elegido el que el país propone y, si no lo hay, el primero', () {
      const both = DocumentOptions(types: [invoice, receipt], buyerTypes: []);
      const onlyInvoice = DocumentOptions(types: [invoice], buyerTypes: []);
      expect(both.preferred, receipt);
      expect(onlyInvoice.preferred, invoice);
      expect(
        const DocumentOptions(types: [], buyerTypes: []).preferred,
        isNull,
      );
    });

    test('a la factura solo le valen documentos de contribuyente', () {
      const options = DocumentOptions(
        types: [receipt, invoice],
        buyerTypes: [
          BuyerDocumentType(
            code: 'DNI',
            name: 'DNI',
            company: false,
            digitsOnly: true,
          ),
          BuyerDocumentType(
            code: 'RUC',
            name: 'RUC',
            company: true,
            digitsOnly: true,
          ),
        ],
      );
      expect(options.buyerTypesFor(BuyerNeed.taxpayer).single.code, 'RUC');
      expect(options.buyerTypesFor(BuyerNeed.identity).single.code, 'DNI');
      expect(options.buyerTypesFor(BuyerNeed.none).single.code, 'DNI');
    });

    test('quien compra cubre lo pedido según lo que se sabe de ella', () {
      const nobody = Buyer();
      const named = Buyer(name: 'Ana');
      const withId = Buyer(documentType: 'DNI', documentNumber: '12345678');
      const company = Buyer(
        documentType: 'RUC',
        documentNumber: '20123456789',
        name: 'Acme SAC',
      );
      expect(nobody.blank, isTrue);
      expect(named.blank, isFalse);
      expect(nobody.covers(BuyerNeed.none), isTrue);
      expect(named.covers(BuyerNeed.identity), isFalse);
      expect(withId.covers(BuyerNeed.identity), isTrue);
      expect(withId.covers(BuyerNeed.taxpayer), isFalse);
      expect(company.covers(BuyerNeed.taxpayer), isTrue);
      // Un número sin su tipo no identifica a nadie.
      expect(const Buyer(documentNumber: '123').identified, isFalse);
    });
  });
}
