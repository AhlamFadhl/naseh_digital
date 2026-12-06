import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';
import 'package:shimmer/shimmer.dart';

/// Evaluation app bar. The back button only shows when there is a previous
/// page to go back to (e.g. hidden when the evaluation is the first screen).
/// [showProgressButton] adds a button that opens the groups progress page.
AppBar buildEvaluationAppBar(
  BuildContext context, {
  String? title,
  bool showProgressButton = true,
}) {
  return AppBar(
    title: title == null ? null : Text(title),
    automaticallyImplyLeading: false,
    leading: showProgressButton ? const EvaluationProgressButton() : null,
    actions: [
      if (context.canPop())
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 10),
          child: IconButton(
            onPressed: context.pop,
            icon: SvgPicture.asset(AppImages.left),
          ),
        ),
    ],
  );
}

/// Opens the page listing every group with its answered questions count.
class EvaluationProgressButton extends StatelessWidget {
  const EvaluationProgressButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'مجموعات التقييم',
      onPressed: () => context.pushNamed(RouteNames.evaluationProgress),
      icon: const Icon(Icons.grid_view_rounded, color: textColor),
    );
  }
}

/// Leaves the evaluation and opens the home screen. Answers already given
/// stay saved as drafts, so the user can resume later.
class SkipEvaluationButton extends StatelessWidget {
  const SkipEvaluationButton({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => context.goNamed(RouteNames.home),
      child: MyText(
        'تخطي',
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: grayTextColor,
      ),
    );
  }
}

/// Decorative stars with a [child] (logo or group image) at the bottom.
class StarsHero extends StatelessWidget {
  const StarsHero({
    super.key,
    required this.child,
    this.height = 240,
    this.stars = AppImages.stars,
  });

  final Widget child;
  final double height;
  final String stars;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SvgPicture.asset(stars),
          Positioned(bottom: 0, child: child),
        ],
      ),
    );
  }
}

class GroupImage extends StatelessWidget {
  const GroupImage({super.key, required this.groupId, required this.size});

  final int groupId;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      '${AppImages.path}Group/Group$groupId.png',
      width: size,
      height: size,
      fit: BoxFit.scaleDown,
    );
  }
}

/// A `prefix N suffix` line with the number highlighted.
class HighlightedCount extends StatelessWidget {
  const HighlightedCount({
    super.key,
    required this.prefix,
    required this.count,
    required this.suffix,
  });

  final String prefix;
  final int count;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        MyText(prefix, color: light2Color, fontSize: 14),
        MyText('  $count  ', color: textColor, fontSize: 14),
        MyText(suffix, color: light2Color, fontSize: 14),
      ],
    );
  }
}

class GroupResultRow extends StatelessWidget {
  const GroupResultRow({super.key, required this.title, required this.score});

  final String title;
  final int score;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          MyText(title, fontSize: 16, fontWeight: FontWeight.w700),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Divider(
                color: dividerColor.withValues(alpha: 0.12),
                thickness: 3.7,
              ),
            ),
          ),
          MyText('10/$score', fontSize: 15, fontWeight: FontWeight.bold),
        ],
      ),
    );
  }
}

class ResultShimmer extends StatelessWidget {
  const ResultShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: 6,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          height: 50,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}
