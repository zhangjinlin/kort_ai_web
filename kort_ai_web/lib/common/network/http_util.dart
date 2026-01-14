import 'dart:collection';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:kort_ai_web/common/model/user_info.dart';
import 'package:kort_ai_web/common/network/environment.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

class HttpUtil {
  static String host = Environment.baseUrl();
  static String server = host;

  static get(url, {param, header}) async {
    Map<String, String> tempHeader = {};
    if (header != null) {
      header.forEach((key, value) {
        tempHeader.addAll({key: value});
      });
    }

    return await request(url, param, tempHeader, Options(method: "GET"));
  }

  static post(url, param, {header, bool encry = true}) async {
    Map<String, String> tempHeader = {};
    if (header != null) {
      header.forEach((key, value) {
        tempHeader.addAll({key: value});
      });
    }
    var data = param;

    //加密
    return await request(url, data, tempHeader, Options(method: 'POST'));
  }

  static delete(url, param, {header}) async {
    Map<String, String> tempHeader = {};
    if (header != null) {
      header.forEach((key, value) {
        tempHeader.addAll({key: value});
      });
    }
    return await request(url, param, tempHeader, Options(method: 'DELETE'));
  }

  static put(url, param, {header}) async {
    Map<String, String> tempHeader = {};
    if (header != null) {
      header.forEach((key, value) {
        tempHeader.addAll({key: value});
      });
    }
    return await request(url, param, tempHeader, Options(method: "PUT"));
  }

  static delay(fn, {milliseconds = 2000}) async {
    await Future.delayed(Duration(milliseconds: milliseconds));
    fn();
  }

  ///发起网络请求
  static request(
    url,
    params,
    Map<String, String>? header,
    Options? option, {
    noTip = false,
  }) async {
    // 添加native返回的请求头
    Map requestHeaders = await getRequestHeader();
    url = server + url;

    Map<String, String> headers = HashMap();
    if (header != null) {
      header.forEach((key, value) {
        headers.addAll({key: value});
      });
    }
    requestHeaders.forEach((key, value) {
      headers.addAll({key: value});
    });
    // if (headers['Device-Name'] != null) {
    //   headers['Device-Name'].replaceAll(new RegExp('[^\u0001-\u007F]'), '_');
    // }
    option ??= Options(method: "get");
    option.headers = headers;
    Dio dio = Dio();

    ///超时
    dio.options.connectTimeout = const Duration(seconds: 180); //30s

    // 添加拦截器
    if (kDebugMode) {
      dio.interceptors.add(
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseHeader: true,
        ),
      );
    }

    // dio.interceptors.add(InterceptorsWrapper(
    //   onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
    //     handler.next(options);
    //   },
    //   onResponse: (Response response, ResponseInterceptorHandler handler) {
    //     // print(response.data);

    //     if ([401, 402, 405, 410].contains(response.data['code'])) {
    //       //处理错误
    //     } else if (response.data['code'] == 403) {
    //       // 处理错误
    //     } else if (("${response.data['code']}" != "200")) {
    //       // PAToast.noticeToast(response.data['msg'] ?? '');
    //     }
    //     handler.next(response);
    //     var responseTraceId = response.headers['responsetraceid']?.first ?? '';

    //     var tData = response.data;
    //     tData['responsetraceid'] = responseTraceId;
    //     return tData;
    //   },
    //   onError: (DioException e, ErrorInterceptorHandler handler) async {
    //     if ([
    //       'Http status error [401]',
    //       'Http status error [402]',
    //       'Http status error [405]',
    //       'Http status error [410]'
    //     ].contains(e.message)) {
    //       //token失效，清缓存，退出
    //       // UserManager.to.refreshTokenData();
    //       // bus.emit(EventBusKey.logoutSuc);
    //       // SmartDialog.dismiss();
    //     } else {
    //       // PAToast.noticeToast(e.message ?? '当前网络异常，请重试');
    //     }
    //     handler.next(e);
    //   },
    // ));
    // dio.interceptors.add(LogInterceptor(responseBody: true)); //开启请求日志
    Response response;
    try {
      // print("aas--这里有又一个开始请求");
      response = await dio.request(url, data: params, options: option);

      // print("aas--这里有又一个请求结束");
      // Map data = response.data ?? {}; //解密

      return response.data;
    } on DioException catch (e) {
      // 请求错误处理
      // print("aas--请求错误1111");
      Response? errorResponse;
      if (e.response != null) {
        errorResponse = e.response;
        if (e.response?.data is Map) {
          // var responseTraceId = e.response?.headers['responsetraceid']?.first;
          var tData = e.response?.data;
          // tData['responsetraceid'] = responseTraceId;
          return tData;
        }
      } else {
        errorResponse = Response(
          statusCode: 666,
          data: null,
          statusMessage: "Internal Server Error",
          requestOptions: RequestOptions(path: url),
        );
      }
      return {'code': "666", 'data': null, 'error': errorResponse};
    }
  }

  ///获取请求头信息
  static Future<Map<String, String?>> getRequestHeader() async {
    
    String token = "Bearer ${UserInfo().token}";

    return {
      "Application-Type": "video", 
      'Authorization': token,
    };
  }
}
