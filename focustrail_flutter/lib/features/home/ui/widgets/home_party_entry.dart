import 'package:flutter/widgets.dart';

import 'home_strips.dart';

/// 首页结伴徒步入口：带 20px 横向留白的横幅。
class HomePartyEntry extends StatelessWidget {
  const HomePartyEntry({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: HomePartyBanner(onTap: onTap),
    );
  }
}
