import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';

/// Option descriptor for [PlatformAdaptiveDropdown].
class AdaptiveDropdownOption<T> {
  /// Creates an [AdaptiveDropdownOption].
  const AdaptiveDropdownOption({
    required this.value,
    required this.label,
  });

  final T value;
  final String label;
}

/// Renders an OS-authentic dropdown/picker control based on the host platform:
/// - **iPhone / iPad (`TargetPlatform.iOS`)**: Cupertino pill trigger opening a
///   native-style [CupertinoActionSheet].
/// - **MacBook (`TargetPlatform.macOS`)**: macOS `NSPopUpButton`-style pill with
///   dual chevrons and checkmark popover menu.
/// - **Android (`TargetPlatform.android`)**: Material 3 [DropdownButtonFormField].
/// - **Windows / Linux (`TargetPlatform.windows`, etc.)**: Windows Fluent-styled
///   crisp select box with left accent indicator menu.
class PlatformAdaptiveDropdown<T> extends StatelessWidget {
  /// Creates a [PlatformAdaptiveDropdown].
  const PlatformAdaptiveDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<AdaptiveDropdownOption<T>> options;
  final ValueChanged<T> onChanged;

  String get _selectedLabel {
    for (final opt in options) {
      if (opt.value == value) return opt.label;
    }
    return options.isNotEmpty ? options.first.label : '';
  }

  @override
  Widget build(BuildContext context) {
    final platform = Theme.of(context).platform;
    switch (platform) {
      case TargetPlatform.iOS:
        return _buildCupertinoSheetPicker(context);
      case TargetPlatform.macOS:
        return _buildMacOsPopUpButton(context);
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        return _buildWindowsSelectBox(context);
      case TargetPlatform.android:
      case TargetPlatform.fuchsia:
        return _buildMaterialDropdown(context);
    }
  }

  Widget _buildCupertinoSheetPicker(BuildContext context) {
    return Semantics(
      button: true,
      label: '$label: $_selectedLabel. Tap to choose option',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => _openCupertinoActionSheet(context),
        borderRadius: BorderRadius.circular(12),
        child: _AppleTriggerShell(
          label: label,
          selectedLabel: _selectedLabel,
          isIos: true,
        ),
      ),
    );
  }

  Future<void> _openCupertinoActionSheet(BuildContext context) async {
    final chosen = await showCupertinoModalPopup<T>(
      context: context,
      builder: (sheetContext) => CupertinoActionSheet(
        title: Text(label),
        actions: [
          for (final opt in options)
            CupertinoActionSheetAction(
              isDefaultAction: opt.value == value,
              onPressed: () => Navigator.of(sheetContext).pop(opt.value),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (opt.value == value) ...[
                    const Icon(
                      CupertinoIcons.checkmark_alt,
                      size: 18,
                      color: AppColors.deepBurgundy,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    opt.label,
                    style: TextStyle(
                      color: opt.value == value
                          ? AppColors.deepBurgundy
                          : AppColors.charcoal,
                      fontWeight: opt.value == value
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(sheetContext).pop(),
          child: const Text('Cancel'),
        ),
      ),
    );
    if (chosen != null && chosen != value) {
      onChanged(chosen);
    }
  }

  Widget _buildMacOsPopUpButton(BuildContext context) {
    return Semantics(
      button: true,
      label: '$label: $_selectedLabel',
      child: PopupMenuButton<T>(
        initialValue: value,
        tooltip: 'Choose $label',
        color: AppColors.paperWhite,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: AppColors.borderInteractive),
        ),
        position: PopupMenuPosition.under,
        onSelected: (selected) {
          if (selected != value) onChanged(selected);
        },
        itemBuilder: (menuContext) => [
          for (final opt in options)
            PopupMenuItem<T>(
              value: opt.value,
              height: 44,
              child: Row(
                children: [
                  SizedBox(
                    width: 22,
                    child: opt.value == value
                        ? const Icon(
                            CupertinoIcons.checkmark_alt,
                            size: 16,
                            color: AppColors.deepBurgundy,
                          )
                        : null,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      opt.label,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.charcoal,
                        fontWeight: opt.value == value
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
        child: _AppleTriggerShell(
          label: label,
          selectedLabel: _selectedLabel,
          isIos: false,
        ),
      ),
    );
  }

  Widget _buildWindowsSelectBox(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: '$label: $_selectedLabel',
      child: PopupMenuButton<T>(
        initialValue: value,
        tooltip: 'Choose $label',
        color: AppColors.paperWhite,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: const BorderSide(color: AppColors.borderInteractive),
        ),
        position: PopupMenuPosition.under,
        onSelected: (selected) {
          if (selected != value) onChanged(selected);
        },
        itemBuilder: (menuContext) => [
          for (final opt in options)
            PopupMenuItem<T>(
              value: opt.value,
              height: 44,
              child: Row(
                children: [
                  Container(
                    width: 3,
                    height: 18,
                    decoration: BoxDecoration(
                      color: opt.value == value
                          ? AppColors.deepBurgundy
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      opt.label,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.charcoal,
                        fontWeight: opt.value == value
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.paperWhite,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.borderInteractive),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: textTheme.labelMedium?.copyWith(
                        fontSize: 11,
                        color: AppColors.warmBrown,
                      ),
                    ),
                    Text(
                      _selectedLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.charcoal,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 20,
                color: AppColors.charcoal,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMaterialDropdown(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      items: options
          .map(
            (opt) => DropdownMenuItem<T>(
              value: opt.value,
              child: Text(opt.label),
            ),
          )
          .toList(),
      onChanged: (selected) {
        if (selected != null && selected != value) {
          onChanged(selected);
        }
      },
    );
  }
}

class _AppleTriggerShell extends StatelessWidget {
  const _AppleTriggerShell({
    required this.label,
    required this.selectedLabel,
    required this.isIos,
  });

  final String label;
  final String selectedLabel;
  final bool isIos;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.paperWhite,
        borderRadius: BorderRadius.circular(isIos ? 12 : 9),
        border: Border.all(color: AppColors.borderInteractive),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: textTheme.labelMedium?.copyWith(
                    fontSize: 11,
                    color: AppColors.warmBrown,
                  ),
                ),
                Text(
                  selectedLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.charcoal,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: isIos ? AppColors.softCream : AppColors.deepBurgundy,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              CupertinoIcons.chevron_up_chevron_down,
              size: 14,
              color: isIos ? AppColors.deepBurgundy : AppColors.paperWhite,
            ),
          ),
        ],
      ),
    );
  }
}
