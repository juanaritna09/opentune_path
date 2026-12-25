import 'package:material_ui/material_ui.dart';

import '../services/settings.dart';
import '../services/i18n.dart';

class CalibrationPage extends StatefulWidget {
  const CalibrationPage({super.key});

  @override
  State<CalibrationPage> createState() => _CalibrationPageState();
}

class _CalibrationPageState extends State<CalibrationPage> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _simpanKetikan() {
    final nilai = double.tryParse(_input.text.replaceAll(',', '.'));
    if (nilai == null || nilai < a4Min || nilai > a4Max) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t('a4Invalid'))),
      );
      return;
    }
    simpanA4(nilai);
    _input.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ValueListenableBuilder<double>(
        valueListenable: a4,
        builder: (context, nilai, _) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(t('a4Ref'), textAlign: TextAlign.center),
            Text(
              '${nilai.toStringAsFixed(1)} Hz',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w800),
            ),
            Row(
              children: [
                IconButton.filledTonal(
                  onPressed: () => simpanA4(nilai - 0.5),
                  icon: const Icon(Icons.remove),
                ),
                Expanded(
                  child: Slider(
                    min: a4Min,
                    max: a4Max,
                    divisions: 160,
                    value: nilai,
                    onChanged: (v) => a4.value = v,
                    onChangeEnd: simpanA4,
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: () => simpanA4(nilai + 0.5),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                for (final p in const [432.0, 440.0, 442.0])
                  ChoiceChip(
                    label: Text('${p.toInt()} Hz'),
                    selected: nilai == p,
                    onSelected: (_) => simpanA4(p),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _input,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: t('customValue'),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  onPressed: _simpanKetikan,
                  icon: const Icon(Icons.check),
                ),
              ),
              onSubmitted: (_) => _simpanKetikan(),
            ),
          ],
        ),
      ),
    );
  }
}
