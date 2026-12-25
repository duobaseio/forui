import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'package:meta/meta.dart';

import 'package:forui/forui.dart';

part 'carousel.control.dart';

part 'carousel.design.dart';

part 'carousel_control.dart';

/// A carousel that advances one slide at a time.
///
/// Give the carousel a bounded width and height. Swipe or use the previous and next buttons to change slides.
/// An empty carousel displays nothing.
///
/// See https://forui.dev/docs/widgets/navigation/carousel for a working example.
class FCarousel extends StatefulWidget {
  /// The slides.
  final List<Widget> children;

  /// The scroll direction.
  final Axis axis;

  /// Number of slides shown at once. The last position keeps the viewport filled.
  final int visibleSlides;

  /// Controls the first visible slide. Defaults to [FCarouselControl.managed].
  final FCarouselControl control;

  /// The style. Defaults to [FThemeData.carouselStyle].
  final FCarouselStyleDelta style;

  /// Creates an [FCarousel].
  const new({
    required this.children,
    this.axis = .horizontal,
    this.visibleSlides = 1,
    this.control = const .managed(),
    this.style = const .context(),
    super.key,
  }) : assert(visibleSlides > 0);

  @override
  State<FCarousel> createState() => _FCarouselState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty('axis', axis))
      ..add(IntProperty('visibleSlides', visibleSlides))
      ..add(DiagnosticsProperty('control', control))
      ..add(DiagnosticsProperty('style', style));
  }
}

class _FCarouselState extends State<FCarousel> {
  late PageController _controller;
  late ValueNotifier<int> _selection;
  Timer? _timer;
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  int get _count => widget.children.length;
  int get _index => _selection.value.clamp(0, _last);
  bool get _loop => widget.control._options.loop && _count > widget.visibleSlides;
  int get _last => _loop ? _count - 1 : (_count - widget.visibleSlides).clamp(0, _count);

  PageController _createController() => PageController(
    // Leave room for a backwards swipe. Recenter when we reach the first physical page.
    initialPage: _index + (_loop ? _count : 0),
    viewportFraction: 1 / widget.visibleSlides,
    keepPage: false,
  );

  @override
  void initState() {
    super.initState();
    _selection = widget.control.create(_handleChange);
    _controller = _createController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _schedule();
  }

  @override
  void didUpdateWidget(FCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    _selection = widget.control.update(oldWidget.control, _selection, _handleChange).$1;
    if (widget.visibleSlides != oldWidget.visibleSlides ||
        widget.control._options.loop != oldWidget.control._options.loop ||
        _count != oldWidget.children.length) {
      _controller.dispose();
      _controller = _createController();
      if (widget.control is FCarouselManagedControl && _selection.value != _index) {
        final selection = _selection;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && identical(selection, _selection)) {
            selection.value = _index;
          }
        });
      }
    } else {
      _syncPage();
    }
    _schedule();
  }

  @override
  void dispose() {
    _timer?.cancel();
    widget.control.dispose(_selection, _handleChange);
    _controller.dispose();
    super.dispose();
  }

  void _handleChange() {
    setState(() {});
    if (widget.control case FCarouselManagedControl(:final onChange)) {
      _syncPage();
      _schedule();
      if (_count > 0) {
        onChange?.call(_index);
      }
    }
  }

  void _syncPage({bool scrollEnded = false}) {
    // Let the parent accept a lifted change and the current scroll activity finish first.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _count == 0 || !_controller.hasClients) {
        return;
      }
      final page = _controller.page?.round();
      if (page != null && (page % _count != _index || (scrollEnded && _loop && page == 0))) {
        _controller.jumpToPage(_index + (_loop ? _count : 0));
      }
    });
  }

  void _schedule() {
    _timer?.cancel();
    if (!mounted) {
      return;
    }
    final delay = widget.control._options.autoplay;
    assert(delay == null || delay > Duration.zero);
    if (delay == null ||
        delay <= Duration.zero ||
        _hovered ||
        _focused ||
        _pressed ||
        _last == 0 ||
        !_loop && _index == _last ||
        context.accessibility.motion != .all ||
        !TickerMode.valuesOf(context).enabled) {
      return;
    }
    _timer = Timer(delay, () => _move(1));
  }

  void _move(int step) {
    final style = widget.style(context.theme.carouselStyle);
    final target = _controller.page!.round() + step;
    if (context.accessibility.motion != .all || style.duration == Duration.zero) {
      _controller.jumpToPage(target);
    } else {
      _controller.animateToPage(target, duration: style.duration, curve: style.curve);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_count == 0) {
      return const SizedBox.shrink();
    }

    final FCarouselStyle(:slideSpacing, :spacing, :previousIcon, :nextIcon) = widget.style(context.theme.carouselStyle);
    final labels = FLocalizations.of(context) ?? FDefaultLocalizations();
    final horizontal = widget.axis == Axis.horizontal;
    final gap = slideSpacing / 2;
    final behavior = ScrollConfiguration.of(context);
    final carousel = Flex(
      direction: widget.axis,
      spacing: spacing,
      children: [
        FButton.icon(
          semanticsLabel: labels.paginationPreviousSemanticsLabel,
          onPress: !_loop && _index == 0 ? null : () => _move(-1),
          child: (horizontal ? previousIcon : context.theme.icons.chevronUp)(context),
        ),
        Expanded(
          child: Semantics(
            container: true,
            liveRegion: widget.control._options.autoplay == null,
            label: '${labels.paginationPageSemanticsLabel(_index + 1)} / ${_last + 1}',
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification.depth == 0 && notification is ScrollEndNotification) {
                  _syncPage(scrollEnded: true);
                  _schedule();
                }
                return false;
              },
              child: PageView.builder(
                key: ObjectKey(_controller),
                controller: _controller,
                scrollDirection: widget.axis,
                scrollBehavior: behavior.copyWith(
                  scrollbars: false,
                  dragDevices: {...behavior.dragDevices, PointerDeviceKind.mouse},
                ),
                padEnds: false,
                itemCount: _loop ? null : _count,
                onPageChanged: (page) {
                  final index = page % _count;
                  if (index != _index) {
                    _selection.value = index;
                  }
                },
                itemBuilder: (context, page) => Padding(
                  padding: horizontal ? .symmetric(horizontal: gap) : .symmetric(vertical: gap),
                  child: widget.children[page % _count],
                ),
              ),
            ),
          ),
        ),
        FButton.icon(
          semanticsLabel: labels.paginationNextSemanticsLabel,
          onPress: !_loop && _index == _last ? null : () => _move(1),
          child: (horizontal ? nextIcon : context.theme.icons.chevronDown)(context),
        ),
      ],
    );
    if (widget.control._options.autoplay == null) {
      return carousel;
    }

    void press(bool down) {
      _pressed = down;
      _schedule();
    }

    return Focus(
      canRequestFocus: false,
      onFocusChange: (focused) {
        _focused = focused;
        _schedule();
      },
      child: MouseRegion(
        onEnter: (_) {
          _hovered = true;
          _schedule();
        },
        onExit: (_) {
          _hovered = false;
          _schedule();
        },
        child: Listener(
          onPointerDown: (_) => press(true),
          onPointerUp: (_) => press(false),
          onPointerCancel: (_) => press(false),
          child: carousel,
        ),
      ),
    );
  }
}

/// [FCarousel]'s style.
class FCarouselStyle({
  /// The previous slide icon for a horizontal carousel.
  @override required final FIcon previousIcon,

  /// The next slide icon for a horizontal carousel.
  @override required final FIcon nextIcon,

  /// The gap between adjacent slides. Defaults to 20.
  @override final double slideSpacing = 20,

  /// The gap between each button and the slide viewport. Defaults to 12.
  @override final double spacing = 12,

  /// The duration of button-initiated transitions.
  @override final Duration duration = const Duration(milliseconds: 300),

  /// The curve of button-initiated transitions.
  @override final Curve curve = Curves.easeOutCubic,
}) with Diagnosticable, _$FCarouselStyleFunctions {
  /// Creates an [FCarouselStyle].
  this : assert(slideSpacing >= 0), assert(spacing >= 0);

  /// Inherits navigation icons from the theme.
  new inherit({required FIcons icons}) : this(previousIcon: icons.chevronLeft, nextIcon: icons.chevronRight);
}
