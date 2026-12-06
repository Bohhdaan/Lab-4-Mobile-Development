import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rewear/main.dart';
import 'package:rewear/models/swap_offer.dart';
import 'package:rewear/screens/listing_details_screen.dart';
import 'package:rewear/services/app_state.dart';

Future<void> startApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const ReWearApp());
  await tester.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> chooseDropdown(WidgetTester tester, String label, String value) async {
  await tapVisible(tester, find.widgetWithText(DropdownButtonFormField<String>, label));
  await tester.tap(find.text(value).last);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await appState.resetDemoData();
  });

  testWidgets('app starts with demo data and all tabs open', (tester) async {
    await startApp(tester);

    expect(find.text('ReWear'), findsOneWidget);
    expect(find.text('Featured'), findsOneWidget);
    expect(appState.items.length, 21);

    await tester.tap(find.text('Explore').last);
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsOneWidget);

    await tester.tap(find.text('Sell'));
    await tester.pumpAndSettle();
    expect(find.text('Sell an item'), findsOneWidget);

    await tester.tap(find.text('Favorites').last);
    await tester.pumpAndSettle();
    expect(find.text('Vintage Carhartt Detroit Jacket'), findsOneWidget);

    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    expect(find.text('@anna_rewear'), findsOneWidget);
    expect(find.text('My Swap Offers'), findsOneWidget);
  });

  testWidgets('explore search and category filter work', (tester) async {
    await startApp(tester);
    await tester.tap(find.text('Explore').last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).last, 'carhartt');
    await tester.pumpAndSettle();
    expect(find.text('1 item'), findsOneWidget);
    expect(find.text('Vintage Carhartt Detroit Jacket'), findsWidgets);

    await tester.enterText(find.byType(TextField).last, '');
    await tester.tap(find.widgetWithText(ChoiceChip, 'Sneakers'));
    await tester.pumpAndSettle();
    final sneakers = appState.marketItems.where((i) => i.category == 'Sneakers').length;
    expect(find.text('$sneakers items'), findsOneWidget);
  });

  testWidgets('create listing with validation', (tester) async {
    await startApp(tester);
    await tester.tap(find.text('Sell'));
    await tester.pumpAndSettle();

    await tapVisible(tester, find.text('Publish listing'));
    expect(find.text('Title cannot be empty'), findsOneWidget);
    expect(find.text('Enter a valid price'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Listing title *'), 'Test Denim Jacket');
    await tester.enterText(find.widgetWithText(TextFormField, 'Brand *'), 'Wrangler');
    await chooseDropdown(tester, 'Category *', 'Jackets');
    await chooseDropdown(tester, 'Size *', 'XL');
    await chooseDropdown(tester, 'Condition *', 'Good');
    await tester.enterText(find.widgetWithText(TextFormField, 'Price *'), 'abc');
    await tapVisible(tester, find.text('Publish listing'));
    expect(find.text('Enter a valid price'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Price *'), '99');
    await tapVisible(tester, find.text('Publish listing'));

    final created = appState.myItems.firstWhere((i) => i.title == 'Test Denim Jacket');
    expect(created.price, 99);
    expect(created.size, 'XL');
    expect(appState.marketItems.first.id, created.id);
    // Back on Home, the new item is in "Recently added"
    expect(find.text('Test Denim Jacket'), findsWidgets);
  });

  testWidgets('edit, mark as sold and delete a listing', (tester) async {
    await startApp(tester);
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('My Listings'));
    await tester.pumpAndSettle();

    // Edit "Basic White T-shirt"
    final tile = find.ancestor(
        of: find.text('Basic White T-shirt'), matching: find.byType(Card));
    await tester.tap(find.descendant(of: tile, matching: find.byType(PopupMenuButton<String>)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Listing title *'), 'Edited White Tee');
    await tapVisible(tester, find.text('Save changes'));
    expect(find.text('Edited White Tee'), findsOneWidget);
    expect(appState.getItem('m1')!.title, 'Edited White Tee');

    // Mark as sold
    final edited = find.ancestor(of: find.text('Edited White Tee'), matching: find.byType(Card));
    await tester.tap(find.descendant(of: edited, matching: find.byType(PopupMenuButton<String>)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark as sold'));
    await tester.pumpAndSettle();
    expect(appState.getItem('m1')!.isSold, true);

    // Delete
    await tester.tap(find.descendant(of: edited, matching: find.byType(PopupMenuButton<String>)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(appState.getItem('m1'), isNull);
    expect(find.text('Edited White Tee'), findsNothing);
  });

  testWidgets('favorites can be added and removed', (tester) async {
    await startApp(tester);
    await tester.tap(find.text('Favorites').last);
    await tester.pumpAndSettle();
    final before = appState.favoriteIds.length;

    await tester.tap(find.byTooltip('Remove from favorites').first);
    await tester.pumpAndSettle();
    expect(appState.favoriteIds.length, before - 1);

    await appState.toggleFavorite('s2');
    await tester.pumpAndSettle();
    expect(find.text('Nike Club Fleece Hoodie'), findsOneWidget);

    for (final id in [...appState.favoriteIds]) {
      await appState.toggleFavorite(id);
    }
    await tester.pumpAndSettle();
    expect(find.text('No favorites yet'), findsOneWidget);
  });

  testWidgets('propose a swap from listing details', (tester) async {
    await startApp(tester);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
    navigator.push(MaterialPageRoute(builder: (_) => const ListingDetailsScreen(itemId: 's1')));
    await tester.pumpAndSettle();

    await tapVisible(tester, find.text('Propose swap'));
    expect(find.text('Choose one of your items to offer'), findsOneWidget);

    await tester.tap(find.text('Relaxed Joggers'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm proposal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    final offer = appState.swapOffers.firstWhere((o) => o.requestedItemId == 's1');
    expect(offer.offeredItemId, 'm3');
    expect(offer.status, SwapStatus.pending);
    expect(find.text('Swap already proposed'), findsOneWidget);
  });

  test('data persists after reloading from SharedPreferences', () async {
    await appState.toggleFavorite('s10');
    await appState.setSold(appState.getItem('m2')!, true);
    await appState.proposeSwap(
      offered: appState.getItem('m1')!,
      requested: appState.getItem('s3')!,
    );
    await appState.updateSettings(username: 'new_name');

    final reloaded = AppState();
    await reloaded.load();
    expect(reloaded.items.length, appState.items.length);
    expect(reloaded.isFavorite('s10'), true);
    expect(reloaded.getItem('m2')!.isSold, true);
    expect(reloaded.swapOffers.length, 4);
    expect(reloaded.username, 'new_name');
  });
}
