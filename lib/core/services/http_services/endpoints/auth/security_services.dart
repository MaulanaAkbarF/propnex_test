import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';

import '../../../../constant_values/constant_enum.dart';
import '../../../../global_values/global_app_info.dart';
import '../../../../global_values/global_data.dart';
import '../../../../local_storages/shared_preferences/user/shared_user.dart';
import '../../../../state_management/providers/auth/user_provider.dart';
import '../../../../utilities/functions/logger_func.dart';
import '../../global_url.dart';
import '../../http_connection.dart';

class SecurityServiceHttp extends HttpConnection {
  SecurityServiceHttp([super.context]);

  Future<void> reportFreeRaspThread([BuildContext? context]) async {
    dynamic userInfo;
    final ctx = context ?? this.context;
    if (ctx != null && ctx.mounted) userInfo = UserProvider.read(ctx)?.user?.toJson();
    if (userInfo == null) {
      try {
        final auth = await SharedPrefAuth.getAuth(GlobalData.initFromProduction);
        userInfo = auth?.user.toJson() ?? "Guest / Belum login";
      } catch (_) {
        userInfo = "Guest / Belum login";
      }
    }

    ApiResponse? resp = await dioRequest(DioMethod.post, "${ApiService.getEndpoint()}/security/report-thread", body: {
        'app_name': appNameText,
        'app_version': localAppVersionText,
        'export_date': DateTime.now().toIso8601String(),
        'user_info': userInfo,
        'debug_mode': kDebugMode ? "true" : "false",
        'device_info': GlobalDeviceInfo.toJson(),
      }, showErrorBottomSheet: false, showLog: false,
    );
    if ((resp != null) && resp.success) return;
    clog("Gagal mengirim laporan ancaman ke server");
  }
}