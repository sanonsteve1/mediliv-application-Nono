import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediliv/main.dart';

void main() {
  testWidgets('Mediliv démarre sur le splash', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MedilivApp()));
    expect(find.textContaining('Medi'), findsWidgets);
  });
}
