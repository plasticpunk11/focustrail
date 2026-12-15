import 'package:flutter/widgets.dart' hide Route;

import '../../../../domain/models/route.dart';
import 'route_detail_cover.dart';

/// 路线详情滚动容器：封面头图 + 内容 sliver。
class RouteDetailScrollView extends StatelessWidget {
  const RouteDetailScrollView({
    super.key,
    required this.controller,
    required this.expandedHeight,
    required this.topInset,
    required this.route,
    required this.photoScale,
    required this.content,
  });

  final ScrollController controller;
  final double expandedHeight;
  final double topInset;
  final Route route;
  final Animation<double> photoScale;
  final Widget content;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      key: const Key('route-detail-scroll'),
      controller: controller,
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: SizedBox(
            height: expandedHeight,
            child: RouteDetailCoverPhoto(
              route: route,
              topInset: topInset,
              scale: photoScale,
            ),
          ),
        ),
        SliverToBoxAdapter(child: content),
      ],
    );
  }
}
