import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:khmer_calture/data/models.dart';
import 'package:khmer_calture/l10n/localized.dart';

class KhmerIcon extends StatelessWidget {
  const KhmerIcon(this.name, {super.key, this.size, this.color});

  final String name;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final s = size ?? theme.size ?? 24;
    final c = color ?? theme.color ?? Theme.of(context).colorScheme.onSurface;
    return SvgPicture.asset(
      'assets/icons/$name.svg',
      width: s,
      height: s,
      colorFilter: ColorFilter.mode(c, BlendMode.srcIn),
    );
  }
}

extension CategoryIcon on CultureCategory {
  String get iconName => switch (this) {
    CultureCategory.architecture => 'prang',
    CultureCategory.dance => 'apsara',
    CultureCategory.fineArts => 'clay_jar',
    CultureCategory.clothing => 'krama',
    CultureCategory.festivals => 'lotus',
    CultureCategory.cuisine => 'rice_bowl',
    CultureCategory.instruments => 'roneat',
    CultureCategory.martialArts => 'fighter',
    CultureCategory.literature => 'palm_leaf',
    CultureCategory.beliefs => 'spirit_house',
  };

  Widget icon({double? size, Color? color}) => KhmerIcon(iconName, size: size, color: color);
}

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => ClipOval(
    child: SvgPicture.asset(
      'assets/images/logo_round.svg',
      width: size,
      height: size,
      semanticsLabel: context.s.logoDescription,
    ),
  );
}
