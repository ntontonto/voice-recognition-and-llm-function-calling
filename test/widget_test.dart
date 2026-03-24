import 'package:flutter_test/flutter_test.dart';

import 'package:voice_recognition_and_llm_function_calling/main.dart';

void main() {
  testWidgets('renders desktop verification UI', (WidgetTester tester) async {
    await tester.pumpWidget(const VoiceTimerLabApp());

    expect(find.text('Voice Timer Lab'), findsAtLeastNWidgets(1));
    expect(find.text('Mock transcription input'), findsOneWidget);
    expect(find.text('Input pipeline'), findsOneWidget);
    expect(find.text('Resolved intent'), findsOneWidget);
    expect(find.text('Timer state'), findsOneWidget);
  });
}
