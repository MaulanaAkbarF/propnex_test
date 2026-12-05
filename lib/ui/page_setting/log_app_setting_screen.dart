import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../../core/constant_values/_setting_value/constant_log_app.dart';
import '../../core/constant_values/constant_enum.dart';
import '../../core/constant_values/constant_int_and_double.dart';
import '../../core/global_values/global_app_info.dart';
import '../../core/local_storages/sqflite/services/_setting_services/sqflite_log_app_services.dart';
import '../../core/models/_settings_models/model_log_app.dart';
import '../../core/state_management/providers/_settings/appearance_provider.dart';
import '../../core/state_management/providers/_settings/log_app_provider.dart';
import '../../core/utilities/extensions/primitive_data/int_ext.dart';
import '../../core/utilities/extensions/primitive_data/string_ext.dart';
import '../../core/utilities/functions/add_logs_func.dart';
import '../../core/utilities/functions/logger_func.dart';
import '../../core/utilities/functions/media_query_func.dart';
import '../../core/utilities/functions/page_routes_func.dart';
import '../../core/utilities/functions/system_func.dart';
import '../../core/utilities/theme_configs/textstyles.dart';
import '../../core/utilities/theme_configs/themecolors.dart';
import '../_components/custom_scaffold/custom_appbar.dart';
import '../_components/custom_scaffold/custom_scaffold.dart';
import '../_components/custom_subwidget/popup_menu_item_widget.dart';
import '../_components/custom_text/custom_text.dart';
import '../_components/custom_text/markdown_text.dart';
import '../_components/dialog/dialog_action/loading_upload.dart';
import '../_components/dialog/dialog_button/dialog_two_button.dart';
import '../_components/divider/custom_divider.dart';
import '../_components/future_state/on_empty_state.dart';
import '../_components/future_state/on_failed_state.dart';
import '../_components/future_state/on_loading_widget.dart';

class LogAppSettingScreen extends StatelessWidget {
  final String dbSize;
  const LogAppSettingScreen({super.key, required this.dbSize});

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
      useSafeArea: true,
      padding: EdgeInsets.all(paddingNear),
      appBar: _appBar(context),
      body: _bodyWidget(context)
    );
  }

  Widget _setTabletLayout(BuildContext context){
    return CustomScaffold(
      useSafeArea: true,
      padding: EdgeInsets.all(paddingNear),
      appBar: _appBar(context),
      body: _bodyWidget(context)
    );
  }

  AppBar _appBar(BuildContext context){
    return appBarWidget(context: context, title: context.tr('setting_pages.log_header'), showBackButton: true,
      onPopupMenuSelected: (value) async {
        switch (value) {
          case '0': await LogAppSettingProvider.read(context).initialize(); break;
          case '1': {
            showDialog(context: context, builder: (context) => CustomDialogTwoButton(
            header: context.tr('setting_pages.log_delete_all_header'), description: context.tr('setting_pages.log_delete_all_desc'), acceptedText: context.tr('button_global.delete'), acceptedOnTap: () async {
              await LogAppSettingProvider.read(context).deleteAllLog();
              if (context.mounted) Navigator.pop(context);
            }));
          } break;
          case '3': await showDialog(context: context, builder: (context) => CustomDialogProccess(
              header: context.tr('setting_pages.log_print_header'),
              description: context.tr('setting_pages.log_print_desc'),
              onProcess: () async {
                await Future.delayed(const Duration(milliseconds: 500));
                if (context.mounted) {
                  await createLogAppJsonAndSaveToLocalStorage(context, LogAppSettingProvider.read(context).listLogApp);
                }
              })); break;
          case '4': await showDialog(context: context, builder: (context) => CustomDialogProccess(
              header: context.tr('setting_pages.log_upload_header'),
              description: context.tr('setting_pages.log_upload_desc'),
              onProcess: () async {
                await Future.delayed(const Duration(milliseconds: 500));
                if (context.mounted) {
                  await createLogAppJsonAndSaveToFirebaseStorage(context, LogAppSettingProvider.read(context).listLogApp, true);
                }
              })); break;

          case '5': await startScreenSwipe(context, LogAppDocumentScreen()); break;
        }
      },
      popupMenuItemBuilder: (context){
        return [
          popupMenuItem(context, '0', context.tr('button_global.refresh'), Icons.refresh, ThemeColors.green(context)),
          popupMenuItem(context, '1', context.tr('setting_pages.log_clear_log', namedArgs: {'dbSize': dbSize}), Icons.delete_rounded, ThemeColors.redHighContrast(context)),
          popupMenuItem(context, '3', context.tr('setting_pages.log_print_json'), Icons.print, ThemeColors.grey(context)),
          popupMenuItem(context, '4', context.tr('setting_pages.log_upload_json'), Icons.print, ThemeColors.blue(context)),
          popupMenuItem(context, '5', context.tr('setting_pages.log_open_doc'), Icons.insert_drive_file, ThemeColors.purple(context)),
        ];
      }
    );
  }

  Widget _bodyWidget(BuildContext context){
    return Container(
      decoration: BoxDecoration(
        color: ThemeColors.primaryLowFillTransparent(context),
        borderRadius: BorderRadius.circular(radiusSquare)
      ),
      child: Consumer<LogAppSettingProvider>(
        builder: (context, provider, child) {
          return DefaultTabController(length: 3, child: Column(
            children: [
              TabBar(
                dividerColor: Colors.transparent,
                tabs: [
                  Tab(text: context.tr('setting_pages.log_tab_all')),
                  Tab(text: context.tr('setting_pages.log_tab_apk_error')),
                  Tab(text: context.tr('setting_pages.log_tab_api_error'))
                ],
              ),
              Expanded(
                child: ClipRRect(
                  // borderRadius: BorderRadius.vertical(bottom: Radius.circular(radiusSharp)),
                  child: TabBarView(
                    children: [
                      provider.listLogApp.isNotEmpty ? ListView.separated(itemCount: provider.listLogApp.length, separatorBuilder: (context, index) => ColumnDivider(space: spaceVeryNear),
                        itemBuilder: (context, index) => _listItemBuilder(context, provider.listLogApp[index]))
                        : Padding(padding: const EdgeInsets.symmetric(horizontal: paddingNear), child: _onEmptyLayout(context, context.tr('setting_pages.log_empty_app_log'))),
                      provider.listLogAppError.isNotEmpty ? ListView.separated(itemCount: provider.listLogAppError.length, separatorBuilder: (context, index) => ColumnDivider(space: spaceVeryNear),
                        itemBuilder: (context, index) => _listItemBuilder(context, provider.listLogAppError[index]))
                        : Padding(padding: const EdgeInsets.symmetric(horizontal: paddingNear), child: _onEmptyLayout(context, context.tr('setting_pages.log_empty_app_error'))),
                      provider.listLogResponseError.isNotEmpty ? ListView.separated(itemCount: provider.listLogResponseError.length, separatorBuilder: (context, index) => ColumnDivider(space: spaceVeryNear),
                        itemBuilder: (context, index) => _listItemBuilder(context, provider.listLogResponseError[index]))
                        : Padding(padding: const EdgeInsets.symmetric(horizontal: paddingNear), child: _onEmptyLayout(context, context.tr('setting_pages.log_empty_api_error'))),
                    ],
                  ),
                ),
              )],
            ),
          );
        },
      ),
    );
  }

  Widget _listItemBuilder(BuildContext context, LogAppModel data){
    ProviderState fixingLogsState = ProviderState.SUCCESS;
    String descriptionDetail = data.description ?? '';
    String logDetail = data.logs.convertToJsonStyle;
    int maxLinesLog = 10;
    Color warningColor = ThemeColors.surface(context);
    if (data.level.contains(ListLogAppLevel.critical.level)) {
      warningColor = ThemeColors.red(context);
    } else if (data.level.contains(ListLogAppLevel.severe.level)) {
      warningColor = ThemeColors.orange(context);
    } else if (data.level.contains(ListLogAppLevel.moderate.level)) {
      warningColor = ThemeColors.yellowHighContrast(context);
    } else if (data.level.contains(ListLogAppLevel.low.level)) {
      warningColor = ThemeColors.green(context);
    } else {
      warningColor = ThemeColors.surface(context);
    }

    return StatefulBuilder(
      builder: (context, setState) {
        return GestureDetector(
          onTap: () => setState((){
            if (maxLinesLog == 500) {
              maxLinesLog = 10;
            } else {
              maxLinesLog = 500;
            }
          }),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: paddingNear),
            child: Container(
              decoration: BoxDecoration(
                color: ThemeColors.primary(context).withValues(alpha: .15),
                borderRadius: BorderRadius.circular(radiusSquare * .5)
              ),
              child: Padding(
                padding: const EdgeInsets.all(paddingNear),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _listTextBuilder(context, 'Level', data.level, warningColor),
                    _listTextBuilder(context, 'Tanggal', '${data.logDate.toString()} [${data.id}]', ThemeColors.purpleHighContrast(context)),
                    _listTextBuilder(context, 'Status Code', data.statusCode.toString(), null),
                    _listTextBuilder(context, 'Masalah', data.title, null),
                    _listTextBuilder(context, 'Sub Masalah', data.subtitle, null),
                    if (descriptionDetail != '')...[
                      CText(text: 'Deskripsi', align: TextAlign.left, style: TextStyles.verySmall(context).copyWith(fontWeight: FontWeight.bold)),
                      if (descriptionDetail.startsWith("{") || descriptionDetail.startsWith("<!"))...[
                        ColumnDivider(space: spaceVeryNear),
                        RegularMarkdown(text: "```dart\n$descriptionDetail"),
                      ] else ...[
                        CText(text: descriptionDetail, maxLines: maxLinesLog, align: TextAlign.left, style: TextStyles.verySmall(context).copyWith(fontStyle: FontStyle.italic)),
                      ],
                      ColumnDivider(),
                    ],
                    CText(text: 'LOG', align: TextAlign.left, style: TextStyles.verySmall(context).copyWith(fontWeight: FontWeight.bold)),
                    if (fixingLogsState == ProviderState.LOADING)...[
                      Row(
                        children: [
                          LoadingAnimationWidget.waveDots(color: ThemeColors.primary(context), size: iconBtnMid),
                          RowDivider(space: spaceVeryNear),
                          CText(text: context.tr('setting_pages.log_fixing_response'),
                            style: TextStyles.small(context).copyWith(color: ThemeColors.primary(context), fontWeight: FontWeight.bold)),
                        ],
                      )
                    ] else if (logDetail.startsWith("{") || logDetail.startsWith("<!"))...[
                      ColumnDivider(space: spaceVeryNear),
                      RegularMarkdown(text: "```dart\n$logDetail"),
                    ] else ...[
                      CText(text: logDetail, maxLines: maxLinesLog, align: TextAlign.left, style: TextStyles.verySmall(context).copyWith(fontStyle: FontStyle.italic)),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (logDetail.trim().startsWith("{") || logDetail.trim().startsWith("<!"))...[
                          PopupMenuButton(
                            padding: EdgeInsets.zero,
                            position: PopupMenuPosition.over,
                            color: ThemeColors.onSurface(context),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusTriangle)),
                            elevation: shadowBlurHigh,
                            icon: Icon(Icons.more_vert, size: iconBtnSemiMid, color: ThemeColors.blueHighContrast(context)),
                            onSelected: (value) async {
                              switch (value) {
                                case '0': {
                                  setState(() => fixingLogsState = ProviderState.LOADING);
                                  // logDetail = await FirebaseAIProvider.read(context).sendPrompt(context, "Perbaiki JSON berikut ke bentuk JSON yang valid:\n$logDetail. Jawaban kamu HARUS hanya struktur JSON valid saja", debounceLimit: 30);
                                  logDetail = "Firebase AI belum disetup";
                                  logDetail = logDetail.replaceAll("```", "").replaceAll("json\n", "").trim();
                                  if (!logDetail.contains("Upss")) await SqfliteLogAppServices.updateLogApp(id: data.id ?? 0, logs: logDetail);
                                  setState(() => fixingLogsState = ProviderState.SUCCESS);
                                }
                                default: clog('Do nothing'); break;
                              }
                            },
                            itemBuilder: (context){
                              return [popupMenuItem(context, '0', context.tr('setting_pages.log_fix_json'), Icons.auto_awesome, ThemeColors.blue(context), height: 24)];
                            },
                          ),
                        ],
                        IconButton(icon: Icon(Icons.share, size: iconBtnSmall), color: ThemeColors.success(context), onPressed: () async =>
                          await shareContent(context, '${data.title}\n$logDetail')),
                        IconButton(icon: Icon(Icons.copy_rounded, size: iconBtnSmall), color: ThemeColors.info(context), onPressed: () =>
                          copyText(context, '${data.title}\n${logDetail.convertToJsonStyle}', response: context.tr('setting_pages.log_copy_success'))),
                        IconButton(icon: Icon(Icons.cancel, size: iconBtnSmall), color: ThemeColors.danger(context), onPressed: () =>
                          showDialog(context: context, builder: (context) => CustomDialogTwoButton(
                              header: context.tr('setting_pages.log_delete_selected_header'), description: context.tr('setting_pages.log_delete_selected_desc'), acceptedText:  context.tr('button_global.delete'), acceptedOnTap: () async {
                            await LogAppSettingProvider.read(context).deleteSelectedLog(data.id ?? 0);
                            if (context.mounted) Navigator.pop(context);
                          }))
                        )
                      ],
                    )
                  ],
                ),
              ),
            ),
          ),
        );
      }
    );
  }

  Widget _listTextBuilder(BuildContext context, String title, String? value, Color? color){
    return value != null && value != 'null' ? Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 3, child: CText(text: title, align: TextAlign.left, style: TextStyles.verySmall(context).copyWith(fontWeight: FontWeight.bold))),
        CText(text: ':', align: TextAlign.left, style: TextStyles.verySmall(context).copyWith(fontWeight: FontWeight.bold)),
        RowDivider(),
        Expanded(flex: 10, child: CText(text: value, align: TextAlign.left, style: color != null ? TextStyles.verySmall(context).copyWith(color: color) : TextStyles.verySmall(context)))
      ],
    ) : const SizedBox();
  }

  Widget _onEmptyLayout(BuildContext context, String response){
    return Column(
      children: [
        OnEmptyState(response: response, description: "Log akan muncul disini jika aplikasi mendeteksi adanya error yang terjadi sepanjang penggunaan aplikasi"),
      ],
    );
  }
}

class LogAppDocumentScreen extends StatefulWidget {
  const LogAppDocumentScreen({super.key});

  @override
  State<LogAppDocumentScreen> createState() => _LogAppDocumentScreenState();
}

class _LogAppDocumentScreenState extends State<LogAppDocumentScreen> {
  Future<List<File>> _loadLogAppDocFile() async {
    try {
      final directory = await getExternalStorageDirectory();
      if (directory != null) {
        final List<FileSystemEntity> files = directory.listSync();
        return files.where((file) => (file.path.endsWith('.pdf') || file.path.endsWith('.json')) &&
            file.path.contains('log_app_${appNameText.toLowerCase().replaceAll(" ", "_")}_${getPlatformName()}')).map((file) => File(file.path)).toList()..sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
      } else {
        return [];
      }
    } catch (e, s) {
      clog('Terjadi masalah saat logAppDocFile: $e\n$s');
      await addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
      return [];
    }
  }

  Future<void> _deleteFile(File file) async {
    try {
      await file.delete();
      await _loadLogAppDocFile();
    } catch (e, s) {
      clog('Terjadi masalah saat _deleteFile: $e\n$s');
      await addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
    }
  }

  IconData _getFileIcon(String filePath) {
    if (filePath.endsWith('.pdf')) {
      return Icons.picture_as_pdf;
    } else if (filePath.endsWith('.json')) {
      return Icons.data_object;
    }
    return Icons.insert_drive_file;
  }

  Color _getFileIconColor(BuildContext context, String filePath) {
    if (filePath.endsWith('.pdf')) {
      return ThemeColors.red(context);
    } else if (filePath.endsWith('.json')) {
      return ThemeColors.blue(context);
    }
    return ThemeColors.grey(context);
  }

  String _getFileTypeLabel(String filePath) {
    if (filePath.endsWith('.pdf')) {
      return 'PDF';
    } else if (filePath.endsWith('.json')) {
      return 'JSON';
    }
    return 'FILE';
  }

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      useSafeArea: true,
      appBar: appBarWidget(context: context, title: 'Daftar Log Dokumen', showBackButton: true),
      body: StatefulBuilder(
        builder: (context, setState) {
          return FutureBuilder<List<File>>(
            future: _loadLogAppDocFile(),
            builder: (context, snapshot){
              if (snapshot.connectionState == ConnectionState.done) {
                if (!snapshot.hasData) {
                  return OnFailedState(description: 'Terjadi Masalah pada Dokumen Log App');
                } else if (snapshot.data?.isEmpty ?? false){
                  return Column(
                    children: [
                      OnEmptyState(description: 'Dokumen Log App Kosong'),
                    ],
                  );
                } else {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: paddingMid),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: snapshot.data!.length,
                      separatorBuilder: (context, index) => ColumnDivider(),
                      itemBuilder: (context, index){
                        final itemData = snapshot.data![index];
                        final fileName = itemData.path.split('/').last;
                        final fileType = _getFileTypeLabel(itemData.path);

                        return Container(
                          decoration: BoxDecoration(color: ThemeColors.greyVeryLowContrast(context), borderRadius: BorderRadius.circular(radiusSquare)),
                          child: ListTile(
                            contentPadding: EdgeInsets.symmetric(horizontal: paddingNear),
                            leading: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(_getFileIcon(itemData.path), size: iconBtnMid, color: _getFileIconColor(context, itemData.path)),
                                CText(text: fileType, style: TextStyles.verySmall(context).copyWith(fontWeight: FontWeight.bold, color: _getFileIconColor(context, itemData.path))),
                              ],
                            ),
                            title: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CText(text: '$fileName [$index]', maxLines: 2),
                                CText(text: itemData.lengthSync().readAsByte, style: TextStyles.verySmall(context).copyWith(fontWeight: FontWeight.bold)),
                                CText(text: 'Dibuat: ${DateFormat('dd/MM/yyyy HH:mm').format(itemData.lastModifiedSync())}', style: TextStyles.verySmall(context).copyWith(color: ThemeColors.grey(context))),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  onPressed: () async => await shareContent(context, 'Mengirim Dokumen Log Aplikasi ($fileType)', imageFiles: [XFile(itemData.path)]),
                                  icon: Icon(Icons.share, color: ThemeColors.green(context), size: iconBtnMid)
                                ),
                                IconButton(
                                  onPressed: () => showDialog(context: context, builder: (context) => CustomDialogTwoButton(
                                      header: 'Hapus Log Dokumen',
                                      description: 'Anda yakin ingin menghapus Log Dokumen berikut?\n$fileName\n',
                                      acceptedOnTap: () async {
                                        await _deleteFile(itemData);
                                        if (mounted) setState(() => clog('Delete Success'));
                                        if (context.mounted) Navigator.pop(context);
                                      }
                                    )
                                  ),
                                  icon: Icon(Icons.delete, color: ThemeColors.red(context), size: iconBtnMid)
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }
              }
              if (snapshot.hasError) return OnFailedState(description: 'loadLogAppDocument Error: ${snapshot.error}');
              return OnLoadingState();
            }
          );
        }
      ),
    );
  }
}