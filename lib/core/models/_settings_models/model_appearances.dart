import '../../constant_values/_setting_value/constant_appearance.dart';

class AppearancesSettingModel {
  final String fontType;
  final ListFontSize fontSize;
  final ListPreferredUseMaterial3 preferredUseMaterial3;
  final ListPreferredOrientation preferredOrientation;
  final ListSafeAreaMode isSafeArea;
  final ListTabletMode isTabletMode;
  final ListChangeToTabletMode tabletModePixel;
  final ListThemeApp themeType;

  AppearancesSettingModel({
    required this.fontType,
    required this.fontSize,
    required this.preferredUseMaterial3,
    required this.preferredOrientation,
    required this.isSafeArea,
    required this.isTabletMode,
    required this.tabletModePixel,
    required this.themeType,
  });

  Map<String, dynamic> toJson() {
    return {
      'fontType': fontType,
      'fontSize': fontSize.name,
      'preferredUseMaterial3': preferredUseMaterial3.name,
      'preferredOrientation': preferredOrientation.name,
      'isSafeArea': isSafeArea.name,
      'isTabletMode': isTabletMode.name,
      'tabletModePixel': tabletModePixel.name,
      'themeType': themeType.name,
    };
  }

  factory AppearancesSettingModel.fromJson(Map<String, dynamic> json) {
    return AppearancesSettingModel(
      fontType: json['fontType'] ?? '',
      fontSize: ListFontSize.values.firstWhere((e) => e.name == json['fontSize'], orElse: () => ListFontSize.medium),
      preferredUseMaterial3: ListPreferredUseMaterial3.values.firstWhere((e) => e.name == json['preferredUseMaterial3'], orElse: () => ListPreferredUseMaterial3.active),
      preferredOrientation: ListPreferredOrientation.values.firstWhere((e) => e.name == json['preferredOrientation'], orElse: () => ListPreferredOrientation.active),
      isSafeArea: ListSafeAreaMode.values.firstWhere((e) => e.name == json['isSafeArea'], orElse: () => ListSafeAreaMode.active),
      isTabletMode: ListTabletMode.values.firstWhere((e) => e.name == json['isTabletMode'], orElse: () => ListTabletMode.deactive),
      tabletModePixel: ListChangeToTabletMode.values.firstWhere((e) => e.name == json['tabletModePixel'], orElse: () => ListChangeToTabletMode.normal),
      themeType: ListThemeApp.values.firstWhere((e) => e.name == json['themeType'], orElse: () => ListThemeApp.light), // Default: Tema Terang
    );
  }
}