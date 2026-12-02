import 'package:material_ui/material_ui.dart';
import 'package:weather_fit/extensions/build_context_extensions.dart';
import 'package:weather_fit/res/widgets/wear_position_indicator.dart';

class SettingDropdown extends StatelessWidget {
  const SettingDropdown({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.optionLabels,
    super.key,
  });

  final String label;
  final int value;
  final List<int> options;
  final ValueChanged<int?> onChanged;
  final Map<int, String>? optionLabels;

  void _showWearSelectionDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        final ScrollController scrollController = ScrollController();
        return Dialog.fullscreen(
          backgroundColor: Colors.black,
          child: WearPositionIndicator(
            controller: scrollController,
            child: ListView.builder(
              controller: scrollController,
              itemCount: options.length,
              itemBuilder: (BuildContext context, int index) {
                final int option = options[index];
                final bool isSelected = option == value;
                final String label =
                    optionLabels?[option] ??
                    '${option.toString().padLeft(2, '0')}:00';
                return ListTile(
                  title: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : Colors.white,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  onTap: () {
                    onChanged(option);
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color watchForegroundColor = context.watchForegroundColor;
    final bool isWear = context.isExtraSmallScreen;

    final Widget labelWidget = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: watchForegroundColor),
        textAlign: TextAlign.center,
      ),
    );

    final String displayValue =
        optionLabels?[value] ?? '${value.toString().padLeft(2, '0')}:00';

    if (isWear) {
      return Column(
        children: <Widget>[
          labelWidget,
          const SizedBox(height: 4),
          InkWell(
            onTap: () => _showWearSelectionDialog(context),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        displayValue,
                        style: TextStyle(color: watchForegroundColor),
                        maxLines: 1,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_drop_down,
                    color: watchForegroundColor.withValues(alpha: 0.6),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      children: <Widget>[
        labelWidget,
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.12),
          ),
          child: DropdownButton<int>(
            value: value,
            isExpanded: true,
            underline: const SizedBox.shrink(),
            dropdownColor: Theme.of(context).scaffoldBackgroundColor,
            style: TextStyle(color: watchForegroundColor),
            items: options.map((int option) {
              final String label =
                  optionLabels?[option] ??
                  '${option.toString().padLeft(2, '0')}:00';
              return DropdownMenuItem<int>(value: option, child: Text(label));
            }).toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
