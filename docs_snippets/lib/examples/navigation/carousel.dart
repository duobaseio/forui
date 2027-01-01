import 'package:auto_route/auto_route.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import 'package:docs_snippets/example.dart';
import 'package:docs_snippets/main.dart';

List<Widget> _slides(BuildContext context) => [
  for (var i = 1; i <= 5; i++)
    FCard(
      child: Center(
        child: Text('$i', style: context.theme.typography.display.xl2.copyWith(fontSize: 32, fontWeight: .w600)),
      ),
    ),
];

@RoutePage()
@Options(include: [_slides])
class CarouselPage extends Example {
  CarouselPage({@queryParam super.theme}) : super(maxWidth: 408);

  @override
  Widget example(BuildContext context) => SizedBox(height: 312, child: FCarousel(children: _slides(context)));
}

@RoutePage()
@Options(include: [_slides])
class CarouselSizesPage extends Example {
  CarouselSizesPage({@queryParam super.theme}) : super(maxWidth: 480);

  @override
  Widget example(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final visible = constraints.maxWidth >= 460 ? 3 : 2;
      return SizedBox(
        height: 128,
        child: FCarousel(visibleSlides: visible, style: const .delta(slideSpacing: 32), children: _slides(context)),
      );
    },
  );
}

@RoutePage()
@Options(include: [_slides])
class CarouselSpacingPage extends Example {
  CarouselSpacingPage({@queryParam super.theme}) : super(maxWidth: 480);

  @override
  Widget example(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final visible = constraints.maxWidth >= 460 ? 3 : 2;
      return SizedBox(
        height: 128,
        child: FCarousel(visibleSlides: visible, style: const .delta(slideSpacing: 20), children: _slides(context)),
      );
    },
  );
}

@RoutePage()
@Options(include: [_slides])
class CarouselOrientationPage extends Example {
  CarouselOrientationPage({@queryParam super.theme}) : super(maxWidth: 320);

  @override
  Widget example(BuildContext context) => SizedBox(
    height: 366,
    child: FCarousel(axis: .vertical, visibleSlides: 2, children: _slides(context)),
  );
}

@RoutePage()
@Options(include: [_slides])
class CarouselLoopPage extends Example {
  CarouselLoopPage({@queryParam super.theme}) : super(maxWidth: 408);

  @override
  Widget example(BuildContext context) => SizedBox(
    height: 312,
    child: FCarousel(control: const .managed(loop: true), children: _slides(context)),
  );
}

@RoutePage()
@Options(include: [_slides])
class CarouselApiPage extends StatefulExample {
  CarouselApiPage({@queryParam super.theme}) : super(maxWidth: 408);

  @override
  State<CarouselApiPage> createState() => _CarouselApiPageState();
}

class _CarouselApiPageState extends StatefulExampleState<CarouselApiPage> {
  int _index = 0;

  @override
  Widget example(BuildContext context) => Column(
    mainAxisSize: .min,
    spacing: 12,
    children: [
      SizedBox(
        height: 312,
        child: FCarousel(
          control: .lifted(index: _index, onChange: (index) => setState(() => _index = index)),
          children: _slides(context),
        ),
      ),
      Text(
        'Slide ${_index + 1} of 5',
        style: context.theme.typography.body.sm.copyWith(color: context.theme.colors.mutedForeground),
      ),
    ],
  );
}

@RoutePage()
@Options(include: [_slides])
class CarouselAutoplayPage extends Example {
  CarouselAutoplayPage({@queryParam super.theme}) : super(maxWidth: 408);

  @override
  Widget example(BuildContext context) => SizedBox(
    height: 312,
    child: FCarousel(
      control: const .managed(loop: true, autoplay: Duration(seconds: 2)),
      children: _slides(context),
    ),
  );
}

@RoutePage()
@Options(include: [_slides])
class CarouselRtlPage extends Example {
  CarouselRtlPage({@queryParam super.theme}) : super(maxWidth: 408);

  @override
  Widget example(BuildContext context) => Directionality(
    textDirection: .rtl,
    child: SizedBox(height: 312, child: FCarousel(children: _slides(context))),
  );
}
