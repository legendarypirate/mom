import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/enkhekh_theme.dart';

String _hex(Color c) {
  int ch(double x) => (x * 255.0).round().clamp(0, 255);
  return '#${ch(c.r).toRadixString(16).padLeft(2, '0')}${ch(c.g).toRadixString(16).padLeft(2, '0')}${ch(c.b).toRadixString(16).padLeft(2, '0')}';
}

class MaternityArt extends StatelessWidget {
  const MaternityArt({super.key, required this.colors, this.height = 210});

  final EnkhekhColors colors;
  final double height;

  @override
  Widget build(BuildContext context) {
    final orb = _hex(colors.artOrb);
    final d1 = _hex(colors.artDress1);
    final d2 = _hex(colors.artDress2);
    final heart = _hex(colors.artHeart);
    final svg = '''
<svg viewBox="0 0 254 266" xmlns="http://www.w3.org/2000/svg">
<defs>
<linearGradient id="bgOrb" x1="0" y1="0" x2="1" y2="1"><stop stop-color="#fff8ee"/><stop offset="1" stop-color="$orb"/></linearGradient>
<linearGradient id="outfit" x1="0" y1="0" x2="1" y2="1"><stop stop-color="$d1"/><stop offset="1" stop-color="$d2"/></linearGradient>
<linearGradient id="womb" x1="0" x2="1" y1="0" y2="1"><stop stop-color="#ffe4da"/><stop offset="1" stop-color="#fbd0c3"/></linearGradient>
</defs>
<ellipse cx="135" cy="251" rx="80" ry="10" fill="#a65865" opacity=".10"/>
<circle cx="131" cy="128" r="112" fill="url(#bgOrb)"/>
<circle cx="218" cy="55" r="12" fill="#fff" opacity=".7"/>
<circle cx="35" cy="96" r="7" fill="#fff" opacity=".7"/>
<path d="M38 60c5-11 10-7 13 1 6-4 12-3 10 4-1 5-13 14-15 15-2-2-14-13-8-20" fill="$heart" opacity=".7"/>
<path d="M205 179c4-7 8-6 10 0 6-3 9 0 7 5-1 4-10 10-12 11-4-4-10-11-5-16" fill="$heart" opacity=".75"/>
<path d="M81 108c-20-25-17-73 5-87 17-13 52-12 70 14 14 23 14 48 13 75l-88 9z" fill="#533b4a"/>
<path d="M104 67c-6 19-2 39 14 44l-3 15 31-1-4-26c20-11 22-40 15-56-15-30-45-21-53 24" fill="#f6bc9a"/>
<path d="M103 63c8-25 27-33 45-21 1 11 9 18 17 19-5-35-25-48-48-44-29 4-35 27-37 47-2 20 7 44 16 51l10-18c-8-7-10-22-3-34" fill="#533b4a"/>
<path d="M137 95c-7 3-15 3-20 0" stroke="#cc866e" stroke-width="2.5" stroke-linecap="round" fill="none"/>
<circle cx="116" cy="73" r="2" fill="#704b48"/>
<circle cx="145" cy="73" r="2" fill="#704b48"/>
<ellipse cx="104" cy="83" rx="7" ry="4" fill="#e9998c" opacity=".45"/>
<ellipse cx="156" cy="84" rx="6" ry="4" fill="#e9998c" opacity=".45"/>
<path d="M93 116c17-13 37-10 49-9 30 0 51 16 59 45 10 37 13 80 13 92H56c-4-53 2-103 37-128" fill="url(#outfit)"/>
<path d="M110 126c-18 9-30 32-28 60 1 30 22 50 48 51 33 2 57-21 56-51-1-28-25-55-57-60-7-1-14-1-19 0" fill="url(#womb)" opacity=".94"/>
<path d="M82 153c-12 25-10 43 4 62 9 12 22 18 37 19" stroke="#f1b190" stroke-width="15" fill="none" stroke-linecap="round"/>
<path d="M194 151c16 29 5 62-27 78" stroke="#f1b190" stroke-width="15" fill="none" stroke-linecap="round"/>
<path d="M121 213c15 6 31 3 45-8" stroke="#f1b190" stroke-width="10" stroke-linecap="round" fill="none"/>
<path d="M129 167c4-8 12-6 15 1 7-5 15-1 14 7-1 9-17 20-20 21-4-3-20-17-18-24 1-4 4-6 9-5" fill="$heart" opacity=".9"/>
<g fill="#fff" opacity=".95"><circle cx="51" cy="148" r="3"/><circle cx="206" cy="95" r="3"/></g>
</svg>
''';
    return SvgPicture.string(svg, height: height, fit: BoxFit.contain);
  }
}
