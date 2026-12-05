import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constant_values/constant_asset.dart';
import '../../core/constant_values/constant_enum.dart';
import '../../core/constant_values/constant_int_and_double.dart';
import '../../core/state_management/providers/_settings/appearance_provider.dart';
import '../../core/utilities/functions/convert_func/convert_system_value_func.dart';
import '../../core/utilities/functions/media_query_func.dart';
import '../../core/utilities/functions/page_routes_func.dart';
import '../../core/utilities/functions/system_func.dart';
import '../../core/utilities/theme_configs/textstyles.dart';
import '../../core/utilities/theme_configs/themecolors.dart';
import '../../ui/_components/media/media_widgets.dart';
import '../_components/button/button_progress/animation_progress.dart';
import '../_components/custom_scaffold/custom_scaffold.dart';
import '../_components/custom_text/custom_text.dart';
import '../_components/divider/custom_divider.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  final bool asInitial;
  const OnboardingScreen({super.key, required this.asInitial});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  static const int _onboardingCount = 5;

  Future<void> _onNext() async {
    if (_currentPage < _onboardingCount - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      await _onSkip();
    }
  }

  void _onBack() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _onSkip() async {
    if (!mounted) return;
    if (widget.asInitial) {
      await checkLatestVersionOnStaging();
      if (!mounted) return;
      startScreenSwipe(context, const LoginScreen(showSavedAccount: false));
    } else {
      Navigator.pop(context);
    }
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: setSystemUIOverlayStyle(context, SystemUIOverlayStyle.TRANSPARENT, iconBrightness: Brightness.light, type: SystemUIOverlayType.TOP),
      child: Consumer<AppearanceSettingProvider>(
        builder: (context, provider, child) {
          if (provider.isTabletMode.condition) {
            if (getMediaQueryWidth(context) > provider.tabletModePixel.value) return _setTabletLayout(context);
            if (getMediaQueryWidth(context) < provider.tabletModePixel.value) return _setPhoneLayout(context);
          }
          return _setPhoneLayout(context);
        },
      ),
    );
  }

  Widget _setPhoneLayout(BuildContext context) {
    return CustomScaffold(
      canPop: widget.asInitial ? false : true,
      useExtension: true,
      padding: EdgeInsets.zero,
      backgroundColor: Color(0xFF2E0948),
      body: _bodyWidget(context),
    );
  }

  Widget _setTabletLayout(BuildContext context) {
    return CustomScaffold(
      canPop: widget.asInitial ? false : true,
      useExtension: true,
      padding: EdgeInsets.zero,
      backgroundColor: Color(0xFF2E0948),
      body: _bodyWidget(context),
    );
  }

  Widget _bodyWidget(BuildContext context) {
    return Stack(
      children: [
        _onBackLayout(context),
        _onSkipLayout(context),
        _onCenterLayout(context),
        _onBottomLayout(context),
      ],
    );
  }

  Widget _onSkipLayout(BuildContext context) {
    return Positioned(
      top: getMediaQueryHeight(context) * .05, right: 30,
      child: StatefulBuilder(
        builder: (context, setState) {
          if (_currentPage == 4) return SizedBox();
          return CText(text: context.tr('button_global.finish'),
            style: TextStyles.medium(context).copyWith(color: Colors.white, fontWeight: FontWeight.bold), onTap: () async => await _onSkip());
        }
      ),
    );
  }

  Widget _onBackLayout(BuildContext context) {
    return Positioned(
      top: getMediaQueryHeight(context) * .05,
      left: 30,
      child: GestureDetector(
        onTap: () => _onBack(),
        child: StatefulBuilder(
          builder: (context, setState) {
            if (_currentPage == 0) return SizedBox();
            return loadImageAssetSVG(path: iconBack, width: iconBtnMid, height: iconBtnMid, colorFilter: ColorFilter.mode(Colors.white, BlendMode.srcIn));
          }
        ),
      ),
    );
  }

  Widget _onCenterLayout(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top,
      left: 0,
      right: 0,
      bottom: getMediaQueryHeight(context) * .4,
      child: Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          switchInCurve: Curves.easeInOut,
          child: Container(
            key: ValueKey<int>(_currentPage),
            child: loadImageAssetSVG(
              // path: '${getDefaultImageAssetPath()}on_boarding_${_currentPage + 1}.svg',
              path: iconLogoSVG,
              width: getMediaQueryWidth(context) * .75,
              height: getMediaQueryWidth(context) * .75,
            ),
          ),
        ),
      ),
    );
  }

  Widget _onBottomLayout(BuildContext context) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Padding(
        padding: const EdgeInsets.all(paddingPageVeryFar),
        child: Column(
          children: [
            Container(
              constraints: BoxConstraints(minHeight: getMediaQueryHeight(context) * .1, maxHeight: getMediaQueryHeight(context) * .3),
              padding: const EdgeInsets.all(paddingFar),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(radiusDiamond)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _onboardingCount, (index) {
                        final isActive = index == _currentPage;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          height: 6,
                          width: isActive ? 18 : 6,
                          decoration: BoxDecoration(
                            color: isActive ? ThemeColors.primary(context) : ThemeColors.typographyLowContrast(context),
                            borderRadius: BorderRadius.circular(radiusSquare * .3),
                          ),
                        );
                      },
                    ),
                  ),
                  ColumnDivider(),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      physics: const BouncingScrollPhysics(),
                      itemCount: _onboardingCount,
                      onPageChanged: (index) {
                        if (mounted) setState(() => _currentPage = index);
                      },
                      itemBuilder: (context, index) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: paddingNear),
                              child: CText(
                                // text: context.tr('onboarding_${index + 1}.title'),
                                text: "Judul ${index + 1}",
                                style: TextStyles.medium(context).copyWith(color: Color(0xFF4B1472)),
                              ),
                            ),
                            ColumnDivider(),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: paddingNear),
                              child: CText(
                                // text: context.tr('onboarding_${index + 1}.description'),
                                text: "Deskripsi ${index + 1}",
                                maxLines: 4,
                                align: TextAlign.center,
                                style: TextStyles.medium(context).copyWith(color: Color(0xFF4B1472)),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            ColumnDivider(space: spaceMid),
            AnimateProgressButton(
              labelButton: _currentPage == _onboardingCount - 1 ? context.tr('button_global.finish') : context.tr('button_global.next'),
              containerRadius: radiusTriangle,
              showLoading: false,
              onTap: () async => await _onNext(),
            ),
            ColumnDivider(),
          ],
        ),
      ),
    );
  }
}