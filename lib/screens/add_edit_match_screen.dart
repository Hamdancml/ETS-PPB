import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../models/game_match.dart';
import '../services/match_service.dart';
import '../services/notification_service.dart';
import '../utils/theme.dart';

class AddEditMatchScreen extends StatefulWidget {
  final GameMatch? existing;
  const AddEditMatchScreen({super.key, this.existing});

  @override
  State<AddEditMatchScreen> createState() => _AddEditMatchScreenState();
}

class _AddEditMatchScreenState extends State<AddEditMatchScreen> {
  final _formKey = GlobalKey<FormState>();
  final _gameCtrl = TextEditingController();
  final _heroCtrl = TextEditingController();
  final _killsCtrl = TextEditingController();
  final _deathsCtrl = TextEditingController();
  final _assistsCtrl = TextEditingController();
  final _durationCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  MatchResult _result = MatchResult.win;
  DateTime _playedAt = DateTime.now();
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _gameCtrl.text = e.gameTitle;
      _heroCtrl.text = e.heroOrAgent;
      _killsCtrl.text = e.kills.toString();
      _deathsCtrl.text = e.deaths.toString();
      _assistsCtrl.text = e.assists.toString();
      _durationCtrl.text = e.durationMinutes.toString();
      _notesCtrl.text = e.notes;
      _result = e.result;
      _playedAt = e.playedAt;
    }
  }

  @override
  void dispose() {
    _gameCtrl.dispose();
    _heroCtrl.dispose();
    _killsCtrl.dispose();
    _deathsCtrl.dispose();
    _assistsCtrl.dispose();
    _durationCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _playedAt,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      builder: (c, w) => Theme(
        data: Theme.of(c).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: kPrimaryColor,
            surface: kSurfaceColor,
          ),
        ),
        child: w!,
      ),
    );
    if (date == null) return;
    if (!mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_playedAt),
      builder: (c, w) => Theme(
        data: Theme.of(c).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: kPrimaryColor,
            surface: kSurfaceColor,
          ),
        ),
        child: w!,
      ),
    );
    if (time == null) return;
    setState(() {
      _playedAt =
          DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final uid = FirebaseAuth.instance.currentUser!.uid;
    final match = GameMatch(
      id: widget.existing?.id,
      userId: uid,
      gameTitle: _gameCtrl.text.trim(),
      heroOrAgent: _heroCtrl.text.trim(),
      result: _result,
      kills: int.tryParse(_killsCtrl.text) ?? 0,
      deaths: int.tryParse(_deathsCtrl.text) ?? 0,
      assists: int.tryParse(_assistsCtrl.text) ?? 0,
      durationMinutes: int.tryParse(_durationCtrl.text) ?? 0,
      playedAt: _playedAt,
      notes: _notesCtrl.text.trim(),
    );

    try {
      final service = MatchService();
      if (_isEdit) {
        await service.updateMatch(match);
      } else {
        await service.addMatch(match);
      }

      // Fire notification on successful save
      await NotificationService.showInstant(
        title: _isEdit ? '✏️ Match diperbarui' : '🎮 Match tersimpan!',
        body: '${match.gameTitle} · ${match.result.label} · '
            'KDA ${match.kda.toStringAsFixed(2)}',
      );

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Gagal menyimpan: $e'), backgroundColor: kLossColor),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'EDIT MATCH' : 'TAMBAH MATCH'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _gameCtrl,
              decoration: const InputDecoration(
                labelText: 'Game',
                hintText: 'Mobile Legends, Valorant, Dota 2, ...',
                prefixIcon: Icon(Icons.videogame_asset, color: kMutedColor),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _heroCtrl,
              decoration: const InputDecoration(
                labelText: 'Hero / Agent / Champion',
                hintText: 'Jett, Fanny, Invoker, ...',
                prefixIcon: Icon(Icons.person, color: kMutedColor),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 20),
            const Text('Hasil Match',
                style: TextStyle(color: kMutedColor, fontSize: 13)),
            const SizedBox(height: 8),
            SegmentedButton<MatchResult>(
              segments: const [
                ButtonSegment(
                    value: MatchResult.win,
                    label: Text('WIN'),
                    icon: Icon(Icons.emoji_events)),
                ButtonSegment(
                    value: MatchResult.loss,
                    label: Text('LOSS'),
                    icon: Icon(Icons.close)),
                ButtonSegment(
                    value: MatchResult.draw,
                    label: Text('DRAW'),
                    icon: Icon(Icons.remove)),
              ],
              selected: {_result},
              onSelectionChanged: (s) => setState(() => _result = s.first),
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return _result == MatchResult.win
                        ? kWinColor.withOpacity(0.25)
                        : _result == MatchResult.loss
                            ? kLossColor.withOpacity(0.25)
                            : kMutedColor.withOpacity(0.25);
                  }
                  return kSurfaceColor;
                }),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _killsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Kills'),
                    validator: _numericValidator,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _deathsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Deaths'),
                    validator: _numericValidator,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _assistsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Assists'),
                    validator: _numericValidator,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _durationCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Durasi (menit)',
                prefixIcon: Icon(Icons.timer, color: kMutedColor),
              ),
              validator: _numericValidator,
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _pickDateTime,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Waktu Bermain',
                  prefixIcon: Icon(Icons.calendar_today, color: kMutedColor),
                ),
                child: Text(
                  DateFormat('dd MMM yyyy, HH:mm').format(_playedAt),
                  style: const TextStyle(color: kTextColor, fontSize: 15),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                hintText: 'Strategi, lawan, evaluasi...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.save),
              label: Text(_isEdit ? 'UPDATE MATCH' : 'SIMPAN MATCH'),
            ),
          ],
        ),
      ),
    );
  }

  String? _numericValidator(String? v) {
    if (v == null || v.trim().isEmpty) return 'Wajib diisi';
    final n = int.tryParse(v);
    if (n == null || n < 0) return 'Harus angka ≥ 0';
    return null;
  }
}
