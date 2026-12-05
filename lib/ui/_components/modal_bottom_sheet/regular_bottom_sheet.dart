import 'package:boilerplate_2026/core/services/firebase/firebase_remote_config.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constant_values/_setting_value/constant_appearance.dart';
import '../../../../core/constant_values/constant_asset.dart';
import '../../../../core/constant_values/constant_int_and_double.dart';
import '../../../../core/models/_utilities_models/model_country_data.dart';
import '../../../../core/models/_utilities_models/model_text.dart';
import '../../../../core/state_management/providers/_settings/dev_mode_provider.dart';
import '../../../../core/utilities/extensions/primitive_data/string_ext.dart';
import '../../../../core/utilities/functions/convert_func/convert_global_func.dart';
import '../../../../core/utilities/functions/convert_response_func.dart';
import '../../../../core/utilities/functions/logger_func.dart';
import '../../../../core/utilities/functions/media_query_func.dart';
import '../../../../core/utilities/functions/system_func.dart';
import '../../../core/utilities/theme_configs/textstyles.dart';
import '../../../core/utilities/theme_configs/themecolors.dart';
import '../../../ui/_components/media/media_widgets.dart';
import '../_other_custom_components/container/custom_container.dart';
import '../button/button_progress/animation_progress.dart';
import '../button/switch/counter_tap_detector.dart';
import '../custom_text/custom_text.dart';
import '../divider/custom_divider.dart';
import '../selected_item/checkbox.dart';
import '../textfield/textfield_form/regular_form.dart';

Future<T?> showRegularBottomSheet<T>({
  required BuildContext context,
  EdgeInsets? padding,
  double? multiplierHeight,
  double? imageWidth,
  double? imageHeight,
  String? imagePath,
  BoxFit? fit,
  String? title,
  String? description,
  String? labelButton,
  Color? buttonColor,
  Color? buttonDeclinedColor,
  String? labelDeclineButton,
  String? ceklistDescription,
  String? exception,
  Alignment? titleAlignment,
  TextAlign? textAlignment,
  bool? expanded,
  bool? showCountryDataModelOption,
  bool? showCeklist,
  bool? showButton,
  bool? isDismissable,
  bool? swapButton,
  bool enableCapitalize = true,
  bool enableFirstCapitalizeButton = true,
  Axis axis = Axis.vertical,
  Widget? child,
  List<HighlightTextModel>? highlights,
  Future<T> Function()? onTap,
  Future<T> Function()? onDeclineTap,
}) async {
  bool isChecked = false;
  return await showModalBottomSheet<T>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      isDismissible: isDismissable ?? true,
      enableDrag: isDismissable ?? true,
      constraints: multiplierHeight != null
          ? BoxConstraints(
          maxHeight: getMediaQueryHeight(context) < 750 ? 750 * multiplierHeight : getMediaQueryHeight(context) * multiplierHeight,
          minHeight: (expanded != null && expanded) ? getMediaQueryHeight(context) < 750 ? 750 * multiplierHeight : getMediaQueryHeight(context) * multiplierHeight : 0) : null,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(radiusStar),
            topRight: Radius.circular(radiusStar),
          )
      ),
      builder: (BuildContext sheetContext) => PopScope(
        canPop: isDismissable ?? true,
        child: StatefulBuilder(
          builder: (contextBuilder, setState) {
            return Padding(
              padding: EdgeInsets.only(bottom: getMediaQueryKeyboardHeight(sheetContext)),
              child: Container(
                padding: padding ?? (showButton == null || showButton
                    ? EdgeInsets.fromLTRB(paddingPageMid, paddingMid, paddingPageMid, paddingPageMid + funcResponseToInt(getMediaQueryNavigationHeight(contextBuilder)))
                    : EdgeInsets.fromLTRB(paddingPageMid, paddingPageMid, paddingPageMid, 0)),
                decoration: BoxDecoration(
                  color: ThemeColors.greyVeryLowContrast(context),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(radiusStar)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DraggableTopContainerLayout(),
                    ColumnDivider(space: spaceVeryNear),
                    if (imagePath != null) ClipRRect(
                      borderRadius: BorderRadius.circular(imageHeight != null ? 0 : radiusDiamond),
                      child: SizedBox(
                        width: imageWidth ?? double.infinity,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: paddingMid),
                          child: imagePath.contains('svg')
                              ? loadImageAssetSVG(
                            path: imagePath,
                            fit: fit ?? (imageHeight != null ? BoxFit.cover : BoxFit.contain),
                            height: imageHeight ?? (getMediaQueryIsTablet(context) ? 200 : 144),
                          )
                              : loadImageAssetPNG(
                            path: imagePath,
                            fit: fit ?? (imageHeight != null ? BoxFit.cover : BoxFit.contain),
                            height: imageHeight ?? (getMediaQueryIsTablet(context) ? 200 : 144),
                          ),
                        ),
                      ),
                    ),
                    if (title != null)...[
                      CounterTapDetector(
                        onTap: (){
                          DevModeProvider.read(context).toggle();
                          if (FirebaseRemoteConfigs.isDevModeCanActivatedOnProduction) showToastTop(context, text: "Status developer mode: ${DevModeProvider.read(context).isActive}");
                          clog("Developer mode toggled");
                          setState(() {});
                        },
                        child: Align(alignment: titleAlignment ?? Alignment.center,
                          child: CText(text: enableCapitalize == true ? title.capitalizeFirstWord : title, align: textAlignment ?? TextAlign.center,
                              style: TextStyles.semiGiant(context).copyWith(
                                  fontWeight: FontWeight.bold, fontFamily: ListFontType.urbanist.label)),
                        ),
                      ),
                      ColumnDivider()
                    ],
                    if (description != null)...[
                      Align(alignment: titleAlignment ?? Alignment.topCenter,
                          child: Padding(
                            padding: titleAlignment != null ? EdgeInsets.zero : EdgeInsets.symmetric(horizontal: paddingVeryFar),
                            child: CHighlightText(text: description, align: textAlignment ?? TextAlign.center, highlights: highlights,
                                style: TextStyles.medium(context).copyWith(color: ThemeColors.typographyVeryHighContrast(context))),
                          )),
                      ColumnDivider()
                    ],
                    if (DevModeProvider.watch(context).isActive)...[
                      Container(
                        constraints: BoxConstraints(maxHeight: getMediaQueryHeight(context) * .3),
                        child: ListView(
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          children: [
                            Align(alignment: Alignment.topCenter,
                                child: CText(text: exception ?? 'Exceptions', maxLines: 200, align: TextAlign.start,
                                    style: TextStyles.medium(context).copyWith(color: ThemeColors.danger(context))))
                          ],
                        ),
                      ),
                      ColumnDivider()
                    ],
                    if ((showCountryDataModelOption != null) && showCountryDataModelOption)...[
                      ChangeNotifierProvider(
                        create: (context){
                          final provider = SearchCountryProvider();
                          provider.search();
                          return provider;
                        },
                        child: Consumer<SearchCountryProvider>(
                            builder: (context, provider, child) {
                              return SizedBox(
                                height: multiplierHeight != null ? getMediaQueryHeight(context) * multiplierHeight * 0.8 : getMediaQueryHeight(context) * 0.5,
                                child: Column(
                                  children: [
                                    ColumnDivider(),
                                    RegularTextField(
                                      controller: provider.tecSearch,
                                      height: heightMid,
                                      hintText: context.tr('labels_global.hint_countrycode'),
                                      hintStyle: TextStyles.medium(context).copyWith(color: ThemeColors.typographyVeryHighContrast(context)),
                                      prefixIcon: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: paddingMid * 1.2, vertical: paddingNear * 1.4),
                                        child: loadImageAssetSVG(path: iconLogoSVG, width: iconBtnSmall, height: iconBtnSmall, fit: BoxFit.fill),
                                      ),
                                      containerColor: ThemeColors.secondaryLowContrastRevert(context),
                                      containerRadius: radiusCircle,
                                      onChanged: (value) => provider.search(),
                                    ),
                                    if (provider.filteredCountry.isEmpty)...[
                                      ColumnDivider(),
                                      CText(text: context.tr('labels_global.country_not_found'), style: TextStyles.medium(context).copyWith(color: ThemeColors.typographyVeryHighContrast(context)))
                                    ] else ...[
                                      Expanded(
                                        child: ListView.builder(
                                          shrinkWrap: true,
                                          itemCount: provider.filteredCountry.length,
                                          itemBuilder: (context, index){
                                            final data = provider.filteredCountry[index];
                                            if (data.id == 1 || data.id == 3) {
                                              return Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  ColumnDivider(space: data.id == 1 ? spaceNear : spaceMid),
                                                  CText(text: data.id == 1
                                                      ? context.tr('labels_global.label_popularcountry')
                                                      : context.tr('labels_global.label_allcountry'),
                                                      style: TextStyles.semiLarge(context).copyWith(fontWeight: FontWeight.bold, fontFamily: ListFontType.urbanist.label)),
                                                  ListTile(
                                                    dense: true,
                                                    contentPadding: EdgeInsets.symmetric(vertical: paddingNear),
                                                    horizontalTitleGap: paddingMid,
                                                    splashColor: ThemeColors.primary(context),
                                                    leading: CText(text: data.flagEmoji, style: TextStyles.giant(context)),
                                                    title: CText(text: data.name, style: TextStyles.medium(context).copyWith(color: ThemeColors.typographyVeryHighContrast(context), fontWeight: FontWeight.bold)),
                                                    trailing: CText(text: data.dialCode, style: TextStyles.medium(context).copyWith(color: ThemeColors.typographyVeryHighContrast(context))),
                                                    onTap: () => Navigator.pop(context, data),
                                                  ),
                                                ],
                                              );
                                            }
                                            return ListTile(
                                              dense: true,
                                              contentPadding: EdgeInsets.symmetric(vertical: paddingNear),
                                              horizontalTitleGap: paddingMid,
                                              splashColor: ThemeColors.primary(context),
                                              leading: CText(text: data.flagEmoji, style: TextStyles.giant(context)),
                                              title: CText(text: data.name, style: TextStyles.medium(context).copyWith(color: ThemeColors.typographyVeryHighContrast(context), fontWeight: FontWeight.bold)),
                                              trailing: CText(text: data.dialCode, style: TextStyles.medium(context).copyWith(color: ThemeColors.typographyVeryHighContrast(context))),
                                              onTap: () => Navigator.pop(context, data),
                                            );
                                          },
                                        ),
                                      )
                                    ]
                                  ],
                                ),
                              );
                            }
                        ),
                      ),
                    ],
                    ?child,
                    if (showCountryDataModelOption == null || !showCountryDataModelOption)...[
                      if (showButton == null || showButton) ...[
                        if (axis == Axis.vertical)...[
                          if (showCeklist != null && showCeklist)...[
                            StatefulBuilder(
                                builder: (context, setState) {
                                  return Column(
                                    children: [
                                      CustomCheckbox(value: ceklistDescription ?? 'Harap centang sebelum menyetujui', highlights: highlights, titleAlignment: ListTileTitleAlignment.top, isRequired: false, onChanged: (value){
                                        isChecked = value ?? false;
                                        setState((){});
                                      }),
                                      ColumnDivider(),
                                      AnimateProgressButton(
                                          labelButton: labelButton,
                                          containerColor: buttonColor,
                                          shadowColor: buttonColor,
                                          enable: isChecked,
                                          enableFirstCapitalize: enableFirstCapitalizeButton,
                                          onTap: () async {
                                            if (onTap == null) Navigator.pop(context);
                                            if (onTap != null) await onTap();
                                          }
                                      ),
                                    ],
                                  );
                                }
                            )
                          ] else ...[
                            if ((swapButton != null) && swapButton)...[
                              if (labelDeclineButton != null)...[
                                AnimateProgressButton(
                                    labelButton: labelDeclineButton,
                                    labelButtonStyle: TextStyles.medium(context).copyWith(color: buttonDeclinedColor ?? ThemeColors.danger(context), fontWeight: FontWeight.bold),
                                    containerColor: buttonDeclinedColor ?? ThemeColors.danger(context),
                                    containerOpacity: .1,
                                    useShadow: false,
                                    onTap: () async {
                                      if (onDeclineTap == null) Navigator.pop(context);
                                      if (onDeclineTap != null) await onDeclineTap();
                                    }
                                ),
                                ColumnDivider(),
                              ],
                              AnimateProgressButton(
                                  labelButton: labelButton,
                                  containerColor: buttonColor,
                                  shadowColor: buttonColor,
                                  enableFirstCapitalize: enableFirstCapitalizeButton,
                                  onTap: () async {
                                    if (onTap == null) Navigator.pop(context);
                                    if (onTap != null) await onTap();
                                  }
                              ),
                            ] else ...[
                              AnimateProgressButton(
                                  labelButton: labelButton,
                                  containerColor: buttonColor,
                                  shadowColor: buttonColor,
                                  enableFirstCapitalize: enableFirstCapitalizeButton,
                                  onTap: () async {
                                    if (onTap == null) Navigator.pop(context);
                                    if (onTap != null) await onTap();
                                  }
                              ),
                              if (labelDeclineButton != null)...[
                                ColumnDivider(),
                                AnimateProgressButton(
                                    labelButton: labelDeclineButton,
                                    labelButtonStyle: TextStyles.medium(context).copyWith(color: buttonDeclinedColor ?? ThemeColors.danger(context), fontWeight: FontWeight.bold),
                                    containerColor: buttonDeclinedColor ?? ThemeColors.danger(context),
                                    containerOpacity: .1,
                                    useShadow: false,
                                    onTap: () async {
                                      if (onDeclineTap == null) Navigator.pop(context);
                                      if (onDeclineTap != null) await onDeclineTap();
                                    }
                                ),
                              ],
                            ],
                          ],
                        ] else ...[
                          if (showCeklist != null && showCeklist)...[
                            StatefulBuilder(
                                builder: (context, setState) {
                                  return Column(
                                    children: [
                                      CustomCheckbox(value: ceklistDescription ?? 'Harap centang sebelum menyetujui', highlights: highlights, titleAlignment: ListTileTitleAlignment.top, isRequired: false, onChanged: (value){
                                        isChecked = value ?? false;
                                        setState((){});
                                      }),
                                      ColumnDivider(),
                                      AnimateProgressButton(
                                          labelButton: labelButton,
                                          containerColor: buttonColor,
                                          shadowColor: buttonColor,
                                          enable: isChecked,
                                          enableFirstCapitalize: enableFirstCapitalizeButton,
                                          showLoading: false,
                                          onTap: () async {
                                            if (onTap == null) Navigator.pop(context);
                                            if (onTap != null) await onTap();
                                          }
                                      ),
                                    ],
                                  );
                                }
                            )
                          ] else ...[
                            ColumnDivider(),
                            Row(
                              children: [
                                if ((swapButton != null) && swapButton)...[
                                  Expanded(
                                    child: AnimateProgressButton(
                                        labelButton: labelButton,
                                        containerColor: buttonColor,
                                        shadowColor: buttonColor,
                                        showLoading: false,
                                        enableFirstCapitalize: enableFirstCapitalizeButton,
                                        onTap: () async {
                                          if (onTap == null) Navigator.pop(context);
                                          if (onTap != null) await onTap();
                                        }
                                    ),
                                  ),
                                  if (labelDeclineButton != null)...[
                                    RowDivider(),
                                    Expanded(
                                      child: AnimateProgressButton(
                                          labelButton: labelDeclineButton,
                                          labelButtonStyle: TextStyles.medium(context).copyWith(color: buttonDeclinedColor ?? ThemeColors.danger(context), fontWeight: FontWeight.bold),
                                          containerColor: buttonDeclinedColor ?? ThemeColors.danger(context),
                                          containerOpacity: .1,
                                          useShadow: false,
                                          showLoading: false,
                                          onTap: () async {
                                            if (onDeclineTap == null) Navigator.pop(context);
                                            if (onDeclineTap != null) await onDeclineTap();
                                          }
                                      ),
                                    ),
                                  ],
                                ] else ...[
                                  if (labelDeclineButton != null)...[
                                    Expanded(
                                      child: AnimateProgressButton(
                                          labelButton: labelDeclineButton,
                                          labelButtonStyle: TextStyles.medium(context).copyWith(color: buttonDeclinedColor ?? ThemeColors.danger(context), fontWeight: FontWeight.bold),
                                          containerColor: buttonDeclinedColor ?? ThemeColors.danger(context),
                                          containerOpacity: .1,
                                          useShadow: false,
                                          showLoading: false,
                                          onTap: () async {
                                            if (onDeclineTap == null) Navigator.pop(context);
                                            if (onDeclineTap != null) await onDeclineTap();
                                          }
                                      ),
                                    ),
                                    RowDivider(),
                                  ],
                                  Expanded(
                                    child: AnimateProgressButton(
                                        labelButton: labelButton,
                                        containerColor: buttonColor,
                                        shadowColor: buttonColor,
                                        enableFirstCapitalize: enableFirstCapitalizeButton,
                                        showLoading: false,
                                        onTap: () async {
                                          if (onTap == null) Navigator.pop(context);
                                          if (onTap != null) await onTap();
                                        }
                                    ),
                                  ),
                                ]
                              ],
                            ),
                          ],
                        ]
                      ]
                    ]
                  ],
                ),
              ),
            );
          }
        ),
      )
  );
}

class SearchCountryProvider extends ChangeNotifier {
  final TextEditingController _tecSearch = TextEditingController();
  List<CountryDataModel> _filteredCountry = [];

  TextEditingController get tecSearch => _tecSearch;
  List<CountryDataModel> get filteredCountry => _filteredCountry;

  void search(){
    if (tecSearch.text.trim() == '' || tecSearch.text.isEmpty) _filteredCountry = convertToCountryDataModel();
    _filteredCountry = convertToCountryDataModel().where((c) => c.name.toLowerCase().contains(tecSearch.text.toLowerCase()) || c.dialCode.contains(tecSearch.text)).toList();
    notifyListeners();
  }
}