import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../core/theme.dart';
import '../data/app_state.dart';
import '../data/catalogue.dart';
import 'common.dart';
import '../widgets/widgets.dart';

/// Kalam Reader — the core screen (v6 §7, v7 §7).
/// Couplets centred (v7 lib wins over the brief's right-align); band
/// numbers from the source; wording preserved exactly.
class ReaderScreen extends StatefulWidget {
  final String kalamId;
  const ReaderScreen({super.key, required this.kalamId});

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  final ScrollController _scroll = ScrollController();
  double _progress = 0;
  late int _fontStep;
  late ReaderTheme _readerTheme;
  late bool _textOnly;
  bool _chromeVisible = true;
  bool _initialized = false;

  @override
  @override
  void initState() {
    super.initState();
    // State is read lazily in didChangeDependencies (inherited widgets
    // cannot be read in initState).
    _fontStep = 2;
    _readerTheme = ReaderTheme.light;
    _textOnly = false;
    _scroll.addListener(() {
      if (!_scroll.hasClients) return;
      final max = _scroll.position.maxScrollExtent;
      setState(() {
        _progress = max <= 0 ? 0 : (_scroll.offset / max).clamp(0.0, 1.0);
      });
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final state = AppStateScope.of(context);
    _fontStep = state.fontStep;
    _readerTheme = state.readerTheme;
    _textOnly = state.textOnlyDefault;
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  ReaderColors get _rc => switch (_readerTheme) {
        ReaderTheme.light => ReaderColors.light,
        ReaderTheme.dark => ReaderColors.dark,
        ReaderTheme.sepia => ReaderColors.sepia,
      };

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final kalam = state.catalogue.byId(widget.kalamId);
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    if (kalam == null || kalam.locked) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.menu_book_outlined,
          title: 'یہ کلام اب دستیاب نہیں ہے',
          subtitle: '',
          buttonLabel: 'واپس جائیں',
          onButton: () => Navigator.of(context).pop(),
        ),
      );
    }
    final qist = state.catalogue.qistById(kalam.qistId);
    final sherSize = sherFontSteps[_fontStep];
    final isFav = state.isFavourite(kalam.id);

    return Scaffold(
      backgroundColor: _rc.bg,
      appBar: AppBar(
        backgroundColor: _rc.bg,
        foregroundColor: _rc.text,
        title: Text(kalam.title, style: AppText.urdu(_rc.text, 17, height: 1.7)),
        actions: [
          IconButton(
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: isFav ? Colors.red : _rc.muted,
            ),
            tooltip: isFav ? 'پسندیدہ سے ہٹائیں' : 'پسندیدہ میں شامل کریں',
            onPressed: () => state.toggleFavourite(kalam.id),
          ),
          IconButton(
            icon: const Icon(Icons.text_fields_outlined),
            tooltip: 'مطالعہ کی ترتیبات',
            onPressed: () => _showReadingSettings(context, state),
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: 'شیئر کریں',
            onPressed: () => _shareKalam(kalam),
          ),
        ],
      ),
      body: Column(
        children: [
          // 3 dp scroll-progress bar (v7).
          LinearProgressIndicator(
            value: _progress,
            minHeight: 3,
            backgroundColor: c.border,
            valueColor: AlwaysStoppedAnimation<Color>(c.primary),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () {
                if (_textOnly) setState(() => _chromeVisible = !_chromeVisible);
              },
              child: SingleChildScrollView(
                controller: _scroll,
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (!_textOnly || _chromeVisible) ...[
                          _QuickBar(
                            fontStep: _fontStep,
                            readerTheme: _readerTheme,
                            onFontStep: (step) async {
                              setState(() => _fontStep = step);
                              await state.setFontStep(step);
                            },
                            onTheme: (theme) async {
                              setState(() => _readerTheme = theme);
                              await state.setReaderTheme(theme);
                            },
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              VerificationBadge(status: kalam.status),
                              const SizedBox(width: 8),
                              Text(
                                qist.title,
                                style: AppText.ui(_rc.muted, 11),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            kalam.title,
                            textAlign: TextAlign.center,
                            style: AppText.urdu(_rc.text, 26, height: 1.8),
                          ),
                          Text(
                            'ڈاکٹر محمد اشرف آصف جلالی',
                            style: AppText.ui(c.goldDark, 14),
                          ),
                          if (kalam.language == 'pa') ...[
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: c.border),
                              ),
                              child: Text('پنجابی',
                                  style: AppText.ui(_rc.muted, 11)),
                            ),
                          ],
                          if (kalam.occasionNote != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              kalam.occasionNote!,
                              textAlign: TextAlign.center,
                              style: AppText.urdu(_rc.muted, 13, height: 1.9),
                            ),
                            const SizedBox(height: 8),
                            Divider(color: c.border, height: 1),
                          ],
                        ],
                        const SizedBox(height: 8),
                        ..._buildShers(context, kalam, sherSize),
                        if (kalam.isIncomplete) ...[
                          const SizedBox(height: 16),
                          Divider(color: c.border, height: 1),
                          const SizedBox(height: 8),
                          Text(
                            'نامکمل کلام — بقیہ اشعار دستیاب نہیں',
                            textAlign: TextAlign.center,
                            style: AppText.urdu(_rc.muted, 14, height: 1.8),
                          ),
                        ],
                        if (!_textOnly || _chromeVisible) ...[
                          const SizedBox(height: 20),
                          Text(
                            'تمت بالخير',
                            textAlign: TextAlign.center,
                            style: AppText.urdu(c.goldDark, 16, height: 1.8),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'ماخذ: ${kalam.sourceBook ?? 'دیوان صدائے قفس'}'
                            '${kalam.sourceSilsila != null ? '، ${kalam.sourceSilsila}' : ''}',
                            textAlign: TextAlign.center,
                            style: AppText.ui(_rc.muted, 12),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'تصدیق شدہ ماخذ · غلطی کی اطلاع دیں',
                            textAlign: TextAlign.center,
                            style: AppText.ui(_rc.muted, 11),
                          ),
                          const SizedBox(height: 32),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildShers(BuildContext context, Kalam kalam, double size) {
    final widgets = <Widget>[];
    int? currentBand;
    for (final sher in kalam.shers) {
      if (sher.band != null && sher.band != currentBand) {
        currentBand = sher.band;
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: Text(
              currentBand.toString().padLeft(2, '0'),
              style: AppText.ui(_rc.muted, 12),
            ),
          ),
        );
      }
      widgets.add(
        GestureDetector(
          onLongPress: () => _showSherActions(context, kalam, sher),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              children: [
                Text(
                  sher.misra1,
                  textAlign: TextAlign.center,
                  style: AppText.urdu(_rc.text, size, height: 1.9),
                ),
                if (sher.misra2 != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    sher.misra2!,
                    textAlign: TextAlign.center,
                    style: AppText.urdu(_rc.text, size, height: 1.9),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
      // Bayt divider: gold hairlines + ٭ (v7).
      widgets.add(
        Row(
          children: [
            const Expanded(child: Divider(height: 1)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text('٭', style: TextStyle(color: _rc.muted, fontSize: 12)),
            ),
            const Expanded(child: Divider(height: 1)),
          ],
        ),
      );
    }
    return widgets;
  }

  Future<void> _showReadingSettings(BuildContext context, AppState state) async {
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheet) => Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('مطالعہ کی ترتیبات',
                    style: AppText.urdu(c.text, 18, height: 1.7)),
                const SizedBox(height: 16),
                Text('فونٹ کا سائز', style: AppText.ui(c.secondary, 13)),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.text_decrease),
                      onPressed: _fontStep > 0
                          ? () async {
                              setState(() => _fontStep--);
                              setSheet(() {});
                              await state.setFontStep(_fontStep);
                            }
                          : null,
                    ),
                    Expanded(
                      child: Slider(
                        value: _fontStep.toDouble(),
                        min: 0,
                        max: 4,
                        divisions: 4,
                        label: '${sherFontSteps[_fontStep].round()}',
                        onChanged: (v) async {
                          setState(() => _fontStep = v.round());
                          setSheet(() {});
                          await state.setFontStep(_fontStep);
                        },
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.text_increase),
                      onPressed: _fontStep < 4
                          ? () async {
                              setState(() => _fontStep++);
                              setSheet(() {});
                              await state.setFontStep(_fontStep);
                            }
                          : null,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('مطالعہ کا رنگ', style: AppText.ui(c.secondary, 13)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _ThemePill(
                      label: 'روشن',
                      selected: _readerTheme == ReaderTheme.light,
                      onTap: () async {
                        setState(() => _readerTheme = ReaderTheme.light);
                        setSheet(() {});
                        await state.setReaderTheme(ReaderTheme.light);
                      },
                    ),
                    const SizedBox(width: 8),
                    _ThemePill(
                      label: 'کتابی',
                      selected: _readerTheme == ReaderTheme.sepia,
                      onTap: () async {
                        setState(() => _readerTheme = ReaderTheme.sepia);
                        setSheet(() {});
                        await state.setReaderTheme(ReaderTheme.sepia);
                      },
                    ),
                    const SizedBox(width: 8),
                    _ThemePill(
                      label: 'تاریک',
                      selected: _readerTheme == ReaderTheme.dark,
                      onTap: () async {
                        setState(() => _readerTheme = ReaderTheme.dark);
                        setSheet(() {});
                        await state.setReaderTheme(ReaderTheme.dark);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('صرف متن', style: AppText.ui(c.text, 14)),
                  subtitle: Text(
                    'اضافی معلومات چھپائیں',
                    style: AppText.ui(c.secondary, 12),
                  ),
                  value: _textOnly,
                  onChanged: (v) async {
                    setState(() {
                      _textOnly = v;
                      _chromeVisible = true;
                    });
                    setSheet(() {});
                    await state.setTextOnlyDefault(v);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showSherActions(
      BuildContext context, Kalam kalam, Sher sher) async {
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    final state = AppStateScope.of(context);
    final isFav = state.isFavourite(kalam.id);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.copy_outlined),
              title: Text('شعر کاپی کریں', style: AppText.ui(c.text, 15)),
              onTap: () async {
                Navigator.of(context).pop();
                await Clipboard.setData(ClipboardData(text: _sherCopy(kalam, sher)));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('شعر کاپی ہو گیا')),
                  );
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.share_outlined),
              title: Text('شعر شیئر کریں', style: AppText.ui(c.text, 15)),
              onTap: () async {
                Navigator.of(context).pop();
                await Share.share(_sherCopy(kalam, sher));
              },
            ),
            ListTile(
              leading: const Icon(Icons.image_outlined),
              title:
                  Text('تصویر کی صورت میں شیئر کریں', style: AppText.ui(c.text, 15)),
              onTap: () {
                Navigator.of(context).pop();
                _showShareCardPreview(context, kalam, sher);
              },
            ),
            ListTile(
              leading: Icon(
                isFav ? Icons.favorite : Icons.favorite_border,
                color: isFav ? Colors.red : null,
              ),
              title: Text(
                isFav ? 'پسندیدہ سے ہٹائیں' : 'پسندیدہ میں شامل کریں',
                style: AppText.ui(c.text, 15),
              ),
              onTap: () async {
                Navigator.of(context).pop();
                await state.toggleFavourite(kalam.id);
              },
            ),
          ],
        ),
      ),
    );
  }

  String _sherCopy(Kalam kalam, Sher sher) =>
      '${sher.text}\n— ${kalam.title}، ڈاکٹر محمد اشرف آصف جلالی (دیوانِ آصف)';

  Future<void> _shareKalam(Kalam kalam) async {
    final buffer = StringBuffer('${kalam.title}\n');
    for (final s in kalam.shers) {
      buffer.writeln(s.text);
    }
    buffer.writeln('— ڈاکٹر محمد اشرف آصف جلالی (دیوانِ آصف)');
    await Share.share(buffer.toString());
  }

  Future<void> _showShareCardPreview(
      BuildContext context, Kalam kalam, Sher sher) async {
    final boundaryKey = GlobalKey();
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        content: RepaintBoundary(
          key: boundaryKey,
          child: _ShareCard(kalam: kalam, sher: sher),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('بند کریں'),
          ),
          FilledButton(
            onPressed: () async {
              final boundary = boundaryKey.currentContext
                  ?.findRenderObject() as RenderRepaintBoundary?;
              if (boundary == null) return;
              final image = await boundary.toImage(pixelRatio: 2);
              final bytes =
                  await image.toByteData(format: ui.ImageByteFormat.png);
              if (bytes == null) return;
              final data = Uint8List.view(bytes.buffer);
              if (context.mounted) Navigator.of(context).pop();
              await Share.shareXFiles(
                [
                  XFile.fromData(
                    data,
                    name: 'sher.png',
                    mimeType: 'image/png',
                  ),
                ],
                text: _sherCopy(kalam, sher),
              );
            },
            child: const Text('شیئر کریں'),
          ),
        ],
      ),
    );
  }
}

/// Quick bar under the AppBar (v7): A−/A/A+ steppers + theme pills.
class _QuickBar extends StatelessWidget {
  final int fontStep;
  final ReaderTheme readerTheme;
  final ValueChanged<int> onFontStep;
  final ValueChanged<ReaderTheme> onTheme;
  const _QuickBar({
    required this.fontStep,
    required this.readerTheme,
    required this.onFontStep,
    required this.onTheme,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              _StepperButton(
                label: 'A−',
                enabled: fontStep > 0,
                onTap: () => onFontStep(fontStep - 1),
              ),
              _StepperButton(
                label: 'A',
                enabled: fontStep != 2,
                onTap: () => onFontStep(2),
              ),
              _StepperButton(
                label: 'A+',
                enabled: fontStep < 4,
                onTap: () => onFontStep(fontStep + 1),
              ),
            ],
          ),
          Row(
            children: [
              _ThemePill(
                label: 'روشن',
                selected: readerTheme == ReaderTheme.light,
                onTap: () => onTheme(ReaderTheme.light),
              ),
              const SizedBox(width: 6),
              _ThemePill(
                label: 'کتابی',
                selected: readerTheme == ReaderTheme.sepia,
                onTap: () => onTheme(ReaderTheme.sepia),
              ),
              const SizedBox(width: 6),
              _ThemePill(
                label: 'تاریک',
                selected: readerTheme == ReaderTheme.dark,
                onTap: () => onTheme(ReaderTheme.dark),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback onTap;
  const _StepperButton({
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(
          label,
          style: AppText.latin(
            enabled ? c.text : c.muted,
            15,
          ),
        ),
      ),
    );
  }
}

class _ThemePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ThemePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? c.primary : c.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? c.primary : c.border),
        ),
        child: Text(
          label,
          style: AppText.ui(selected ? Colors.white : c.text, 12),
        ),
      ),
    );
  }
}

/// Share card (1080×1350 ratio, always light — v6 §7).
class _ShareCard extends StatelessWidget {
  final Kalam kalam;
  final Sher sher;
  const _ShareCard({required this.kalam, required this.sher});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFFDFBF7),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFB08D3C), width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            sher.misra1,
            textAlign: TextAlign.center,
            style: AppText.urdu(const Color(0xFF1E1B16), 20, height: 1.9),
          ),
          if (sher.misra2 != null) ...[
            const SizedBox(height: 8),
            Text(
              sher.misra2!,
              textAlign: TextAlign.center,
              style: AppText.urdu(const Color(0xFF1E1B16), 20, height: 1.9),
            ),
          ],
          const SizedBox(height: 16),
          const Divider(color: Color(0xFFB08D3C), height: 1),
          const SizedBox(height: 8),
          Text(
            kalam.title,
            textAlign: TextAlign.center,
            style: AppText.urdu(const Color(0xFF1E5B43), 15, height: 1.8),
          ),
          Text(
            'ڈاکٹر محمد اشرف آصف جلالی · دیوانِ آصف',
            textAlign: TextAlign.center,
            style: AppText.ui(const Color(0xFF6E675C), 11),
          ),
        ],
      ),
    );
  }
}
