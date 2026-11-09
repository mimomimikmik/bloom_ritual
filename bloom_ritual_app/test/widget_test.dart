import 'package:flutter_test/flutter_test.dart';
import 'package:bloom_ritual_app/main.dart';
import 'package:bloom_ritual_app/providers/bloom_provider.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('BloomApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => BloomProvider()),
        ],
        child: const BloomApp(hasCompletedOnboarding: true),
      ),
    );
    await tester.pump();
    expect(find.text('Bloom Sanctuary'), findsOneWidget);
  });
}
