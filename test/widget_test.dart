import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentune_path/components/tuning_meter.dart';

void main() {
  testWidgets('meter shows TIGHTEN when the note is flat', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: TuningMeter(
          note: 'E2',
          frequency: 81.5,
          cents: -19,
          pesan: '',
        ),
      ),
    ));

    expect(find.text('TIGHTEN'), findsOneWidget);
  });
}
