/*
 * Author: Anton Ustinoff <https://github.com/ziqq> | <a.a.ustinoff@gmail.com>
 * Date: 14 October 2026
 */

import 'package:meta/meta.dart';

/// Matches the measured native UIKit sheet corners on iOS 26+.
@internal
const double kCountryPickerDefaultSheetCornerRadius = 38.0;

/// Default corner radius for phone input fields.
@internal
const double kCountryPickerDefaultBaseCornerRadius = 12.0;

/// Default height of a country phone input.
@internal
const double kCountryPickerDefaultInputHeight = 56.0;

/// Default size of a country flag.
@internal
const double kCountryPickerDefaultFlagSize = 22.0;

/// Default padding for picker and phone input layouts.
@internal
const double kCountryPickerDefaultPadding = 16.0;

/// Font size shared by the group label and the section height calculation.
@internal
const double kCountryPickerGroupLabelFontSize = 13.0;

/// Line-height multiplier shared by the floating search and its text measurement.
@internal
const double kCountryPickerControlTextHeight = 1.3;

/// Minimum height of the search field and close controls.
@internal
const double kCountryPickerControlHeight = 44.0;

/// Line-height multiplier shared by country names and their row measurement.
@internal
const double kCountryPickerRowTextHeight = 1.2;

/// Matches a character outside the ASCII digits used by phone numbers.
@internal
final RegExp kRegExpNonDigit = RegExp('[^0-9]');

/// Matches a single ASCII digit used by phone number masks.
@internal
final RegExp kRegExpDigit = RegExp('[0-9]');
