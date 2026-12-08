import 'package:fatla/src/orders/clothing_order.dart';
import 'package:fatla/src/orders/customer_profile.dart';
import 'package:fatla/src/orders/customer_settings_screen.dart';
import 'package:fatla/src/orders/widgets/order_card.dart';
import 'package:fatla/src/orders/widgets/orders_dashboard_header.dart';
import 'package:fatla/src/orders/widgets/orders_list.dart';
import 'package:fatla/src/orders/widgets/new_order_sheet.dart';
import 'package:fatla/src/orders/widgets/tailor_customers_list.dart';
import 'package:fatla/src/orders/orders_section.dart';
import 'package:fatla/src/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('tailor metrics open their matching sections', (tester) async {
    OrdersSection? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OrdersDashboardHeader(
            isTailor: true,
            total: 3,
            ready: 1,
            registeredCustomers: 2,
            onSectionSelected: (section) => selected = section,
          ),
        ),
      ),
    );

    await tester.tap(find.text('جاهز للاستلام  1'));
    expect(selected, OrdersSection.ready);
    await tester.tap(find.text('العملاء  2'));
    expect(selected, OrdersSection.customers);
    await tester.tap(find.text('كل الطلبات  3'));
    expect(selected, OrdersSection.all);
  });

  testWidgets('tailor customer list opens a customer with no orders', (
    tester,
  ) async {
    const customer = CustomerProfile(
      userId: 'customer-1',
      customerNumber: 7,
      displayName: 'أحمد',
    );
    CustomerProfile? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TailorCustomersList(
            customers: const [customer],
            orders: const [],
            isLoading: false,
            isAuthorized: true,
            onRefresh: () async {},
            onCustomerSelected: (profile) => selected = profile,
          ),
        ),
      ),
    );

    expect(find.text('رقم 7 · 0 طلبات'), findsOneWidget);
    await tester.tap(find.text('أحمد'));
    expect(selected, customer);
  });

  testWidgets('tailor order card fits a narrow phone with larger text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final order = ClothingOrder(
      id: '1',
      customerName: 'أحمد محمد عبد الرحمن',
      customerNumber: 123,
      itemName: 'بنطلون محتاج تعديل الطول',
      details: 'تقصير الرجلين مع الحفاظ على شكل الثنية الأصلية',
      status: 'in_progress',
      createdAt: DateTime.utc(2026, 11, 29),
    );

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
        child: MaterialApp(
          theme: buildFatlaTheme(),
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: SingleChildScrollView(
                child: OrderCard(order: order, showCustomer: true),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.textContaining('رقم 123'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('customer settings shows name and number on a narrow phone', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const profile = CustomerProfile(
      userId: 'customer-1',
      customerNumber: 42,
      displayName: 'عميل_ABCDEF123456',
    );

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
        child: MaterialApp(
          theme: buildFatlaTheme(),
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: CustomerSettingsScreen(
              profile: profile,
              onNameChanged: (name) async => profile,
            ),
          ),
        ),
      ),
    );

    expect(find.text('عميل_ABCDEF123456'), findsOneWidget);
    expect(find.text('42'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('customer can close a delivered order archived by tailor', (
    tester,
  ) async {
    final order = ClothingOrder(
      id: 'archived-order',
      customerName: 'عميل تجريبي',
      customerNumber: 1,
      itemName: 'قميص',
      details: '',
      status: 'delivered',
      createdAt: DateTime.utc(2026, 11, 29),
      tailorArchivedAt: DateTime.utc(2026, 11, 29),
    );
    var closed = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: buildFatlaTheme(),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: OrdersList(
              orders: [order],
              isTailor: false,
              isLoading: false,
              onRefresh: () async {},
              onClose: (_) => closed = true,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('إغلاق الطلب'));
    expect(closed, isTrue);
  });

  testWidgets('tailor can request deletion of a delivered archived order', (
    tester,
  ) async {
    final order = ClothingOrder(
      id: 'delivered-order',
      customerName: 'عميل تجريبي',
      customerNumber: 1,
      itemName: 'قميص',
      details: '',
      status: 'delivered',
      createdAt: DateTime.utc(2026, 11, 29),
      tailorArchivedAt: DateTime.utc(2026, 11, 29),
    );
    ClothingOrder? requestedDeletion;

    await tester.pumpWidget(
      MaterialApp(
        theme: buildFatlaTheme(),
        home: Scaffold(
          body: OrdersList(
            orders: [order],
            isTailor: true,
            isLoading: false,
            onRefresh: () async {},
            onDeleteForEveryone: (value) => requestedDeletion = value,
          ),
        ),
      ),
    );

    await tester.ensureVisible(find.text('حذف الطلب من عند الكل'));
    await tester.tap(find.text('حذف الطلب من عند الكل'));
    expect(requestedDeletion, order);
  });

  testWidgets('new order accepts multiple modification entries', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: buildFatlaTheme(),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(body: NewOrderSheet(onSubmit: (_) async {})),
        ),
      ),
    );

    await tester.tap(find.text('ضيف قطعة تانية'));
    await tester.pumpAndSettle();

    expect(find.text('قطعة 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
