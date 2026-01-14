import 'dart:io';
import 'dart:typed_data';
import 'dart:html' as html;
import 'package:dio/dio.dart';
import 'package:kort_ai_web/common/network/environment.dart';
import 'package:kort_ai_web/common/network/http_util.dart';
import 'package:kort_ai_web/common/network/json_result.dart';
import 'package:kort_ai_web/common/network/request_unitl.dart';

//请求方式
enum RuequestContentType {
  utf8('application/json;charset=utf-8'),

  urlencoded('application/x-www-form-urlencoded'),

  jsonencoded('application/json'),
  formData('multipart/form-data');

  final String value;

  const RuequestContentType(this.value);
}

///------------------------------------------网络请求工具类------------------------------------------
class NetWorkUtil {
  //get 方法获取数据
  static Future<JsonResult<Map<String, dynamic>>> getDataWithUrl(
    String url, {
    Map<String, String>? params,
  }) async {
    JsonResult<Map<String, dynamic>> jsonResult =
        JsonResult<Map<String, dynamic>>();
    try {
      Map header = {};
      header['Content-Type'] = 'application/json';

      var p = params ?? {};
      var allUrl = url + RestUtils.encodeParams(p);
      var response = await HttpUtil.get(allUrl, header: header);
      if (response != null) {
        if (response is Map<String, dynamic>) {
          jsonResult.data = response;
          if (response['code'] == 401) {
            jsonResult.isSuccess = false;
            html.window.location.href = "${Environment.webBaseUrl()}/login";
            return jsonResult;
          }
        } else {
          jsonResult.data = {'data': response};
        }
        jsonResult.isSuccess = true;
      }
    } catch (e) {
      jsonResult.isSuccess = false;
      jsonResult.message = e.toString();
      // jsonResult.message = "network request error";
    }
    return jsonResult;
  }

  //post 方法获取数据post
  static Future<JsonResult<Map<String, dynamic>>> postDataWithUrl(
    String url,
    Map<String, dynamic> params, {
    RuequestContentType contentType = RuequestContentType.jsonencoded,
    bool isShowToast = true,
    String traceId = '',
  }) async {
    var time = DateTime.now();
    JsonResult<Map<String, dynamic>> jsonResult =
        JsonResult<Map<String, dynamic>>();
    try {
      Map header = {};
      header['Content-Type'] = contentType.value;
      if (traceId.isNotEmpty) {
        header['traceId'] = traceId;
      }

      var response = await HttpUtil.post(url, params, header: header);
      // jsonResult.responsetraceid = "${response['responsetraceid'] ?? ""}";
      // print("aastime_difference_ ${jsonResult.responsetraceid}");
      response = response ?? {};
      if (response != null) {
        if (response is Map<String, dynamic>) {
          jsonResult.data = response;
          if (response['code'] == 401) {
            jsonResult.isSuccess = false;
            html.window.location.href = "${Environment.webBaseUrl()}/login";
            return jsonResult;
          }
        } else {
          jsonResult.data = {'data': response};
        }
        jsonResult.isSuccess = true;
      }
    } catch (e) {
      jsonResult.isSuccess = false;
      jsonResult.message = e.toString();
      // "network request error";
      _trackError(time, jsonResult.message ?? "", url, traceId: traceId);
    }
    return jsonResult;
  }

  //埋点失败的时候，记录失败的信息
  static _trackError(
    DateTime time,
    String message,
    String url, {
    String? traceId,
  }) {
    var currentTime = DateTime.now();
    var dis = currentTime.difference(time).inMilliseconds;
    // TrackManager().trackEvent(TrackAction.network.requestDuration, properties: {
    //   "duration": '${dis}',
    //   "url": '${Environment.baseUrl()}${url}',
    //   "issuccess": TrackAction.resultText.failed,
    //   'message': message,
    //   "traceId": traceId ?? "",
    // });
  }

  //埋点失败的时候，记录失败的信息
  static _trackSucces(DateTime time, String url) {
    var currentTime = DateTime.now();
    var dis = currentTime.difference(time).inMilliseconds;
    // TrackManager().trackEvent(TrackAction.network.requestDuration, properties: {
    //   "duration": '${dis}',
    //   "url": '${Environment.baseUrl()}${url}',
    //   "issuccess": TrackAction.resultText.success,
    // });
  }

  // 上传文件
  static Future<JsonResult<Map<String, dynamic>>> uploadDataWithUrl(
    String url,
    String path,
    String name, {
    RuequestContentType contentType = RuequestContentType.formData,
    bool isShowToast = true,
    String traceId = '',
    bool batch = false,
  }) async {
    JsonResult<Map<String, dynamic>> jsonResult =
        JsonResult<Map<String, dynamic>>();
    var time = DateTime.now();
    try {
      Map header = {};
      header['Content-Type'] = contentType.value;
      if (traceId.isNotEmpty) {
        header['traceId'] = traceId;
      }

      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(path, filename: name),
        "batch": batch,
      });
      var response = await HttpUtil.post(
        url,
        formData,
        header: header,
        encry: false,
      );
      // jsonResult.responsetraceid = "${response['responsetraceid'] ?? ""}";

      if ('${response["code"]}' == '200') {
        jsonResult.isSuccess = true;
        if (response["data"] != null) {
          if (response["data"] is Map) {
            jsonResult.data = response["data"];
          } else {
            jsonResult.data = response;
          }
        }
      } else {
        jsonResult.isSuccess = false;
        if (response != null && response is Map) {
          var message = response['message'] ?? "";
          var error = response["error"];
          var errotMessage = "";
          if (error is Map) {
            errotMessage = error["statusMessage"] ?? "";
          } else if (error is String) {
            errotMessage = error;
          } else {
            errotMessage = "network request error";
          }
          jsonResult.message = errotMessage;
          _trackError(time, jsonResult.message ?? '', url, traceId: traceId);
          var code = response['code'] ?? 0;
          jsonResult.code = '$code';
          if ('${response['code'] ?? 0}' == '401') {}
        } else {
          var message = response['message'] ?? "";
          var error = response["error"];
          var errotMessage = "";
          if (error is Map) {
            errotMessage = error["statusMessage"] ?? "";
          } else if (error is String) {
            errotMessage = error;
          } else {
            errotMessage = "network request error";
          }
          jsonResult.message = errotMessage;
          _trackError(time, jsonResult.message ?? '', url, traceId: traceId);
        }
      }
    } catch (e) {
      jsonResult.isSuccess = false;
      jsonResult.message = e.toString();
      _trackError(time, jsonResult.message ?? '', url, traceId: traceId);
    }
    return jsonResult;
  }

  // 上传文件
  static Future<JsonResult<Map<String, dynamic>>> uploadFile(
    Uint8List imageData,
    String url, {
    String traceid = '',
    Map<String, dynamic>? header,
  }) async {
    JsonResult<Map<String, dynamic>> jsonResult =
        JsonResult<Map<String, dynamic>>();
    try {
      // 创建 Dio 实例
      Dio dio = Dio();
      // 打开文件并创建流
      var fileStream = Stream.fromIterable([imageData]);

      Map<String, dynamic> tempHeader = Map.castFrom(header ?? {});
      // 发起 PUT 请求上传文件
      if (tempHeader["Content-Type"] == null) {
        tempHeader["Content-Type"] = "application/octet-stream";
      }
      tempHeader["Content-Length"] = imageData.length.toString();

      if (traceid.isNotEmpty) {
        tempHeader['traceId'] = traceid;
      }
      Response response = await dio.put(
        url, // 替换为你的上传文件的接口地址
        data: fileStream,
        options: Options(headers: tempHeader),
      );
      if ('${response.statusCode}' == '200') {
        jsonResult.isSuccess = true;
      } else {
        jsonResult.isSuccess = false;
        jsonResult.code = '${response.statusCode ?? 0}';
        jsonResult.message = response.statusMessage ?? "network request error";
      }
      // 打印响应
    } catch (e) {
      jsonResult.isSuccess = false;
      // jsonResult.message = "network request error";
      jsonResult.message = e.toString();
    }

    return jsonResult;
  }

  //get 方法获取数据
  static Future<JsonResult<Map<String, dynamic>>> getPayMentDataWithUrl(
    String url, {
    Map<String, String>? params,
  }) async {
    JsonResult<Map<String, dynamic>> jsonResult =
        JsonResult<Map<String, dynamic>>();

    var p = params ?? {};
    var allUrl = url + RestUtils.encodeParams(p);
    var response = await HttpUtil.get(allUrl);
    if (response is List) {
      jsonResult.isSuccess = true;
      jsonResult.data = {'data': response};
    }

    return jsonResult;
  }
}
