import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart' as shimmer;

class SkeletonShimmer extends StatelessWidget {
  final Widget child;
  final bool enabled;

  const SkeletonShimmer({
    super.key,
    required this.child,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return shimmer.Shimmer.fromColors(
      baseColor: isDark ? const Color(0xFF30363D) : const Color(0xFFE8EAED),
      highlightColor:
          isDark ? const Color(0xFF4A5159) : const Color(0xFFF7F8FA),
      enabled: enabled,
      period: const Duration(milliseconds: 1500),
      direction: shimmer.ShimmerDirection.ltr,
      child: child,
    );
  }
}

class SkeletonBox extends StatelessWidget {
  final double? width;
  final double? height;
  final double borderRadius;
  final bool circular;
  final EdgeInsetsGeometry? margin;
  final Decoration? decoration;

  const SkeletonBox({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 8,
    this.circular = false,
    this.margin,
    this.decoration,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDark ? const Color(0xFF30363D) : const Color(0xFFE8EAED);

    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: decoration ??
          BoxDecoration(
            color: color,
            shape: circular ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: circular ? null : BorderRadius.circular(borderRadius),
          ),
    );
  }
}

class SkeletonCircle extends StatelessWidget {
  final double size;

  const SkeletonCircle({
    super.key,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return SkeletonBox(
      width: size,
      height: size,
      circular: true,
    );
  }
}

class SkeletonText extends StatelessWidget {
  final double? width;
  final double height;
  final int lines;
  final double spacing;
  final double borderRadius;

  const SkeletonText({
    super.key,
    this.width,
    this.height = 10,
    this.lines = 1,
    this.spacing = 6,
    this.borderRadius = 6,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(lines * 2 - 1, (index) {
        if (index.isOdd) return SizedBox(height: spacing);
        final isLast = index ~/ 2 == lines - 1;
        return SkeletonBox(
          width: isLast && lines > 1 && width != null ? width! * 0.72 : width,
          height: height,
          borderRadius: borderRadius,
        );
      }),
    );
  }
}

class SkeletonContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? margin;

  const SkeletonContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = 18,
    this.width,
    this.height,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E2329) : Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: isDark
              ? const Color(0xFF30363D)
              : Colors.grey.withValues(alpha: 0.15),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.12 : 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class StatisticsCardSkeleton extends StatelessWidget {
  const StatisticsCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonContainer(
      padding: const EdgeInsets.all(20),
      borderRadius: 18,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SkeletonBox(width: 44, height: 44, borderRadius: 14),
              SkeletonBox(width: 52, height: 22, borderRadius: 8),
            ],
          ),
          SizedBox(height: 16),
          SkeletonBox(width: 88, height: 28, borderRadius: 7),
          SizedBox(height: 8),
          SkeletonBox(width: 118, height: 12, borderRadius: 6),
          SizedBox(height: 8),
          SkeletonBox(width: 92, height: 10, borderRadius: 5),
        ],
      ),
    );
  }
}

class ChartSkeleton extends StatelessWidget {
  final double height;

  const ChartSkeleton({
    super.key,
    this.height = 280,
  });

  @override
  Widget build(BuildContext context) {
    return SkeletonContainer(
      height: height,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              SkeletonBox(width: 38, height: 38, borderRadius: 12),
              SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(width: 180, height: 14, borderRadius: 6),
                  SizedBox(height: 6),
                  SkeletonBox(width: 240, height: 10, borderRadius: 5),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: Color(0xFFE8EAED),
                          width: 1,
                        ),
                        left: BorderSide(
                          color: Color(0xFFE8EAED),
                          width: 1,
                        ),
                      ),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        SkeletonBox(width: 14, height: 48, borderRadius: 7),
                        SkeletonBox(width: 14, height: 74, borderRadius: 7),
                        SkeletonBox(width: 14, height: 58, borderRadius: 7),
                        SkeletonBox(width: 14, height: 96, borderRadius: 7),
                        SkeletonBox(width: 14, height: 82, borderRadius: 7),
                        SkeletonBox(width: 14, height: 118, borderRadius: 7),
                        SkeletonBox(width: 14, height: 108, borderRadius: 7),
                        SkeletonBox(width: 14, height: 140, borderRadius: 7),
                        SkeletonBox(width: 14, height: 126, borderRadius: 7),
                        SkeletonBox(width: 14, height: 156, borderRadius: 7),
                        SkeletonBox(width: 14, height: 148, borderRadius: 7),
                        SkeletonBox(width: 14, height: 174, borderRadius: 7),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class NewUsersChartSkeleton extends StatelessWidget {
  const NewUsersChartSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonShimmer(
      child: SkeletonContainer(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(24),
        height: 360,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    SkeletonBox(width: 38, height: 38, borderRadius: 12),
                    SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkeletonBox(width: 170, height: 14, borderRadius: 6),
                        SizedBox(height: 6),
                        SkeletonBox(width: 250, height: 10, borderRadius: 5),
                      ],
                    ),
                  ],
                ),
                SkeletonBox(width: 150, height: 34, borderRadius: 10),
              ],
            ),
            const SizedBox(height: 20),
            const Row(
              children: [
                Expanded(child: SkeletonBox(height: 58, borderRadius: 12)),
                SizedBox(width: 12),
                Expanded(child: SkeletonBox(height: 58, borderRadius: 12)),
                SizedBox(width: 12),
                Expanded(child: SkeletonBox(height: 58, borderRadius: 12)),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Color(0xFFE8EAED)),
                    left: BorderSide(color: Color(0xFFE8EAED)),
                  ),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    SkeletonBox(width: 18, height: 42, borderRadius: 9),
                    SkeletonBox(width: 18, height: 62, borderRadius: 9),
                    SkeletonBox(width: 18, height: 76, borderRadius: 9),
                    SkeletonBox(width: 18, height: 68, borderRadius: 9),
                    SkeletonBox(width: 18, height: 96, borderRadius: 9),
                    SkeletonBox(width: 18, height: 112, borderRadius: 9),
                    SkeletonBox(width: 18, height: 130, borderRadius: 9),
                    SkeletonBox(width: 18, height: 118, borderRadius: 9),
                    SkeletonBox(width: 18, height: 148, borderRadius: 9),
                    SkeletonBox(width: 18, height: 164, borderRadius: 9),
                    SkeletonBox(width: 18, height: 178, borderRadius: 9),
                    SkeletonBox(width: 18, height: 194, borderRadius: 9),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CountryChartSkeleton extends StatelessWidget {
  const CountryChartSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonShimmer(
      child: SkeletonContainer(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(24),
        height: 430,
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    SkeletonBox(width: 38, height: 38, borderRadius: 12),
                    SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkeletonBox(width: 150, height: 14, borderRadius: 6),
                        SizedBox(height: 6),
                        SkeletonBox(width: 210, height: 10, borderRadius: 5),
                      ],
                    ),
                  ],
                ),
                SkeletonBox(width: 280, height: 34, borderRadius: 10),
              ],
            ),
            SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: SkeletonBox(height: 58, borderRadius: 12)),
                SizedBox(width: 12),
                Expanded(child: SkeletonBox(height: 58, borderRadius: 12)),
                SizedBox(width: 12),
                Expanded(child: SkeletonBox(height: 58, borderRadius: 12)),
              ],
            ),
            SizedBox(height: 24),
            Expanded(
              child: Center(
                child: SkeletonCircle(size: 220),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PieChartSkeleton extends StatelessWidget {
  const PieChartSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonShimmer(
      child: SkeletonContainer(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(24),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SkeletonBox(width: 38, height: 38, borderRadius: 12),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(width: 190, height: 14, borderRadius: 6),
                    SizedBox(height: 6),
                    SkeletonBox(width: 300, height: 10, borderRadius: 5),
                  ],
                ),
              ],
            ),
            SizedBox(height: 24),
            Center(child: SkeletonCircle(size: 220)),
            SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: SkeletonBox(height: 58, borderRadius: 14)),
                SizedBox(width: 12),
                Expanded(child: SkeletonBox(height: 58, borderRadius: 14)),
              ],
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: SkeletonBox(height: 58, borderRadius: 14)),
                SizedBox(width: 12),
                Expanded(child: SkeletonBox(height: 58, borderRadius: 14)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ListItemSkeleton extends StatelessWidget {
  final bool showTrailing;

  const ListItemSkeleton({
    super.key,
    this.showTrailing = true,
  });

  @override
  Widget build(BuildContext context) {
    return SkeletonContainer(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      borderRadius: 14,
      child: const Row(
        children: [
          SkeletonCircle(size: 46),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 190, height: 14, borderRadius: 6),
                SizedBox(height: 8),
                Row(
                  children: [
                    SkeletonBox(width: 110, height: 10, borderRadius: 5),
                    SizedBox(width: 8),
                    SkeletonBox(width: 70, height: 10, borderRadius: 5),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: 12),
          SkeletonBox(width: 82, height: 28, borderRadius: 14),
          SizedBox(width: 8),
          SkeletonCircle(size: 24),
        ],
      ),
    );
  }
}

class UserListSkeleton extends StatelessWidget {
  final int itemCount;

  const UserListSkeleton({
    super.key,
    this.itemCount = 6,
  });

  @override
  Widget build(BuildContext context) {
    return SkeletonShimmer(
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: itemCount,
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemBuilder: (_, __) => const ListItemSkeleton(),
      ),
    );
  }
}

class NotificationSkeleton extends StatelessWidget {
  final int itemCount;

  const NotificationSkeleton({
    super.key,
    this.itemCount = 4,
  });

  @override
  Widget build(BuildContext context) {
    return SkeletonShimmer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          itemCount,
          (_) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  SkeletonCircle(size: 36),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkeletonBox(width: 170, height: 11, borderRadius: 6),
                        SizedBox(height: 8),
                        SkeletonBox(width: 110, height: 9, borderRadius: 5),
                        SizedBox(height: 6),
                        SkeletonBox(width: 72, height: 8, borderRadius: 4),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class TableSkeleton extends StatelessWidget {
  final int rowCount;
  final int columnCount;

  const TableSkeleton({
    super.key,
    this.rowCount = 6,
    this.columnCount = 5,
  });

  @override
  Widget build(BuildContext context) {
    return SkeletonShimmer(
      child: SkeletonContainer(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Row(
              children: [
                SkeletonBox(width: 44, height: 44, circular: true),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 180, height: 12, borderRadius: 6),
                      SizedBox(height: 7),
                      SkeletonBox(width: 120, height: 9, borderRadius: 5),
                    ],
                  ),
                ),
                SkeletonBox(width: 88, height: 28, borderRadius: 14),
              ],
            ),
            const SizedBox(height: 16),
            for (var row = 0; row < rowCount; row++) ...[
              Row(
                children: List.generate(
                  columnCount * 2 - 1,
                  (index) => index.isOdd
                      ? const SizedBox(width: 12)
                      : Expanded(
                          child: index == 0
                              ? const SkeletonBox(
                                  width: 130,
                                  height: 14,
                                  borderRadius: 5,
                                )
                              : const SkeletonBox(
                                  height: 14,
                                  borderRadius: 5,
                                ),
                        ),
                ),
              ),
              if (row != rowCount - 1) const SizedBox(height: 18),
            ],
          ],
        ),
      ),
    );
  }
}

class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonBox(width: 155, height: 36, borderRadius: 10),
                const SizedBox(height: 20),
                SkeletonContainer(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          SkeletonCircle(size: 92),
                          SizedBox(width: 18),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SkeletonBox(
                                  width: 220,
                                  height: 18,
                                  borderRadius: 6,
                                ),
                                SizedBox(height: 8),
                                SkeletonBox(
                                  width: 150,
                                  height: 12,
                                  borderRadius: 6,
                                ),
                                SizedBox(height: 12),
                                SkeletonBox(
                                  width: 90,
                                  height: 24,
                                  borderRadius: 12,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      for (var row = 0; row < 5; row++) ...[
                        const Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SkeletonBox(
                                    width: 90,
                                    height: 10,
                                    borderRadius: 5,
                                  ),
                                  SizedBox(height: 8),
                                  SkeletonBox(
                                    height: 44,
                                    borderRadius: 10,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 24),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SkeletonBox(
                                    width: 90,
                                    height: 10,
                                    borderRadius: 5,
                                  ),
                                  SizedBox(height: 8),
                                  SkeletonBox(
                                    height: 44,
                                    borderRadius: 10,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                      ],
                      const Align(
                        alignment: Alignment.centerRight,
                        child: SkeletonBox(
                            width: 140, height: 44, borderRadius: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DashboardSkeleton extends StatelessWidget {
  final int cardCount;

  const DashboardSkeleton({
    super.key,
    this.cardCount = 5,
  });

  @override
  Widget build(BuildContext context) {
    return SkeletonShimmer(
      child: SkeletonContainer(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                SkeletonBox(width: 38, height: 38, borderRadius: 12),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(width: 170, height: 16, borderRadius: 6),
                    SizedBox(height: 6),
                    SkeletonBox(width: 220, height: 10, borderRadius: 5),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                final cards = List.generate(
                  cardCount,
                  (_) => const StatisticsCardSkeleton(),
                );

                if (constraints.maxWidth >= 1100) {
                  return Row(
                    children: [
                      for (var i = 0; i < cards.length; i++) ...[
                        if (i > 0) const SizedBox(width: 16),
                        Expanded(child: cards[i]),
                      ],
                    ],
                  );
                }

                if (constraints.maxWidth >= 650) {
                  return Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      for (final card in cards)
                        SizedBox(
                          width: (constraints.maxWidth - 16) / 2,
                          child: card,
                        ),
                    ],
                  );
                }

                return Column(
                  children: [
                    for (var i = 0; i < cards.length; i++) ...[
                      if (i > 0) const SizedBox(height: 16),
                      cards[i],
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
