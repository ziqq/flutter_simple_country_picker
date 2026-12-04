/*
 * Author: Anton Ustinoff <https://github.com/ziqq> | <a.a.ustinoff@gmail.com>
 * Date: 7 October 2024
 */

import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoDynamicColor, CupertinoColors, CupertinoIcons;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_simple_country_picker/flutter_simple_country_picker.dart';
import 'package:flutter_simple_country_picker/src/constant/constants.dart';
import 'package:flutter_simple_country_picker/src/controller/country_controller.dart';
import 'package:flutter_simple_country_picker/src/data/country_provider.dart';
import 'package:flutter_simple_country_picker/src/util/country_flag_font_util.dart';
import 'package:flutter_simple_country_picker/src/util/country_util.dart';
import 'package:flutter_simple_country_picker/src/util/util.dart';
import 'package:flutter_simple_country_picker/src/widget/country_flag_cache.dart';
import 'package:flutter_simple_country_picker/src/widget/country_picker_controls.dart';
import 'package:flutter_simple_country_picker/src/widget/country_picker_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// {@template country_list_view}
/// A scrollable country list with optional search and alphabet navigation.
/// {@endtemplate}
@internal
class CountryListView extends StatefulWidget {
  /// {@macro country_list_view}
  const CountryListView({
    this.exclude,
    this.favorites,
    this.filter,
    this.selected,
    this.onSelect,
    this.scrollController,
    this.autofocus = false,
    this.showPhoneCode = false,
    this.showWorldWide = false,
    this.useRootNavigator = true,
    this.useHapticFeedback = true,
    this.showGroup,
    this.showSearch,
    this.surfaceBuilder,
    super.key,
  }) : assert(
         filter == null || exclude == null,
         'Cannot provide both filter and exclude',
       );

  /// ISO alpha-2 codes omitted from the list. Mutually exclusive with [filter].
  final List<String>? exclude;

  /// ISO alpha-2 codes placed first in the list.
  final List<String>? favorites;

  /// ISO alpha-2 codes permitted in the list. Mutually exclusive with [exclude].
  final List<String>? filter;

  /// {@macro select_country_notifier}
  final SelectedCountry? selected;

  /// {@macro select_country_callback}
  final SelectCountryCallback? onSelect;

  /// Scroll controller shared with the sheet when supplied.
  final ScrollController? scrollController;

  /// Whether to focus the search field when it appears.
  final bool autofocus;

  /// Whether to show calling codes next to country names.
  final bool showPhoneCode;

  /// Whether to include the worldwide option before the country list.
  final bool showWorldWide;

  /// Whether to use the root navigator when dismissing the picker.
  final bool useRootNavigator;

  /// Whether saving a selection or dismissing the sheet triggers haptics.
  final bool useHapticFeedback;

  /// Whether to group countries by their first letter.
  final bool? showGroup;

  /// Whether to show the search field. Defaults to [showGroup].
  final bool? showSearch;

  /// {@macro country_picker_surface_builder}
  final CountryPickerSurfaceBuilder? surfaceBuilder;

  @override
  State<CountryListView> createState() => _CountriesListViewState();
}

/// State for [CountryListView].
class _CountriesListViewState extends State<CountryListView>
    with WidgetsBindingObserver {
  /// Publishes the groups used by the list and the alphabet index.
  final ValueNotifier<List<(String, List<Country>)>> _groups =
      ValueNotifier<List<(String, List<Country>)>>([]);

  final FocusNode _searchFocusNode = FocusNode();

  /// Uses the sheet scroll controller when the list is presented in a modal.
  late final ScrollController _scrollController;
  late final CountryController _controller;

  /// Returns the minimum control height based on the platform.
  double get _minimumControlHeight => switch (defaultTargetPlatform) {
    .android => kMinInteractiveDimension,
    _ => kCountryPickerControlHeight,
  };

  @override
  void initState() {
    super.initState();
    _scrollController = widget.scrollController ?? ScrollController();
    _searchFocusNode.addListener(_expandForSearch);
    _controller = CountryController(
      provider: CountryProvider(),
      favorites: widget.favorites,
      exclude: widget.exclude,
      filter: widget.filter,
      showGroup: widget.showGroup,
      showPhoneCode: widget.showPhoneCode,
      showWorldWide: widget.showWorldWide,
    )..getCountries();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.initLocalization(.of(context));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (widget.scrollController == null) _scrollController.dispose();
    _searchFocusNode.dispose();
    _controller.dispose();
    _groups.dispose();
    super.dispose();
  }

  @override
  void handleStatusBarTap() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      _scrollController.position.minScrollExtent,
      duration: const .new(milliseconds: 1000),
      curve: Curves.easeOutCirc,
    );
  }

  /// Dismisses the keyboard when an editor in this sheet has focus.
  void _unfocus() {
    if (!mounted) return;
    final currentFocus = FocusScope.of(context);
    if (currentFocus.hasPrimaryFocus) return;
    if (currentFocus.focusedChild == null) return;
    FocusManager.instance.primaryFocus?.unfocus();
  }

  /// Expands the sheet before the keyboard occupies the lower viewport.
  void _expandForSearch() {
    if (_searchFocusNode.hasFocus) CountryPickerSheet.expandOf(context);
  }

  /// Dismisses the picker through its configured navigator.
  void _onClose() {
    if (widget.useHapticFeedback) HapticFeedback.heavyImpact().ignore();
    Navigator.of(context, rootNavigator: widget.useRootNavigator).pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final pickerTheme = CountryPickerTheme.resolve(context);
    final backgroundColor = pickerTheme.secondaryBackgroundColor;
    final padding = pickerTheme.padding;
    final controlHeight = math.max(
      _minimumControlHeight,
      computeTextHeight(
            context,
            (pickerTheme.textStyle ?? const TextStyle()).copyWith(
              height: kCountryPickerControlTextHeight,
            ),
            null,
            maxLines: 1,
          ) +
          padding,
    );

    final headerHeight = _minimumControlHeight + (padding + padding / 2);
    final headerExtent = MediaQuery.paddingOf(context).top + headerHeight;
    final showSearch = widget.showSearch ?? widget.showGroup ?? false;

    final paddingBottom = MediaQuery.paddingOf(context).bottom;
    final dockBottom = paddingBottom > 0 ? paddingBottom : padding / 2;
    final dockExtent = showSearch
        ? controlHeight + dockBottom + padding / 2
        : paddingBottom;
    final viewInsetsBottom = MediaQuery.viewInsetsOf(context).bottom;
    final viewBottom = MediaQuery.viewPaddingOf(context).bottom;
    final railBottom = showSearch
        ? controlHeight +
              (viewBottom > 0 ? viewBottom : padding / 2) +
              padding / 2
        : viewBottom;
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: backgroundColor,
      appBar: PreferredSize(
        preferredSize: .fromHeight(headerHeight),
        child: CountryPickerSheet.headerDragOf(
          context,
          CountryPickerHeader(
            minimumControlHeight: _minimumControlHeight,
            surfaceBuilder: widget.surfaceBuilder,
            onScrollToTop: handleStatusBarTap,
            backgroundColor: backgroundColor,
            onClose: _onClose,
          ),
        ),
      ),
      body: Builder(
        builder: (context) {
          // Rows, group extents, and alphabet navigation share these text metrics.
          final pickerTheme = CountryPickerTheme.resolve(context);
          final rowHeight = _resolveRowHeight(context, pickerTheme);
          return GestureDetector(
            onTap: _unfocus,
            excludeFromSemantics: true,
            child: Stack(
              clipBehavior: .none,
              children: <Widget>[
                CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  keyboardDismissBehavior: .onDrag,
                  controller: _scrollController,
                  slivers: <Widget>[
                    // Complete the gap below the close button in scrollable content.
                    SliverPadding(
                      padding: .only(top: headerExtent + padding / 2),
                      sliver: _CountriesList(
                        backgroundColor: backgroundColor,
                        controller: _controller,
                        rowHeight: rowHeight,
                        groups: _groups,
                        selected: widget.selected,
                        onSelect: widget.onSelect,
                        favorites: widget.favorites,
                        showPhoneCode: widget.showPhoneCode,
                      ),
                    ),
                    SliverToBoxAdapter(child: SizedBox(height: dockExtent)),
                  ],
                ),
                PositionedDirectional(
                  top: headerExtent,
                  // Keep the rail's full-height geometry behind the keyboard.
                  bottom: railBottom - viewInsetsBottom,
                  end: 0,
                  child: ValueListenableBuilder(
                    valueListenable: _groups,
                    builder: (context, groups, _) {
                      if (_controller.search?.text.isNotEmpty ?? false) {
                        return const SizedBox.shrink();
                      }
                      return CountryPickerAlphabet(
                        groups: groups,
                        onSelect: (letter) {
                          if (!_scrollController.hasClients) return;
                          final offset = _resolveCountryGroupOffset(
                            context,
                            pickerTheme,
                            groups,
                            letter,
                            rowHeight: rowHeight,
                          );
                          _scrollController.jumpTo(
                            offset.clamp(
                              _scrollController.position.minScrollExtent,
                              _scrollController.position.maxScrollExtent,
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                if ((showSearch, _controller.search) case (
                  true,
                  TextEditingController search,
                ))
                  PositionedDirectional(
                    start: pickerTheme.padding * .75,
                    end: pickerTheme.padding * .75,
                    bottom: dockBottom,
                    child: CountryPickerSearchDock(
                      focusNode: _searchFocusNode,
                      height: controlHeight,
                      controller: search,
                      onClose: _onClose,
                      autofocus: widget.autofocus,
                      surfaceBuilder: widget.surfaceBuilder,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// _CountriesList widget.
/// {@macro countries_list_view}
class _CountriesList extends StatefulWidget {
  /// {@macro countries_list_view}
  const _CountriesList({
    required this.backgroundColor,
    required this.controller,
    required this.groups,
    required this.rowHeight,
    required this.showPhoneCode,
    this.favorites,
    this.selected,
    this.onSelect,
    super.key, // ignore: unused_element_parameter
  });

  /// Countries controller.
  final CountryController controller;
  final ValueNotifier<List<(String, List<Country>)>> groups;

  /// Favorite country codes (iso2) shown in a section above the letters.
  final List<String>? favorites;

  /// Whether calling-code entries are distinguished in selection.
  final bool showPhoneCode;

  /// Color painted behind scrolling group labels.
  final Color? backgroundColor;

  /// Height shared by all countries at the current text settings.
  final double rowHeight;

  /// {@macro select_country_notifier}
  final SelectedCountry? selected;

  /// {@macro select_country_callback}
  final SelectCountryCallback? onSelect;

  @override
  State<_CountriesList> createState() => _CountriesListState();
}

/// State for widget [_CountriesList].
class _CountriesListState extends State<_CountriesList> {
  ValueNotifier<List<(String, List<Country>)>> get _groups => widget.groups;
  List<(int, int)> _entries = <(int, int)>[];
  List<Country>? _countries;
  bool? _showGroup;

  /// Fallback notifier used when [_CountriesList.selected] is not provided.
  final ValueNotifier<Country?> _fallback = ValueNotifier<Country?>(null);

  /// The effective selected country notifier.
  ValueListenable<Country?> get _selected => widget.selected ?? _fallback;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_groupByName);
    WidgetsBinding.instance.addPostFrameCallback((_) => _groupByName());
  }

  @override
  void didUpdateWidget(covariant _CountriesList oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The parent owns a late final controller, so it cannot be replaced.
    if (oldWidget.controller != widget.controller) {
      // coverage:ignore-start
      oldWidget.controller.removeListener(_groupByName);
      widget.controller.addListener(_groupByName);
      _groupByName();
      // coverage:ignore-end
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_groupByName);
    _fallback.dispose();
    super.dispose();
  }

  /// Group countries by name as initial letter.
  void _groupByName() {
    if (!mounted) return;
    final state = widget.controller.state;
    // An empty list is grouped too, so a search without results
    // does not keep showing the previous groups.
    if (!state.showGroup || !state.isIdle) return;

    // The initial frame sees the asynchronous load in progress. Subsequent
    // notifications come from new states with distinct country snapshots.
    if (identical(_countries, state.countries) &&
        // coverage:ignore-start
        _showGroup == state.showGroup) {
      return;
      // coverage:ignore-end
    }

    _countries = state.countries;
    _showGroup = state.showGroup;

    final groups = _buildGroups(state.countries);
    final entries = <(int, int)>[];
    for (var group = 0; group < groups.length; group++) {
      final (key, countries) = groups[group];
      if (key.isNotEmpty) {
        entries.add((group, -1));
      }
      for (var index = 0; index < countries.length; index++) {
        entries.add((group, index));
      }
    }
    _entries = entries;
    _groups.value = groups;
  }

  /// Build groups of countries.
  ///
  /// The leading "World Wide" option and favorites form a section with an
  /// empty key, which is rendered without a letter header. The rest is
  /// grouped by the first letter of the localized name. Equal letters are
  /// merged even when not adjacent, so a letter header never repeats.
  List<(String, List<Country>)> _buildGroups(List<Country> countries) {
    final favorites =
        widget.favorites?.map((code) => code.trim().toUpperCase()).toSet() ??
        const <String>{};

    // The controller puts the pinned countries first. The block ends at the
    // first country that is not pinned or is repeated, because favorites
    // are listed again among all countries when phone codes are shown.
    final pinned = <Country>[];
    final seen = <String>{};
    var index = 0;
    while (index < countries.length) {
      final country = countries[index];
      final isPinned =
          country.iswWorldWide ||
          favorites.contains(country.countryCode.toUpperCase());
      if (!isPinned || !seen.add(country.e164Key)) break;
      pinned.add(country);
      index++;
    }

    final letters = <String, List<Country>>{};
    for (final country in countries.skip(index)) {
      final name = country.nameLocalized ?? country.name;
      if (name.isEmpty) continue;
      // Accented letters are grouped with their base letter,
      // e.g. `Österreich` under `O`.
      final key = CountryUtil.foldDiacritics(name.characters.first);
      (letters[key.toUpperCase()] ??= <Country>[]).add(country);
    }

    return <(String, List<Country>)>[
      if (pinned.isNotEmpty) ('', pinned),
      for (final MapEntry(:key, :value) in letters.entries) (key, value),
    ];
  }

  /// Notifies [_CountriesList.onSelect] and updates
  /// [_CountriesList.selected].
  void _onSelect(Country country) {
    // Notify external listeners first so they can compare
    // against the previous SelectedCountry value,
    // then update the notifier itself.
    widget.onSelect?.call(country);
    widget.selected?.value = country;
  }

  /// Compares the displayed identity of a row with the selected country.
  bool _isSelected(Country country, Country? selected) => widget.showPhoneCode
      ? selected?.e164Key == country.e164Key
      : selected?.countryCode == country.countryCode;

  /// Paints a section one row at a time so long lists stay lazy.
  Widget _buildSectionRow({
    required Country country,
    required Country? selected,
    required CountryPickerTheme pickerTheme,
    required double dividerHeight,
    required bool first,
    required bool last,
  }) {
    final color = pickerTheme.onSecondaryBackgroundColor;
    final sectionColor = color?.a == 0 ? null : color;
    final contentInset = sectionColor == null
        ? pickerTheme.padding * 2
        : pickerTheme.padding;
    final row = Column(
      mainAxisSize: .min,
      children: <Widget>[
        _CountryListTile(
          key: ValueKey<String>(country.e164Key),
          country: country,
          height: widget.rowHeight,
          horizontalPadding: contentInset,
          showPhoneCode: widget.showPhoneCode,
          selected: _isSelected(country, selected),
          onSelect: _onSelect,
        ),
        if (!last) ...<Widget>[
          Divider(
            height: dividerHeight,
            thickness: dividerHeight,
            indent: contentInset,
            endIndent: contentInset,
            color: pickerTheme.dividerColor,
          ),
        ],
      ],
    );
    if (sectionColor == null) return row;

    // Only the first and last rows need a rounded clip.
    const radius = Radius.circular(24);
    final surface = ColoredBox(color: sectionColor, child: row);
    return Padding(
      padding: .symmetric(horizontal: pickerTheme.padding),
      child: first || last
          ? ClipRSuperellipse(
              borderRadius: .vertical(
                top: first ? radius : .zero,
                bottom: last ? radius : .zero,
              ),
              child: surface,
            )
          : surface,
    );
  }

  /// Builds a single section for the ungrouped list or search results.
  Widget _buildSection(
    List<Country> countries,
    CountryPickerTheme pickerTheme,
    Country? selected,
  ) {
    final dividerHeight = 1 / MediaQuery.devicePixelRatioOf(context);
    return SliverFixedExtentList.builder(
      itemExtent: widget.rowHeight + dividerHeight,
      itemCount: countries.length,
      itemBuilder: (_, index) => _buildSectionRow(
        country: countries[index],
        selected: selected,
        pickerTheme: pickerTheme,
        dividerHeight: dividerHeight,
        first: index == 0,
        last: index == countries.length - 1,
      ),
    );
  }

  /// Keeps section headers and country rows in one lazy delegate.
  Widget _buildGroupedList(
    List<(String, List<Country>)> groups,
    CountryPickerTheme pickerTheme,
    Country? selected,
  ) {
    final entries = _entries;
    final dividerHeight = 1 / MediaQuery.devicePixelRatioOf(context);

    // Group labels and rows use the same delegate so they scroll together.
    Widget? itemBuilder(BuildContext context, int entry) {
      final (group, index) = entries[entry];
      final (letter, countries) = groups[group];
      if (index < 0) {
        return Semantics(
          key: ValueKey<String>('header_$letter'),
          header: true,
          child: SizedBox(
            height: _resolveCountryGroupHeaderHeight(
              context,
              pickerTheme,
              first: group == 0,
            ),
            child: DecoratedBox(
              key: ValueKey<String>('header_child_$letter'),
              decoration: BoxDecoration(color: widget.backgroundColor),
              child: Padding(
                padding: .only(
                  left: pickerTheme.padding * 2,
                  right: pickerTheme.padding * 2,
                  bottom: pickerTheme.padding / 2,
                ),
                child: Align(
                  alignment: .bottomStart,
                  child: Text(
                    letter,
                    style: TextStyle(
                      height: 1,
                      fontWeight: .w600,
                      fontSize: kCountryPickerGroupLabelFontSize,
                      color: pickerTheme.secondaryTextStyle?.color,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }
      return _buildSectionRow(
        country: countries[index],
        selected: selected,
        pickerTheme: pickerTheme,
        dividerHeight: dividerHeight,
        first: index == 0,
        last: index == countries.length - 1,
      );
    }

    return SliverList(
      delegate: _CountryPickerExtentDelegate(
        itemBuilder,
        childCount: entries.length,
        extent: _resolveCountryGroupOffset(
          context,
          pickerTheme,
          groups,
          null,
          rowHeight: widget.rowHeight,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pickerTheme = CountryPickerTheme.resolve(context);
    return ValueListenableBuilder(
      valueListenable: widget.controller,
      builder: (context, state, _) {
        // --- Loading state --- //
        if (state.isLoading) {
          return const SliverFillRemaining(
            child: Center(child: CircularProgressIndicator.adaptive()),
          );
        }

        if (state.showGroup &&
            (widget.controller.search?.text.isEmpty ?? true)) {
          return ValueListenableBuilder(
            valueListenable: _groups,
            builder: (_, groups, _) => ValueListenableBuilder(
              valueListenable: _selected,
              builder: (_, selected, _) =>
                  _buildGroupedList(groups, pickerTheme, selected),
            ),
          );
        }
        return ValueListenableBuilder(
          valueListenable: _selected,
          builder: (_, selected, _) =>
              _buildSection(state.countries, pickerTheme, selected),
        );
      },
    );
  }
}

/// _CountryListTile widget.
/// {@macro countries_list_view}
class _CountryListTile extends StatelessWidget {
  const _CountryListTile({
    required this.country,
    required this.height,
    required this.showPhoneCode,
    this.onSelect,
    this.selected = false,
    this.horizontalPadding,
    super.key, // ignore: unused_element
  });

  /// Is selected?
  final bool selected;

  /// Current country.
  final Country country;

  /// The height measured for all rows in the country list.
  final double height;

  /// Whether to show the dialing code in this tile.
  final bool showPhoneCode;

  /// {@macro select_country_callback}
  final SelectCountryCallback? onSelect;

  /// Insets content inside an already inset light group surface.
  final double? horizontalPadding;

  /// Handles a tap on the tile.
  void _onTap(BuildContext context, String? nameLocalized) {
    final useHapticFeedback = context
        .findAncestorStateOfType<_CountriesListViewState>()
        ?.widget
        .useHapticFeedback;

    if (useHapticFeedback ?? true) HapticFeedback.heavyImpact().ignore();

    final navigator = Navigator.of(context);
    if (navigator.canPop()) navigator.pop<void>();
    onSelect?.call(country.copyWith(nameLocalized: nameLocalized));
  }

  /// Wraps [child] into an [InkWell] with the Cupertino-like highlight.
  ///
  /// The tile is exposed to accessibility services as a single button
  /// labelled with the country name and phone code, so decorative parts
  /// such as the emoji flag are not announced.
  ///
  /// [semanticsSelected] is `null` when the tile does not track selection.
  /// The sole caller passes a name that already falls back to the original.
  Widget _buildInkWell(
    BuildContext context, {
    required String? nameLocalized,
    required Widget child,
    bool? semanticsSelected,
  }) => Semantics(
    container: true,
    button: true,
    selected: semanticsSelected,
    label: !showPhoneCode || country.phoneCode.isEmpty
        ? nameLocalized ??
              // coverage:ignore-start
              country.name
        // coverage:ignore-end
        : '${nameLocalized ?? country.name}, +${country.phoneCode}',
    child: Material(
      // Add Material Widget with transparent color
      // so the ripple effect of InkWell will show on tap
      color: Colors.transparent,
      type: .card,
      child: Theme(
        data: Theme.of(context).copyWith(
          highlightColor: CupertinoDynamicColor.resolve(
            CupertinoColors.systemGrey4,
            context,
          ),
          hoverColor: Colors.transparent,
          splashColor: Colors.transparent,
        ),
        child: InkWell(
          splashFactory:
              Theme.of(context).splashFactory == InkSparkle.splashFactory
              ? NoSplash.splashFactory
              : null,
          onTap: () => _onTap(context, nameLocalized),
          child: ExcludeSemantics(child: child),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final pickerTheme = CountryPickerTheme.resolve(context);
    final localization = CountryLocalizations.of(context);
    final localized = localization.getFormatedCountryNameByCode(
      country.countryCode,
    );
    final nameLocalized = localized == null || localized.isEmpty
        ? country.name
        : localized;
    final titleStyle = pickerTheme.textStyle;
    final large = _useLargeCountryRows(context, pickerTheme);
    final phone = Directionality.of(context) == .rtl
        ? '${country.phoneCode}+'
        : '+${country.phoneCode}';
    return SizedBox(
      height: height,
      child: _buildInkWell(
        context,
        nameLocalized: nameLocalized,
        semanticsSelected: selected,
        child: Padding(
          padding: .symmetric(
            horizontal: horizontalPadding ?? pickerTheme.padding * 2,
          ),
          child: Row(
            spacing: pickerTheme.padding / 2,
            children: <Widget>[
              Expanded(
                child: Column(
                  mainAxisAlignment: .center,
                  crossAxisAlignment: .start,
                  children: <Widget>[
                    Row(
                      spacing: pickerTheme.padding / 3.2,
                      children: <Widget>[
                        _CountryFlag(country),
                        Expanded(
                          child: Text(
                            nameLocalized,
                            maxLines: 1,
                            style: titleStyle,
                            overflow: .ellipsis,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      country.name,
                      style: pickerTheme.secondaryTextStyle,
                      maxLines: 1,
                      overflow: .ellipsis,
                    ),
                    if (large && showPhoneCode && country.phoneCode.isNotEmpty)
                      Text(
                        phone,
                        style: titleStyle?.copyWith(
                          color: pickerTheme.secondaryTextStyle?.color,
                        ),
                        maxLines: 1,
                        overflow: .ellipsis,
                      ),
                  ],
                ),
              ),
              if (!large && showPhoneCode && country.phoneCode.isNotEmpty)
                Text(
                  phone,
                  style: titleStyle?.copyWith(
                    color: pickerTheme.secondaryTextStyle?.color?.withValues(
                      alpha: .6,
                    ),
                  ),
                ),
              if (selected)
                Icon(
                  CupertinoIcons.checkmark_alt,
                  color: pickerTheme.accentColor,
                  size: 18,
                  key: const ValueKey<String>('country_picker_selected_badge'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact platform emoji used in country rows.
/// {@macro countries_list_view}
class _CountryFlag extends StatelessWidget {
  /// {@macro countries_list_view}
  const _CountryFlag(
    this.country, {
    super.key, // ignore: unused_element_parameter
  });

  /// Current country.
  final Country country;

  @override
  Widget build(BuildContext context) {
    final pickerTheme = CountryPickerTheme.resolve(context);
    return CountryFlagCache(
      child: Text.rich(
        TextSpan(
          text: country.iswWorldWide
              ? '\uD83C\uDF0D'
              : CountryUtil.countryCodeToEmoji(country.countryCode),
          style: TextStyle(
            fontFamily: country.iswWorldWide
                ? null
                : CountryFlagFontUtil.fontFamily,
          ),
        ),
        style: TextStyle(fontSize: pickerTheme.flagSize, height: 1),
      ),
    );
  }
}

/// Whether enlarged text needs the calling code below the country names.
/// This keeps the flag and name usable when a trailing code consumes the row.
bool _useLargeCountryRows(
  BuildContext context,
  CountryPickerTheme pickerTheme,
) {
  final style = pickerTheme.textStyle ?? DefaultTextStyle.of(context).style;
  final fontSize = style.fontSize ?? 14;
  return MediaQuery.textScalerOf(context).scale(fontSize) *
          (style.height ?? kCountryPickerRowTextHeight) >
      kMinInteractiveDimension;
}

/// Measures a country row at the current text scale.
double _resolveRowHeight(BuildContext context, CountryPickerTheme pickerTheme) {
  final titleStyle = pickerTheme.textStyle ?? const TextStyle();
  final flagStyle = TextStyle(
    fontSize: pickerTheme.flagSize ?? kCountryPickerDefaultFlagSize,
    fontFamily: CountryFlagFontUtil.fontFamily,
    height: 1,
  );
  final primaryHeight = computeMaxTextHeight(context, <(TextStyle, String?)>[
    (titleStyle, null),
    (flagStyle, null),
  ], maxLines: 1);
  final subtitleHeight = computeTextHeight(
    context,
    pickerTheme.secondaryTextStyle ?? const TextStyle(),
    null,
    maxLines: 1,
  );
  return primaryHeight +
      subtitleHeight +
      (_useLargeCountryRows(context, pickerTheme)
          ? computeTextHeight(context, titleStyle, null, maxLines: 1)
          : 0) +
      pickerTheme.padding * 1.25;
}

/// Measures a scrolling letter header.
/// The first header omits the larger spacing that separates later groups.
double _resolveCountryGroupHeaderHeight(
  BuildContext context,
  CountryPickerTheme pickerTheme, {
  bool first = false,
}) => math.max(
  first ? 26 : pickerTheme.padding * 3.5,
  MediaQuery.textScalerOf(context).scale(kCountryPickerGroupLabelFontSize) +
      (first ? pickerTheme.padding / 2 : pickerTheme.padding * 2),
);

/// Exact offsets share the row and header geometry used by the lazy delegate.
/// No offstage country widgets are built to support alphabet navigation.
/// A null [target] returns the total extent of all groups.
double _resolveCountryGroupOffset(
  BuildContext context,
  CountryPickerTheme pickerTheme,
  List<(String, List<Country>)> groups,
  String? target, {
  required double rowHeight,
}) {
  final divider = 1 / MediaQuery.devicePixelRatioOf(context);
  var offset = 0.0;
  for (final (letter, countries) in groups) {
    if (letter == target) return offset;
    if (letter.isNotEmpty) {
      offset += _resolveCountryGroupHeaderHeight(
        context,
        pickerTheme,
        first: offset == 0,
      );
    }
    offset += countries.length * rowHeight;
    if (countries.length > 1) offset += (countries.length - 1) * divider;
  }
  return offset;
}

/// Keeps alphabet jumps independent of the currently built viewport children.
class _CountryPickerExtentDelegate extends SliverChildBuilderDelegate {
  /// Creates a lazy delegate with an exact total content extent.
  _CountryPickerExtentDelegate(
    super.builder, {
    required super.childCount,
    required this.extent,
  });

  /// The measured total extent of all rows, dividers and letter headers.
  final double extent;

  @override
  double estimateMaxScrollOffset(
    int firstIndex,
    int lastIndex,
    double leadingScrollOffset,
    double trailingScrollOffset,
  ) => extent;
}
