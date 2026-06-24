import 'package:flutter_test/flutter_test.dart';

import 'package:agrivision_farmer_mobile/main.dart';

void main() {
  testWidgets('shows AgriVision splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const AgriVisionFarmerApp());

    expect(find.text('AgriVision Farmer'), findsOneWidget);
    expect(find.text('Checking backend connection...'), findsOneWidget);
  });
}
