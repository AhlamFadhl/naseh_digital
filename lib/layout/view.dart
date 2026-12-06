import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';
import 'package:naseh_digital/core/theme/app_images.dart';

class NavigationBottomBar extends StatefulWidget {
  const NavigationBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  State<NavigationBottomBar> createState() => _NavigationBottomBarState();
}

class _NavigationBottomBarState extends State<NavigationBottomBar> {
  final GlobalKey<CurvedNavigationBarState> _navKey = GlobalKey();
  late int _lastTappedIndex = widget.currentIndex;
  bool _isSyncing = false;

  @override
  void didUpdateWidget(covariant NavigationBottomBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final indexChanged = widget.currentIndex != oldWidget.currentIndex;
    if (indexChanged && widget.currentIndex != _lastTappedIndex) {
      _lastTappedIndex = widget.currentIndex;
      _syncCircle(widget.currentIndex);
    }
  }

  void _handleTap(int index) {
    if (_isSyncing) return;
    _lastTappedIndex = index;
    widget.onTap(index);
  }

  void _syncCircle(int index) {
    _isSyncing = true;
    try {
      _navKey.currentState?.setPage(index);
    } finally {
      _isSyncing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return CurvedNavigationBar(
      key: _navKey,
      backgroundColor: Colors.white,
      buttonBackgroundColor: secondColor,
      color: chatColor,
      index: widget.currentIndex,
      onTap: _handleTap,
      items: [
        _buildItem(index: 0, asset: AppImages.home, label: 'الرئيسية'),
        _buildItem(index: 1, asset: AppImages.chat, label: 'الاستشارات'),
        _buildItem(index: 2, asset: AppImages.person, label: 'حسابي'),
        _buildItem(index: 3, asset: AppImages.more, label: 'المزيد'),
      ],
    );
  }

  CurvedNavigationBarItem _buildItem({
    required int index,
    required String asset,
    required String label,
  }) {
    final isSelected = widget.currentIndex == index;
    return CurvedNavigationBarItem(
      child: SvgPicture.asset(
        asset,
        colorFilter: ColorFilter.mode(
          isSelected ? Colors.white : textColor,
          BlendMode.srcIn,
        ),
      ),
      label: label,
      labelStyle: TextStyle(color: isSelected ? chatColor : textColor),
    );
  }
}
