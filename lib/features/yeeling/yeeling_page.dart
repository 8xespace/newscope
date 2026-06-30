import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const String _map1Chars = 'ABCDEFGH';
const String _map2Chars = 'STUVWXYZ';

final Random _rand = Random();

const Map<String, String> _fallbackHexagramNames = {
  'AS': '坤為地',
  'BS': '山地剝',
  'CS': '水地比',
  'DS': '風地觀',
  'ES': '雷地豫',
  'FS': '火地晉',
  'GS': '澤地萃',
  'HS': '天地否',
  'AT': '地山謙',
  'BT': '山地剝',
  'CT': '水山蹇',
  'DT': '風地觀',
  'ET': '雷山小過',
  'FT': '火山旅',
  'GT': '澤山咸',
  'HT': '天山遯',
  'AU': '地水師',
  'BU': '山水蒙',
  'CU': '坎為水',
  'DU': '風水渙',
  'EU': '雷水解',
  'FU': '火水未濟',
  'GU': '澤水困',
  'HU': '天水訟',
  'AV': '地風升',
  'BV': '山風蠱',
  'CV': '水風井',
  'DV': '巽為風',
  'EV': '雷風恆',
  'FV': '火風鼎',
  'GV': '澤風大過',
  'HV': '天風姤',
  'AW': '地雷復',
  'BW': '山雷頤',
  'CW': '水雷屯',
  'DW': '風雷益',
  'EW': '震為雷',
  'FW': '火雷噬嗑',
  'GW': '澤雷隨',
  'HW': '天雷無妄',
  'AX': '地火明夷',
  'BX': '山火賁',
  'CX': '水火既濟',
  'DX': '風火家人',
  'EX': '雷火豐',
  'FX': '離為火',
  'GX': '澤火革',
  'HX': '天火同人',
  'AY': '地澤臨',
  'BY': '山澤損',
  'CY': '水澤節',
  'DY': '風澤中孚',
  'EY': '雷澤歸妹',
  'FY': '火澤睽',
  'GY': '兌為澤',
  'HY': '天澤履',
  'AZ': '地天泰',
  'BZ': '山天大畜',
  'CZ': '水天需',
  'DZ': '風天小畜',
  'EZ': '雷天大壯',
  'FZ': '火天大有',
  'GZ': '澤天夬',
  'HZ': '乾為天',
};

class YeelingSecretPage extends StatefulWidget {
  const YeelingSecretPage({super.key});

  @override
  State<YeelingSecretPage> createState() => _YeelingSecretPageState();
}

class _YeelingSecretPageState extends State<YeelingSecretPage> {
  final TextEditingController _upper1 = TextEditingController();
  final TextEditingController _upper2 = TextEditingController();
  final TextEditingController _lower1 = TextEditingController();
  final TextEditingController _lower2 = TextEditingController();

  String? _upperImage;
  String? _lowerImage;
  String _upperSymbol = '';
  String _lowerSymbol = '';
  String _reading = '';
  bool _showGuide = true;
  bool _isAnimating = false;
  Map<String, String> _hexagramNames = _fallbackHexagramNames;

  @override
  void initState() {
    super.initState();
    _loadHexagramNames();
    _loadGuide();
  }

  @override
  void dispose() {
    _upper1.dispose();
    _upper2.dispose();
    _lower1.dispose();
    _lower2.dispose();
    super.dispose();
  }

  String _map1(int n) => _map1Chars[n.abs() % 8];
  String _map2(int n) => _map2Chars[n.abs() % 8];
  String _randomSymbol() =>
      '${_map1(_rand.nextInt(8))}${_map2(_rand.nextInt(8))}';
  String _hexagramName(String symbol) => _hexagramNames[symbol] ?? symbol;

  Future<void> _loadHexagramNames() async {
    try {
      final content = await rootBundle.loadString('assets/txt/index.txt');
      final matches =
          RegExp(r'"([A-H][S-Z])"\s*:\s*"([^"]+)"').allMatches(content);
      final parsed = {
        for (final match in matches) match.group(1)!: match.group(2)!,
      };

      if (!mounted || parsed.isEmpty) return;
      setState(() => _hexagramNames = parsed);
    } catch (_) {
      // Keep the built-in table if the asset is unavailable.
    }
  }

  Future<void> _loadGuide() async {
    const candidates = [
      'assets/txt/Yeeling_readme.txt',
      'assets/txt/use.txt',
    ];

    for (final path in candidates) {
      try {
        final content = await rootBundle.loadString(path);
        if (!mounted) return;
        setState(() => _reading = content);
        return;
      } catch (_) {
        // Try the next bundled guide file.
      }
    }

    if (!mounted) return;
    setState(() => _reading = '請先完成上卦與下卦，再按下「解讀爻辭」。');
  }

  Future<void> _animateImage({required bool isUpper}) async {
    setState(() => _isAnimating = true);

    for (int i = 0; i < 18; i++) {
      final symbol = _randomSymbol();
      if (!mounted) return;
      setState(() {
        if (isUpper) {
          _upperImage = 'assets/64/$symbol.jpg';
        } else {
          _lowerImage = 'assets/64/$symbol.jpg';
        }
      });
      await Future<void>.delayed(const Duration(milliseconds: 70));
    }

    if (mounted) {
      setState(() => _isAnimating = false);
    }
  }

  Future<void> _getHexagram({required bool isUpper}) async {
    if (_isAnimating) return;

    final first = int.tryParse(isUpper ? _upper1.text : _lower1.text);
    final second = int.tryParse(isUpper ? _upper2.text : _lower2.text);

    if (first == null || second == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('請輸入兩組數字，或使用隨機取卦／時間取卦。')),
      );
      return;
    }

    await _animateImage(isUpper: isUpper);
    if (!mounted) return;

    final symbol = '${_map1(first)}${_map2(second)}';
    setState(() {
      if (isUpper) {
        _upperSymbol = symbol;
        _upperImage = 'assets/64/$symbol.jpg';
      } else {
        _lowerSymbol = symbol;
        _lowerImage = 'assets/64/$symbol.jpg';
      }
    });
  }

  Future<void> _randomGet({required bool isUpper}) async {
    final a = 100 + _rand.nextInt(900);
    final b = 100 + _rand.nextInt(900);

    setState(() {
      if (isUpper) {
        _upper1.text = a.toString();
        _upper2.text = b.toString();
      } else {
        _lower1.text = a.toString();
        _lower2.text = b.toString();
      }
    });

    await _getHexagram(isUpper: isUpper);
  }

  Future<void> _timeGet({required bool isUpper}) async {
    final seconds = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final a = (seconds ~/ 60) % 900 + 100;
    final b = (seconds ~/ 3600) % 900 + 100;

    setState(() {
      if (isUpper) {
        _upper1.text = a.toString();
        _upper2.text = b.toString();
      } else {
        _lower1.text = a.toString();
        _lower2.text = b.toString();
      }
    });

    await _getHexagram(isUpper: isUpper);
  }

  Future<void> _loadReading() async {
    if (_upperSymbol.isEmpty || _lowerSymbol.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('請先完成上卦與下卦。')),
      );
      return;
    }

    final key = '$_upperSymbol$_lowerSymbol';
    final path = 'assets/txt/$key.txt';

    try {
      final content = await rootBundle.loadString(path);
      if (!mounted) return;
      setState(() {
        _showGuide = false;
        _reading = content;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _showGuide = false;
        _reading = '找不到爻辭檔案：$path';
      });
    }
  }

  void _reset() {
    setState(() {
      _upper1.clear();
      _upper2.clear();
      _lower1.clear();
      _lower2.clear();
      _upperImage = null;
      _lowerImage = null;
      _upperSymbol = '';
      _lowerSymbol = '';
      _showGuide = true;
    });
    _loadGuide();
  }

  @override
  Widget build(BuildContext context) {
    final colors = _YeelingColors.of(context);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: const Text('焦氏易林'),
        backgroundColor: colors.background,
        foregroundColor: colors.foreground,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            tooltip: '重置',
            onPressed: _reset,
            icon: const Icon(Icons.restart_alt),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 860;
            return wide ? _wideLayout(colors) : _scrollLayout(colors);
          },
        ),
      ),
    );
  }

  Widget _wideLayout(_YeelingColors colors) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1320),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          child: Scrollbar(
            child: ListView(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _upperPanel(colors)),
                    const SizedBox(width: 12),
                    Expanded(child: _lowerPanel(colors)),
                  ],
                ),
                const SizedBox(height: 12),
                _ActionBar(onRead: _loadReading, onReset: _reset),
                const SizedBox(height: 12),
                SizedBox(
                  height: 360,
                  child: _readingPanel(colors),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _scrollLayout(_YeelingColors colors) {
    return Scrollbar(
      thumbVisibility: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
        children: [
          _upperPanel(colors),
          const SizedBox(height: 12),
          _lowerPanel(colors),
          const SizedBox(height: 12),
          _ActionBar(onRead: _loadReading, onReset: _reset),
          const SizedBox(height: 12),
          SizedBox(
            height: 380,
            child: _readingPanel(colors),
          ),
        ],
      ),
    );
  }

  Widget _upperPanel(_YeelingColors colors) {
    return _DivinationPanel(
      title: '上卦',
      symbol: _upperSymbol,
      name: _hexagramName(_upperSymbol),
      image: _upperImage,
      first: _upper1,
      second: _upper2,
      colors: colors,
      onGet: () => _getHexagram(isUpper: true),
      onRandom: () => _randomGet(isUpper: true),
      onTime: () => _timeGet(isUpper: true),
    );
  }

  Widget _lowerPanel(_YeelingColors colors) {
    return _DivinationPanel(
      title: '下卦',
      symbol: _lowerSymbol,
      name: _hexagramName(_lowerSymbol),
      image: _lowerImage,
      first: _lower1,
      second: _lower2,
      colors: colors,
      onGet: () => _getHexagram(isUpper: false),
      onRandom: () => _randomGet(isUpper: false),
      onTime: () => _timeGet(isUpper: false),
    );
  }

  Widget _readingPanel(_YeelingColors colors) {
    return _ReadingPanel(
      title: _showGuide
          ? '使用說明'
          : '${_hexagramName(_upperSymbol)} → ${_hexagramName(_lowerSymbol)}',
      text: _reading,
      colors: colors,
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.onRead,
    required this.onReset,
  });

  final VoidCallback onRead;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      children: [
        FilledButton.icon(
          onPressed: onRead,
          icon: const Icon(Icons.auto_stories_outlined),
          label: const Text('解讀爻辭'),
        ),
        OutlinedButton.icon(
          onPressed: onReset,
          icon: const Icon(Icons.refresh),
          label: const Text('重新占卜'),
        ),
      ],
    );
  }
}

class _DivinationPanel extends StatelessWidget {
  const _DivinationPanel({
    required this.title,
    required this.symbol,
    required this.name,
    required this.image,
    required this.first,
    required this.second,
    required this.colors,
    required this.onGet,
    required this.onRandom,
    required this.onTime,
  });

  final String title;
  final String symbol;
  final String name;
  final String? image;
  final TextEditingController first;
  final TextEditingController second;
  final _YeelingColors colors;
  final VoidCallback onGet;
  final VoidCallback onRandom;
  final VoidCallback onTime;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      color: colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: colors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final inline = constraints.maxWidth >= 560;
            final controls = _PanelControls(
              first: first,
              second: second,
              onGet: onGet,
              onRandom: onRandom,
              onTime: onTime,
            );
            final imageBox = _HexagramImage(
              path: image,
              size: 160,
              colors: colors,
            );

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colors.foreground,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    if (name.isNotEmpty)
                      Chip(
                        label: Text(name),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                if (inline)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: controls),
                      const SizedBox(width: 14),
                      imageBox,
                    ],
                  )
                else ...[
                  controls,
                  const SizedBox(height: 12),
                  Align(alignment: Alignment.center, child: imageBox),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PanelControls extends StatelessWidget {
  const _PanelControls({
    required this.first,
    required this.second,
    required this.onGet,
    required this.onRandom,
    required this.onTime,
  });

  final TextEditingController first;
  final TextEditingController second;
  final VoidCallback onGet;
  final VoidCallback onRandom;
  final VoidCallback onTime;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _NumberField(controller: first, label: '第一組數字'),
        const SizedBox(height: 8),
        _NumberField(controller: second, label: '第二組數字'),
        const SizedBox(height: 10),
        Center(
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              FilledButton(
                onPressed: onGet,
                child: const Text('自己取卦'),
              ),
              OutlinedButton(
                onPressed: onRandom,
                child: const Text('隨機取卦'),
              ),
              OutlinedButton(
                onPressed: onTime,
                child: const Text('時間取卦'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.controller,
    required this.label,
  });

  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(3),
      ],
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}

class _HexagramImage extends StatelessWidget {
  const _HexagramImage({
    required this.path,
    required this.size,
    required this.colors,
  });

  final String? path;
  final double size;
  final _YeelingColors colors;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child: Container(
        key: ValueKey(path ?? 'empty'),
        width: size,
        height: size,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: colors.imageBackground,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: colors.border),
        ),
        child: path == null
            ? Icon(Icons.change_circle_outlined, color: colors.muted, size: 48)
            : Image.asset(path!, fit: BoxFit.contain),
      ),
    );
  }
}

class _ReadingPanel extends StatelessWidget {
  const _ReadingPanel({
    required this.title,
    required this.text,
    required this.colors,
  });

  final String title;
  final String text;
  final _YeelingColors colors;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      color: colors.reading,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
            child: Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                color: colors.foreground,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            child: Scrollbar(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
                child: SelectableText(
                  text,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.foreground,
                    height: 1.55,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _YeelingColors {
  const _YeelingColors({
    required this.background,
    required this.card,
    required this.reading,
    required this.imageBackground,
    required this.foreground,
    required this.muted,
    required this.border,
  });

  final Color background;
  final Color card;
  final Color reading;
  final Color imageBackground;
  final Color foreground;
  final Color muted;
  final Color border;

  static _YeelingColors of(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return dark
        ? const _YeelingColors(
            background: Color(0xFF12080B),
            card: Color(0xFF3A2C2F),
            reading: Color(0xFF160C0F),
            imageBackground: Color(0xFF13090C),
            foreground: Color(0xFFF8EDEF),
            muted: Color(0xFFC7AFB4),
            border: Color(0xFF6E585D),
          )
        : const _YeelingColors(
            background: Color(0xFFFFFFFF),
            card: Color(0xFFF7F2F4),
            reading: Color(0xFFFFFFFF),
            imageBackground: Color(0xFFFFFFFF),
            foreground: Color(0xFF1F1719),
            muted: Color(0xFF7C6970),
            border: Color(0xFFD8C8CE),
          );
  }
}
