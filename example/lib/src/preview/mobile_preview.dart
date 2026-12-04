/*
 * Author: Anton Ustinoff <https://github.com/ziqq> | <a.a.ustinoff@gmail.com>
 * Date: 14 October 2024
 */

// Anton Ustinoff <a.a.ustinoff@gmail.com>, 14 October 2024

import 'dart:developer' as dev show log;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:example/src/common/constant/constant.dart';
import 'package:example/src/common/localization/localization.dart';
import 'package:example/src/common/util/app_zone.dart';
import 'package:example/src/common/util/country_picker_state_mixin.dart';
import 'package:example/src/common/widget/app.dart';
import 'package:example/src/common/widget/common_app_bar.dart';
import 'package:example/src/common/widget/common_bottom_space.dart';
import 'package:example/src/common/widget/common_padding.dart';
import 'package:flutter_simple_country_picker/flutter_simple_country_picker.dart';
import 'package:material_ui/material_ui.dart';

/// Launches the mobile picker preview.
void main() => appZone(() async => runApp(const App(home: MobilePreview())));

/// {@template county_picker_mobile_preview}
/// Shows modal pickers and the current phone input validation state.
/// {@endtemplate}
class MobilePreview extends StatefulWidget {
  /// {@macro county_picker_mobile_preview}
  const MobilePreview({super.key});

  /// Title of the widget.
  static String title = 'Preview Mobile';

  @override
  State<MobilePreview> createState() => _MobilePreviewState();
}

/// State for [MobilePreview].
class _MobilePreviewState extends State<MobilePreview>
    with CountryPickerPreviewStateMixin {
  /// Starts with an ambiguous national number to show the parsed state.
  final _countryPhoneController = CountryPhoneController.apply('88881234567');

  @override
  void dispose() {
    _countryPhoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pickerTheme = CountryPickerTheme.of(context);
    final theme = Theme.of(context);
    // Keep the dark picker outline visible against the preview underneath it.
    final backgroundColor = theme.brightness == .dark
        ? CupertinoColors.tertiarySystemBackground.darkColor
        : theme.scaffoldBackgroundColor;
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: CommonAppBar(
        title: MobilePreview.title,
        backgroundColor: backgroundColor,
      ),
      bottomNavigationBar: Padding(
        padding: .only(bottom: CommonBottomSpacer.heightOf(context)),
        child: ColoredBox(
          color: backgroundColor,
          child: Column(
            mainAxisSize: .min,
            children: <Widget>[
              CupertinoButton(
                key: const ValueKey<String>('full_picker_button'),
                padding: .symmetric(horizontal: pickerTheme.padding),
                sizeStyle: .medium,
                onPressed: () => showCountryPicker(
                  context: context,
                  onSelect: onSelect,
                  exclude: ['KN', 'MF'],
                  favorites: ['RU'],
                  showGroup: true,
                  showPhoneCode: true,
                  shouldCloseOnSwipeDown: true,
                ),
                child: const Text('Show picker'),
              ),
              CupertinoButton(
                key: const ValueKey<String>('filtered_picker_button'),
                padding: .symmetric(horizontal: pickerTheme.padding),
                sizeStyle: .medium,
                onPressed: () => showCountryPicker(
                  context: context,
                  onSelect: onSelect,
                  isScrollControlled: false,
                  filter: kFilteredCountries,
                  showGroup: true,
                  showPhoneCode: true,
                  shouldCloseOnSwipeDown: true,
                ),
                child: const Text('Show picker (filtered)'),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: CommonPadding.of(context),
          child: Column(
            mainAxisAlignment: .center,
            spacing: pickerTheme.padding,
            children: <Widget>[
              CountryPhoneInput(
                key: const ValueKey<String>('country_phone_input'),
                controller: _countryPhoneController,
                filter: kFilteredCountries,
                onCountryChanged: (c) => dev.log('Country changed: $c'),
                shouldCloseOnSwipeDown: true,
              ),

              ValueListenableBuilder<CountryPhoneEditingValue>(
                valueListenable: _countryPhoneController,
                builder: (context, value, _) {
                  final status = value.valueStatus;
                  final label = switch ((
                    status.isEmpty,
                    status.isOverflow,
                    status.isComplete,
                    status.isIncomplete,
                  )) {
                    (true, _, _, _) => 'empty',
                    (_, true, _, _) => 'overflow',
                    (_, _, true, _) => 'complete',
                    (_, _, _, true) => 'incomplete',
                    _ => 'idle',
                  };

                  return DecoratedBox(
                    decoration: BoxDecoration(
                      color: CupertinoDynamicColor.resolve(
                        CupertinoColors.secondarySystemBackground,
                        context,
                      ),
                      borderRadius: .all(
                        .circular(pickerTheme.baseCornerRadius),
                      ),
                    ),
                    child: Padding(
                      padding: .all(pickerTheme.padding),
                      child: Column(
                        crossAxisAlignment: .start,
                        spacing: 6,
                        children: <Widget>[
                          Text(
                            'Phone status',
                            style: theme.textTheme.titleMedium,
                          ),
                          Text(
                            'state: $label',
                            style: theme.textTheme.bodyMedium,
                          ),
                          Text(
                            'digits: ${status.currentLength}/${status.expectedLength}',
                            style: theme.textTheme.bodyMedium,
                          ),
                          Text(
                            'phone: ${value.phone}',
                            style: theme.textTheme.bodyMedium,
                          ),
                          Text(
                            'resolved: ${value.resolution.status.name}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              DecoratedBox(
                decoration: BoxDecoration(
                  color: CupertinoDynamicColor.resolve(
                    CupertinoColors.secondarySystemBackground,
                    context,
                  ),
                  borderRadius: .all(.circular(pickerTheme.baseCornerRadius)),
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: pickerTheme.inputHeight,
                  ),
                  child: Center(
                    child: TextFormField(
                      cursorColor: theme.textTheme.bodyLarge?.color,
                      cursorHeight: theme.textTheme.bodyLarge?.fontSize,
                      decoration: InputDecoration(
                        hintText: ExampleLocalization.of(context).passwordLable,
                        hintStyle: theme.textTheme.bodyLarge,

                        border: .none,
                        contentPadding: .symmetric(
                          horizontal: pickerTheme.padding,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(
                width: double.infinity,
                child: CupertinoButton.filled(
                  padding: .symmetric(horizontal: pickerTheme.padding),
                  onPressed: onSubmit,
                  child: Text(ExampleLocalization.of(context).submitButton),
                ),
              ),

              const CommonBottomSpacer(),
            ],
          ),
        ),
      ),
    );
  }
}
