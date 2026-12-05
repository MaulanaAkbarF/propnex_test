import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../core/constant_values/constant_int_and_double.dart';
import '../../../../../core/state_management/providers/_settings/appearance_provider.dart';
import '../../../../../core/state_management/providers/_utilities/main_navbar_provider.dart';
import '../../../../../core/utilities/functions/media_query_func.dart';
import '../../../../../core/utilities/functions/page_routes_func.dart';
import '../../../../core/utilities/theme_configs/textstyles.dart';
import '../../../../core/utilities/theme_configs/themecolors.dart';
import '../../../../ui/_components/media/media_widgets.dart';
import '../../../page_main/_global_pages/main_navbar_screen.dart';
import '../../button/button_progress/animation_progress.dart';
import '../../custom_scaffold/custom_scaffold.dart';
import '../../custom_text/custom_text.dart';
import '../../divider/custom_divider.dart';

class ErrorPage extends StatelessWidget {
  final FlutterErrorDetails details;

  const ErrorPage({super.key, required this.details});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppearanceSettingProvider>(
      builder: (context, provider, child) {
        if (provider.isTabletMode.condition){
          if (getMediaQueryWidth(context) > provider.tabletModePixel.value) return _setTabletLayout(context);
          if (getMediaQueryWidth(context) < provider.tabletModePixel.value) return _setPhoneLayout(context);
        }
        return _setPhoneLayout(context);
      }
    );
  }

  Widget _setPhoneLayout(BuildContext context){
    return CustomScaffold(
        canPop: false,
        useSafeArea: true,
        padding: EdgeInsets.zero,
        body: _bodyWidget(context)
    );
  }

  Widget _setTabletLayout(BuildContext context){
    return CustomScaffold(
        canPop: false,
        useSafeArea: true,
        padding: EdgeInsets.zero,
        body: _bodyWidget(context)
    );
  }

  Widget _bodyWidget(BuildContext context){
    return Padding(
      padding: const EdgeInsets.all(paddingFar),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          loadDefaultAppLogoPNG(),
          ColumnDivider(space: spaceNear),
          CText(text: context.tr('page_error.title'), align: TextAlign.center, style: TextStyles.large(context).copyWith(fontWeight: FontWeight.bold)),
          ColumnDivider(space: spaceNear),
          CText(text: details.exception.toString(), align: TextAlign.center),
          ColumnDivider(space: spaceFar),
          Row(
            children: [
              Expanded(
                child: AnimateProgressButton(
                  labelButton: context.tr('button_global.back'),
                  showLoading: false,
                  shadowColor: ThemeColors.dangerLowContrast(context),
                  shadowBlurRadius: shadowBlurHigh * 1.5,
                  labelButtonStyle: TextStyles.medium(context).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                  containerColor: ThemeColors.danger(context),
                  onTap: () async {
                    Navigator.maybePop(context);
                  },
                ),
              ),
              RowDivider(space: spaceMid),
              Expanded(
                child: AnimateProgressButton(
                  labelButton: context.tr('page_error.dashboard_button'),
                  showLoading: false,
                  onTap: () async {
                    MainNavbarProvider.read(context).changePageIndex(context, 1);
                    startScreenRemoveAll(context, MainNavbarScreen());
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}