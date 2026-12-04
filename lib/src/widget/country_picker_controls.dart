/*
 * Author: Anton Ustinoff <https://github.com/ziqq> | <a.a.ustinoff@gmail.com>
 * Date: 3 November 2026
 */

import 'dart:async' show Timer;
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_simple_country_picker/src/constant/constants.dart';
import 'package:flutter_simple_country_picker/src/localization/country_localizations.dart';
import 'package:flutter_simple_country_picker/src/model/country.dart';
import 'package:flutter_simple_country_picker/src/theme/country_picker_theme.dart';
import 'package:flutter_simple_country_picker/src/widget/country_picker_scroll_edge.dart';
import 'package:flutter_simple_country_picker/src/widget/country_picker_surface.dart';
import 'package:material_ui/material_ui.dart';

const double _kSearchGapDivisor = 1.6;
const double _kGlassBlurSigma = 8;

/// An accessible close control with theme-driven fake-glass painting.
class _CountryPickerCloseButton extends StatelessWidget {
  /// Creates a close control whose gesture and semantics are owned by the picker.
  const _CountryPickerCloseButton({
    required this.onClose,
    required this.size,
    this.surfaceBuilder,
    this.pressAlignment = Alignment.center,
    this.isHeader = false,
    super.key,
  });

  /// Dismisses the enclosing picker route.
  final VoidCallback onClose;

  /// Side length of the close control in logical pixels.
  final double size;

  /// Replaces the stock glass painting while retaining picker interactions.
  final CountryPickerSurfaceBuilder? surfaceBuilder;

  /// Keeps expansion inside the sheet when the control touches its upper edge.
  final AlignmentGeometry pressAlignment;

  /// Identifies the close control in the picker header.
  final bool isHeader;

  @override
  Widget build(BuildContext context) {
    const shape = CircleBorder();
    final theme = Theme.of(context);
    final pickerTheme = CountryPickerTheme.resolve(context);
    final highContrast = MediaQuery.highContrastOf(context);
    final dark = theme.brightness == Brightness.dark;
    final foreground = IconTheme.of(context).color;
    final isAndroid = defaultTargetPlatform == TargetPlatform.android;
    final isIOS = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
    final toolbarStyle = isIOS && isHeader;
    final sheetColor = pickerTheme.secondaryBackgroundColor;
    final surface = pickerTheme.onSecondaryBackgroundColor;
    // Match the denser toolbar glass while keeping both colors picker-themed.
    final fill = switch ((surface, sheetColor)) {
      (final Color surface, final Color sheetColor)
          when toolbarStyle && dark && !highContrast =>
        Color.alphaBlend(
          surface.withValues(alpha: .5, colorSpace: sheetColor.colorSpace),
          sheetColor,
        ),
      _ => surface,
    };
    final borderColor = switch (foreground) {
      final Color color when highContrast => color,
      _ when isIOS && !highContrast => Colors.white.withValues(
        alpha: dark ? (toolbarStyle ? .06 : .1) : .62,
      ),
      _ => pickerTheme.dividerColor,
    };
    final ShapeDecoration? interactionDecoration;
    if (pickerTheme.secondaryBackgroundColor case final Color background
        when isHeader && isAndroid && !highContrast && foreground != null) {
      interactionDecoration = ShapeDecoration(
        color: .alphaBlend(
          foreground.withValues(alpha: dark ? .18 : .05),
          background,
        ),
        shape: shape.copyWith(
          side: BorderSide(
            width: 2,
            color: .alphaBlend(
              foreground.withValues(alpha: dark ? .09 : 0),
              background,
            ),
          ),
        ),
      );
    } else {
      interactionDecoration = null;
    }
    return SizedBox.square(
      dimension: size,
      child: _Surface(
        builder: surfaceBuilder,
        pressAlignment: pressAlignment,
        type: .closeButton,
        interactionDecoration: interactionDecoration,
        shape: shape,
        decoration: ShapeDecoration(
          color: fill?.withValues(
            alpha: highContrast ? 1 : (toolbarStyle ? .96 : .65),
          ),
          shape: borderColor == null
              ? shape
              : shape.copyWith(
                  side: BorderSide(
                    width: switch (defaultTargetPlatform) {
                      .android => 1 / MediaQuery.devicePixelRatioOf(context),
                      .iOS when isIOS && !dark && !highContrast => .75,
                      _ => 1,
                    },
                    color: borderColor,
                  ),
                ),
          shadows: dark || highContrast || foreground == null
              ? null
              : [
                  BoxShadow(
                    blurRadius: 6,
                    spreadRadius: isIOS ? 0 : 1,
                    offset: const Offset(0, 1),
                    color: isIOS
                        ? const Color(0x12000000)
                        : foreground.withValues(alpha: .05),
                  ),
                ],
        ),
        onPressed: onClose,
        semanticsLabel: CountryLocalizations.of(context).cancelButton,
        child: const Center(child: Icon(CupertinoIcons.xmark)),
      ),
    );
  }
}

/// Paints a glass surface and animates its press and hover feedback.
/// Actions and semantics remain in [_Surface] or the native text-field child.
class _GlassFake extends StatefulWidget {
  const _GlassFake({
    required this.surface,
    required this.child,
    required this.pressAlignment,
    this.interactionDecoration,
  });

  final CountryPickerSurface surface;
  final Widget child;

  /// Origin of stock press scaling; custom painters retain their own animation.
  final AlignmentGeometry pressAlignment;

  /// Surface reached at the end of the press animation, when configured.
  final ShapeDecoration? interactionDecoration;

  @override
  State<_GlassFake> createState() => _GlassFakeState();
}

/// Animates glass feedback while the surface or its child owns interaction.
class _GlassFakeState extends State<_GlassFake>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress = AnimationController(
    duration: const Duration(milliseconds: 150),
    vsync: this,
  );

  Timer? _releaseTimer;
  bool _hovered = false;
  bool _animate = true;

  @override
  void initState() {
    super.initState();
    widget.surface.pressed.addListener(_pressChanged);
  }

  @override
  void didUpdateWidget(_GlassFake oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A mounted _SurfaceState uses its final notifier on every rebuild.
    if (oldWidget.surface.pressed != widget.surface.pressed) {
      // coverage:ignore-start
      oldWidget.surface.pressed.removeListener(_pressChanged);
      widget.surface.pressed.addListener(_pressChanged);
      _pressChanged();
      // coverage:ignore-end
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _animate = !MediaQuery.disableAnimationsOf(context);
    if (!_animate) {
      _releaseTimer?.cancel();
      _progress.value = 0;
    }
  }

  /// Holds the final press briefly before returning to the hover/rest state.
  void _pressChanged() {
    _releaseTimer?.cancel();
    if (!_animate) return;
    if (widget.surface.pressed.value) {
      _progress.animateTo(1, curve: Curves.easeInOut);
    } else {
      _releaseTimer = Timer(
        const Duration(milliseconds: 50),
        () => _progress.animateTo(_hovered ? .3 : 0, curve: Curves.easeInOut),
      );
    }
  }

  /// Uses the source control's intermediate hover progress on pointer devices.
  void _hoverChanged({required bool hovered}) {
    _hovered = hovered;
    if (!_animate || widget.surface.pressed.value) return;
    _releaseTimer?.cancel();
    _progress.animateTo(hovered ? .3 : 0, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    widget.surface.pressed.removeListener(_pressChanged);
    _releaseTimer?.cancel();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final highContrast = MediaQuery.highContrastOf(context);
    final search = widget.surface.type == CountryPickerSurfaceType.searchField;
    final androidClose =
        !search && defaultTargetPlatform == TargetPlatform.android;
    final restingDecoration = widget.surface.decoration;
    final padding = CountryPickerTheme.resolve(context).padding;
    final filter = ui.ImageFilter.blur(
      sigmaX: _kGlassBlurSigma,
      sigmaY: _kGlassBlurSigma,
      tileMode:
          search && (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS)
          ? .clamp
          : .mirror,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final double scaleDelta;
        if (size.isFinite && size.longestSide > 0) {
          // Expand wide fields by the same absolute amount as round controls.
          // The dock gap bounds growth so neighboring surfaces keep their space.
          final growth = math.min(
            size.shortestSide * .17,
            padding / _kSearchGapDivisor * 2,
          );
          scaleDelta = growth / size.longestSide;
        } else {
          scaleDelta = 0;
        }
        return MouseRegion(
          onEnter: (_) => _hoverChanged(hovered: true),
          onExit: (_) => _hoverChanged(hovered: false),
          child: AnimatedBuilder(
            animation: _progress,
            child: widget.child,
            builder: (context, child) {
              final progress = _progress.value;
              final opacity = androidClose
                  ? 1 - .18 * progress
                  : progress <= .3
                  ? 1 - .28 * (progress / .3)
                  : .72 - .37 * ((progress - .3) / .7);
              final content = Opacity(opacity: opacity, child: child);
              final decoration = switch (widget.interactionDecoration) {
                ShapeDecoration active when progress > 0 =>
                  ShapeDecoration.lerp(restingDecoration, active, progress) ??
                      restingDecoration,
                _ => restingDecoration,
              };
              final shape = decoration.shape;
              final fillShape = switch (shape) {
                OutlinedBorder border => border.copyWith(side: .none),
                _ => shape,
              };
              final glass = BackdropFilter(
                enabled: !highContrast,
                filter: filter,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: fillShape,
                    color: decoration.color,
                  ),
                  child: content,
                ),
              );
              // Keep the rim above the clipped blur and the shadow outside it.
              final outlinedSurface = DecoratedBox(
                position: .foreground,
                decoration: ShapeDecoration(shape: shape),
                child: ClipPath(
                  clipper: ShapeBorderClipper(shape: shape),
                  child: search ? glass : RepaintBoundary(child: glass),
                ),
              );
              final shadows = decoration.shadows;
              return Transform.scale(
                alignment: widget.pressAlignment,
                // Keep Android feedback inside the control's resting outline.
                scale: androidClose
                    ? 1 - .04 * progress
                    : 1 + scaleDelta * progress,
                child: shadows == null
                    ? outlinedSurface
                    : DecoratedBox(
                        decoration: ShapeDecoration(
                          shape: fillShape,
                          shadows: shadows,
                        ),
                        child: outlinedSurface,
                      ),
              );
            },
          ),
        );
      },
    );
  }
}

/// Displays the picker title using the platform-appropriate toolbar.
///
/// Android renderers without shader filters use a Material [AppBar].
@internal
class CountryPickerHeader extends StatelessWidget {
  /// Creates the fixed title and close control.
  const CountryPickerHeader({
    required this.onClose,
    required this.onScrollToTop,
    required this.backgroundColor,
    required this.minimumControlHeight,
    this.surfaceBuilder,
    super.key,
  });

  /// Scrolls the country list to its beginning.
  final VoidCallback onScrollToTop;

  /// Dismisses the enclosing picker route.
  final VoidCallback onClose;

  /// Surface color shared with the list underneath the header.
  final Color? backgroundColor;

  /// Size of the leading control from the platform touch-target convention.
  final double minimumControlHeight;

  /// Overrides stock control painting while retaining picker interactions.
  final CountryPickerSurfaceBuilder? surfaceBuilder;

  @override
  Widget build(BuildContext context) {
    final pickerTheme = CountryPickerTheme.resolve(context);
    final padding = EdgeInsets.only(
      top: pickerTheme.padding,
      bottom: pickerTheme.padding / 2,
    );
    // Use the solid SDK toolbar on Android renderers without shader filters.
    final useMaterialAppBar =
        !kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android &&
        !ui.ImageFilter.isShaderFilterSupported;
    final textStyle = CountryPickerTheme.maybeOf(context)?.textStyle;
    final titleStyle = CupertinoTheme.of(context).textTheme.navTitleTextStyle
        .copyWith(color: pickerTheme.textStyle?.color)
        .merge(textStyle)
        .copyWith(
          inherit: false,
          // The stock Android font on Skia uses its bold face for w600.
          fontWeight: useMaterialAppBar && textStyle?.fontFamily == null
              ? .w500
              : .w600,
        );
    final title = Text(
      CountryLocalizations.of(context).selectCountryLabel,
      style: titleStyle,
      overflow: .ellipsis,
      maxLines: 1,
    );

    return Stack(
      fit: .passthrough,
      clipBehavior: .none,
      children: <Widget>[
        if (backgroundColor case final Color color when !useMaterialAppBar)
          Positioned.fill(
            child: CountryPickerScrollEdgeEffect(
              color: color,
              extent: pickerTheme.padding * 2,
            ),
          ),
        GestureDetector(
          behavior: .opaque,
          excludeFromSemantics: true,
          onTap: onScrollToTop,
          child: useMaterialAppBar
              ? AppBar(
                  automaticallyImplyLeading: false,
                  centerTitle: true,
                  toolbarHeight: minimumControlHeight + padding.vertical,
                  // Keep the centered title clear of the floating close control.
                  titleSpacing: pickerTheme.padding + minimumControlHeight,
                  backgroundColor: backgroundColor,
                  foregroundColor: titleStyle.color,
                  elevation: 0,
                  scrolledUnderElevation: 0,
                  title: Padding(
                    padding: .only(top: padding.top - padding.bottom),
                    child: title,
                  ),
                )
              : Padding(
                  padding: padding,
                  child: CupertinoNavigationBar(
                    bottom: defaultTargetPlatform == TargetPlatform.android
                        ? const PreferredSize(
                            preferredSize: .fromHeight(4),
                            child: SizedBox(height: 4),
                          )
                        : null,
                    backgroundColor: Colors.transparent,
                    border: null,
                    automaticBackgroundVisibility: false,
                    enableBackgroundFilterBlur: false,
                    automaticallyImplyLeading: false,
                    automaticallyImplyMiddle: false,
                    transitionBetweenRoutes: false,
                    padding: .symmetric(horizontal: pickerTheme.padding),
                    // The control paints above the toolbar's background clip.
                    leading: const SizedBox.square(
                      dimension: kCountryPickerControlHeight,
                    ),
                    middle: GestureDetector(
                      behavior: .opaque,
                      excludeFromSemantics: true,
                      onTap: onScrollToTop,
                      child: title,
                    ),
                  ),
                ),
        ),
        Positioned.fill(
          child: Padding(
            padding: padding,
            child: SafeArea(
              top: !CupertinoSheetRoute.hasParentSheet(context),
              bottom: false,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: pickerTheme.padding,
                  ),
                  child: _CountryPickerCloseButton(
                    key: const ValueKey<String>(
                      'country_picker_header_close_button',
                    ),
                    onClose: onClose,
                    size: minimumControlHeight,
                    surfaceBuilder: surfaceBuilder,
                    pressAlignment: Alignment.topCenter,
                    isHeader: true,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Places a search field beside its close control within the floating dock.
@internal
class CountryPickerSearchDock extends StatelessWidget {
  /// Creates the controls whose position is supplied by the picker scaffold.
  const CountryPickerSearchDock({
    required this.controller,
    required this.focusNode,
    required this.autofocus,
    required this.onClose,
    required this.height,
    this.surfaceBuilder,
    super.key,
  });

  /// Holds the query used by the country controller.
  final TextEditingController controller;

  /// Notifies the picker when search should expand its sheet.
  final FocusNode focusNode;

  /// Whether to focus search when the picker opens.
  final bool autofocus;

  /// Dismisses the enclosing picker route.
  final VoidCallback onClose;

  /// Height of the controls, including the current text scale.
  final double height;

  /// Overrides painting of the search and close surfaces.
  final CountryPickerSurfaceBuilder? surfaceBuilder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pickerTheme = CountryPickerTheme.resolve(context);
    final highContrast = MediaQuery.highContrastOf(context);
    final isIOS = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
    final searchStyle = pickerTheme.searchTextStyle;
    final placeholder = CountryLocalizations.of(context).searchPlaceholder;
    final gap = pickerTheme.padding / _kSearchGapDivisor;
    const shape = StadiumBorder();
    final iconColor = IconTheme.of(context).color;
    final borderColor = switch (iconColor) {
      final Color color when highContrast => color,
      _ when isIOS && !highContrast => Colors.white.withValues(
        alpha: theme.brightness == .dark ? .1 : .35,
      ),
      _ => pickerTheme.dividerColor,
    };
    final decoration = ShapeDecoration(
      color: pickerTheme.onSecondaryBackgroundColor?.withValues(
        alpha: highContrast ? 1 : (isIOS ? .65 : .8),
      ),
      shape: borderColor == null
          ? shape
          : shape.copyWith(
              side: BorderSide(
                color: borderColor,
                width: isIOS ? 1 : 1 / MediaQuery.devicePixelRatioOf(context),
              ),
            ),
    );
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: .stretch,
        spacing: gap,
        children: <Widget>[
          Expanded(
            child: _Surface(
              decoration: decoration,
              builder: surfaceBuilder,
              type: .searchField,
              shape: shape,
              child: Semantics(
                label: placeholder,
                child: CupertinoSearchTextField(
                  autofocus: autofocus,
                  focusNode: focusNode,
                  controller: controller,
                  onSuffixTap: controller.clear,
                  onSubmitted: (_) => focusNode.unfocus(),
                  style: searchStyle?.copyWith(
                    height:
                        searchStyle.height ?? kCountryPickerControlTextHeight,
                  ),
                  placeholderStyle: searchStyle?.copyWith(
                    color: searchStyle.color?.withValues(alpha: .5),
                    height: kCountryPickerControlTextHeight,
                  ),
                  placeholder: placeholder,
                  prefixInsets: EdgeInsetsDirectional.only(
                    start: pickerTheme.padding,
                  ),
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: pickerTheme.padding / 2,
                  ),
                  suffixInsets: EdgeInsetsDirectional.only(end: gap),
                  decoration: const BoxDecoration(),
                  itemColor: iconColor ?? CupertinoColors.secondaryLabel,
                  itemSize: 22,
                ),
              ),
            ),
          ),
          _CountryPickerCloseButton(
            onClose: onClose,
            size: height,
            surfaceBuilder: surfaceBuilder,
            key: const ValueKey<String>('country_picker_close_button'),
          ),
        ],
      ),
    );
  }
}

/// Provides tap and drag navigation through the currently available letters.
@internal
class CountryPickerAlphabet extends StatefulWidget {
  /// Creates a rail that derives its labels from the displayed groups.
  const CountryPickerAlphabet({
    required this.groups,
    required this.onSelect,
    super.key,
  });

  /// Width of the alphabet's hit target, reserved beside Android country rows.
  static const double width = 24;

  /// The displayed groups; entries with an empty label are omitted.
  final List<(String, List<Country>)> groups;

  /// Requests navigation to the section selected by tap or drag.
  final ValueChanged<String> onSelect;

  @override
  State<CountryPickerAlphabet> createState() => _CountryPickerAlphabetState();
}

/// Keeps the adjustable accessibility value in sync with direct rail gestures.
class _CountryPickerAlphabetState extends State<CountryPickerAlphabet> {
  String? _selected;
  int? _previousGestureIndex;

  @override
  Widget build(BuildContext context) {
    final letters = <String>[
      for (final (letter, _) in widget.groups)
        if (letter.isNotEmpty) letter,
    ];
    if (letters.isEmpty) return const SizedBox.shrink();
    final pickerTheme = CountryPickerTheme.resolve(context);
    // The hit target stays wide while glyphs center in the outer list padding.
    final shift = (CountryPickerAlphabet.width - pickerTheme.padding) / 2;
    final letterOffset = Offset(
      Directionality.of(context) == TextDirection.rtl ? -shift : shift,
      0,
    );
    final selected = math.max(0, letters.indexOf(_selected ?? ''));
    void selectIndex(int index) {
      if (_selected != letters[index]) {
        setState(() => _selected = letters[index]);
      }
      widget.onSelect(letters[index]);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final height = math.min(constraints.maxHeight, letters.length * 14.0);
        void select(Offset point) {
          final index = (point.dy / height * letters.length).floor().clamp(
            0,
            letters.length - 1,
          );
          if (index == _previousGestureIndex) return;
          _previousGestureIndex = index;
          selectIndex(index);
        }

        return Semantics(
          slider: true,
          label: CountryLocalizations.of(context).selectCountryLabel,
          value: letters[selected],
          increasedValue: selected < letters.length - 1
              ? letters[selected + 1]
              : null,
          decreasedValue: selected > 0 ? letters[selected - 1] : null,
          onIncrease: selected < letters.length - 1
              ? () => selectIndex(selected + 1)
              : null,
          onDecrease: selected > 0 ? () => selectIndex(selected - 1) : null,
          excludeSemantics: true,
          child: Center(
            child: SizedBox(
              width: CountryPickerAlphabet.width,
              height: height,
              child: GestureDetector(
                key: const ValueKey<String>('country_picker_alphabet'),
                onPanUpdate: (details) => select(details.localPosition),
                onPanDown: (details) {
                  _previousGestureIndex = null;
                  select(details.localPosition);
                },
                behavior: .opaque,
                child: Column(
                  children: <Widget>[
                    for (final letter in letters)
                      Expanded(
                        child: ExcludeSemantics(
                          child: Transform.translate(
                            offset: letterOffset,
                            child: Center(
                              child: Text(
                                letter,
                                style: TextStyle(
                                  fontSize: math.min(
                                    11,
                                    height / letters.length / 1.2,
                                  ),
                                  height: 1,
                                  fontWeight: .w600,
                                  color: pickerTheme.accentColor,
                                ),
                                textScaler: .noScaling,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Connects a picker control to its stock or custom surface painter.
///
/// Owns taps, pressed state and accessibility so custom painters only draw.
class _Surface extends StatefulWidget {
  const _Surface({
    required this.type,
    required this.shape,
    required this.decoration,
    required this.child,
    this.builder,
    this.onPressed,
    this.semanticsLabel,
    this.pressAlignment = Alignment.center,
    this.interactionDecoration,
    super.key, // ignore: unused_element_parameter
  });

  /// Identifies the control for custom surface builders.
  final CountryPickerSurfaceType type;

  /// The control outline and its default paint.
  final ShapeBorder shape;
  final ShapeDecoration decoration;

  /// The content painted in front of the surface.
  final Widget child;

  /// Overrides the stock surface painter when provided.
  final CountryPickerSurfaceBuilder? builder;

  /// Handles the control action directly when the surface is interactive.
  final VoidCallback? onPressed;

  /// Names an interactive surface for assistive technologies.
  final String? semanticsLabel;

  /// Origin of the stock surface's press transform.
  final AlignmentGeometry pressAlignment;

  /// Optional stock surface paint for hover and press feedback.
  final ShapeDecoration? interactionDecoration;

  @override
  State<_Surface> createState() => _SurfaceState();
}

/// Exposes one shared pressed state to stock and custom surface painters.
class _SurfaceState extends State<_Surface> {
  /// Both pointer feedback and the painter read this shared press state.
  final ValueNotifier<bool> _pressed = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _pressed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final surface = CountryPickerSurface(
      decoration: widget.decoration,
      onPressed: widget.onPressed,
      shape: widget.shape,
      type: widget.type,
      pressed: _pressed,
    );
    final child = switch (widget.builder) {
      CountryPickerSurfaceBuilder builder => builder(
        context,
        surface,
        widget.child,
      ),
      null => _GlassFake(
        surface: surface,
        pressAlignment: widget.pressAlignment,
        interactionDecoration: widget.interactionDecoration,
        child: widget.child,
      ),
    };
    final onPressed = widget.onPressed;
    if (onPressed == null) {
      if (widget.type != CountryPickerSurfaceType.searchField) return child;
      // Observe input without competing with the text field's gesture arena.
      return Listener(
        onPointerDown: (_) => _pressed.value = true,
        onPointerUp: (_) => _pressed.value = false,
        onPointerCancel: (_) => _pressed.value = false,
        child: child,
      );
    }
    return Semantics(
      button: true,
      container: true,
      label: widget.semanticsLabel,
      child: GestureDetector(
        behavior: .opaque,
        onTapCancel: () => _pressed.value = false,
        onTapDown: (_) => _pressed.value = true,
        onTapUp: (_) => _pressed.value = false,
        onTap: onPressed,
        child: ExcludeSemantics(child: child),
      ),
    );
  }
}
