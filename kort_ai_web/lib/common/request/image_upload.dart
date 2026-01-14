import 'dart:io';

import 'package:flutter/services.dart';
import 'package:kort_ai_web/common/model/upload_file.dart';
import 'package:kort_ai_web/common/model/user_info.dart';
import 'package:kort_ai_web/common/network/app_urls.dart';
import 'package:kort_ai_web/common/network/json_result.dart';
import 'package:kort_ai_web/common/network/network.dart';
import 'package:kort_ai_web/common/request/upload.dart';

/// 图片请求参数
class KAImageRequest {
  //上传图片
  static Future<ResultData<String>> uploadFilewithStep(
    Uint8List file, {
    bool isVideo = false,
  }) async {
    //上传图片
    ResultData<String> data = ResultData<String>();
    Uint8List webpFile = file;
    if (!isVideo) {
      webpFile = await UploadRequest.changeImageToWebp(file);
    }
    print("有没有走这个方法222");
    ResultData<UploadFileModel> uploadValue =
        await UploadRequest.getUploadUrlAction(isVideo: isVideo);
    if (uploadValue.isSuccess) {
      UploadFileModel model = uploadValue.data!;
      print("上传地址:${model.presignedUrl}");
      print("header: ${model.header}");

      //上传图片
      ResultData<String> aValue = await UploadRequest.uploadFileAction(
        model.presignedUrl ?? "",
        webpFile,
        header: model.header,
      );
      if (aValue.isSuccess) {
        //上传成功
        print("上传成功");
        data.isSuccess = true;
        data.data = uploadValue.data?.resourceUrl ?? "";
        return data;
      } else {
        //上传失败
        print("上传失败");
        data.isSuccess = false;
        // isGetUploadUrl = false;
        return data;
      }
    } else {
      //获取上传地址失败
      data.isSuccess = false;
      // isGetUploadUrl = true;
      return data;
    }
  }

  /// 登录数据处理
  static Future loginDataAction() async {
    UserInfo().token =
        "eyJhbGciOiJIUzUxMiJ9.eyJ0eXBlIjoiYWNjZXNzIiwic3ViIjoiNjk2N2JmYTcwYzM3ZmU5MDIyNWRkNDhlIiwiaWF0IjoxNzY4NDA4Njk2LCJleHAiOjE3NjkwMTM0OTZ9.PjXSa0oA3yjvpnfBZrIS2_oMluBmPtWb5Mowg_iMrpL5QNwpinIXp4IGfN8b7BqvDOGDt9O9Qn-McSeHHA6SFw";
    return;
    JsonResult<Map<String, dynamic>> jsonResult =
        await NetWorkUtil.postDataWithUrl(AppUrls.deviceLoginUrl, {
          "deviceId": "266931B3F7D34D98988C2B78389696891",
        });

    if (jsonResult.isSuccess) {
      print("请求成功");
      String? token = jsonResult.data?["data"]?['accessToken'];
      print("token:$token");
      UserInfo().token = token ?? "";
    } else {
      print("请求失败");
      if ('${jsonResult.code}' == '2051001') {
      } else {}
    }
  }
}
