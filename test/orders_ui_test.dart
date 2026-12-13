import 'package:fatla/src/orders/clothing_order.dart';
import 'package:fatla/src/orders/clothing_item.dart';
import 'package:fatla/src/orders/customer_profile.dart';
import 'package:fatla/src/orders/customer_settings_screen.dart';
import 'package:fatla/src/orders/widgets/order_card.dart';
import 'package:fatla/src/orders/widgets/order_item_section.dart';
import 'package:fatla/src/orders/widgets/orders_dashboard_header.dart';
import 'package:fatla/src/orders/widgets/orders_list.dart';
import 'package:fatla/src/orders/widgets/new_order_sheet.dart';
import 'package:fatla/src/orders/widgets/tailor_customers_list.dart';
import 'package:fatla/src/orders/orders_section.dart';
import 'package:fatla/src/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('item completion card fits a narrow dark screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final order = ClothingOrder(
      id: 'narrow-order',
      customerName: 'عميل',
      customerNumber: 5,
      itemName: 'بنطلون يحتاج تقصير وتعديل الخصر',
      details: 'تفاصيل تعديل طويلة تظهر بدون قص النص',
      status: 'in_progress',
      createdAt: DateTime.utc(2026, 12, 13),
    );
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
        child: MaterialApp(
          theme: buildFatlaTheme(brightness: Brightness.dark),
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: OrderItemSection(
                order: order,
                item: order.displayItems.single,
                index: 0,
                onCompletionChanged: (_) async {},
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('تحديد كمكتملة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tailor marks each item complete and can undo it', (
    tester,
  ) async {
    final order = ClothingOrder(
      id: 'checklist-order',
      customerName: 'عميل',
      customerNumber: 1,
      itemName: 'قطعتان',
      details: '',
      status: 'in_progress',
      createdAt: DateTime.utc(2026, 12, 13),
      items: const [
        ClothingItem(id: 'shirt', name: 'قميص', details: 'تضييق'),
        ClothingItem(id: 'pants', name: 'بنطلون', details: 'تقصير'),
      ],
    );
    var currentOrder = order;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildFatlaTheme(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, update) => SingleChildScrollView(
              child: OrderCard(
                order: currentOrder,
                onItemCompletionChanged: (item, completed) async {
                  final ids = {...currentOrder.completedItemIds};
                  if (completed) {
                    ids.add(item.id);
                  } else {
                    ids.remove(item.id);
                  }
                  update(
                    () => currentOrder = currentOrder.copyWith(
                      completedItemIds: ids,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('القطع والتعديلات (2)'));
    await tester.pumpAndSettle();
    expect(find.text('0 من 2 مكتملة'), findsOneWidget);

    await tester.tap(find.text('تحديد كمكتملة').first);
    await tester.pumpAndSettle();
    expect(find.text('1 من 2 مكتملة'), findsOneWidget);
    expect(find.text('تم الإنجاز · اضغط للتراجع'), findsOneWidget);
    expect(find.byTooltip('كل القطع مكتملة'), findsNothing);

    await tester.ensureVisible(find.text('تحديد كمكتملة'));
    await tester.tap(find.text('تحديد كمكتملة'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('كل القطع مكتملة'), findsOneWidget);
    expect(find.text('2 من 2 مكتملة'), findsOneWidget);

    await tester.tap(find.text('تم الإنجاز · اضغط للتراجع').first);
    await tester.pumpAndSettle();
    expect(find.text('1 من 2 مكتملة'), findsOneWidget);
    expect(find.byTooltip('كل القطع مكتملة'), findsNothing);
  });

  testWidgets('tailor summary scrolls away with orders', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final orders = List.generate(
      12,
      (index) => ClothingOrder(
        id: '$index',
        customerName: 'عميل $index',
        customerNumber: index,
        itemName: 'قميص',
        details: '',
        status: 'pending',
        createdAt: DateTime.utc(2026, 12, 13),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OrdersList(
            leading: const SizedBox(height: 260, child: Text('الملخص')),
            showHeader: false,
            orders: orders,
            isTailor: true,
            isLoading: false,
            onRefresh: () async {},
          ),
        ),
      ),
    );

    expect(find.text('الملخص'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -800));
    await tester.pumpAndSettle();
    expect(find.text('الملخص'), findsNothing);
  });

  testWidgets('tailor summary scrolls away with customers', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final customers = List.generate(
      20,
      (index) => CustomerProfile(
        userId: '$index',
        customerNumber: index,
        displayName: 'عميل $index',
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TailorCustomersList(
            leading: const SizedBox(height: 260, child: Text('الملخص')),
            customers: customers,
            orders: const [],
            isLoading: false,
            isAuthorized: true,
            onRefresh: () async {},
            onCustomerSelected: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('الملخص'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -800));
    await tester.pumpAndSettle();
    expect(find.text('الملخص'), findsNothing);
  });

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
