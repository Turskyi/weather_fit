import 'package:flutter_translate/flutter_translate.dart';
import 'package:material_ui/material_ui.dart';

class LocalWebCorsError extends StatelessWidget {
  const LocalWebCorsError({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final ColorScheme colorScheme = theme.colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          '🫠',
          style: TextStyle(fontSize: textTheme.displayLarge?.fontSize),
        ),
        Text(
          translate('error.something_went_wrong'),
          style: textTheme.headlineMedium,
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: 400,
          height: 400,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
              color: colorScheme.surfaceContainerHighest,
              alignment: Alignment.center,
              padding: const EdgeInsets.all(16),
              child: SelectableText(
                translate('error.cors'),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: textTheme.titleMedium?.fontSize,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
