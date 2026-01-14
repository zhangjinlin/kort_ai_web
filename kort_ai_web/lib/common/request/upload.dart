import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:ui';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:kort_ai_web/common/model/upload_file.dart';
import 'package:kort_ai_web/common/network/app_urls.dart';
import 'package:kort_ai_web/common/network/json_result.dart';
import 'package:kort_ai_web/common/network/network.dart';
import 'package:uuid/uuid.dart';

class UploadRequest {
  //获取图片上传的地址
  static Future<ResultData<UploadFileModel>> getUploadUrlAction({
    int cycle = 3,
    bool isVideo = false,
    String path = "",
  }) async {
    //获取图片上传的地址
    String filePath = path;
    if (filePath.isEmpty) {
      filePath = getUploadText(isVideo);
    }

    ResultData<UploadFileModel> result = ResultData();
    int count = 0;
    while (count < cycle) {
      JsonResult<Map<String, dynamic>> jsonResult =
          await NetWorkUtil.postDataWithUrl(AppUrls.uploadUrl, {
            'objectKey': filePath,
            "contentType": isVideo ? "video/mp4" : "image/webp",
          });

      if (jsonResult.isSuccess) {
        if (jsonResult.data != null) {
          print("获取成功");
          UploadFileModel tempModel = UploadFileModel.fromJson(
            jsonResult.data!["data"],
          );
          result.data = tempModel;
          result.isSuccess = true;
          return result;
        } else {
          print("获取失败");
          count++;
          result.message = jsonResult.message ?? '';
        }
      } else {
        print("获取失败");
        count++;
        result.message = jsonResult.message ?? '';
      }
    }
    return result;
  }

  //把图片转成webp格式
  static Future<Uint8List> changeImageToWebp(
    Uint8List file, {
    double width = 0,
    double height = 0,
  }) async {
    const int maxDimension = 2000;

    double targetWidth;
    double targetHeight;

    if (width == 0 || height == 0) {
      // 获取原始图片尺寸
      Size originalSize = await getLocalImageDimensions(file);
      double originalWidth = originalSize.width;
      double originalHeight = originalSize.height;

      // 如果都不超过最大尺寸，原尺寸返回
      if (originalWidth <= maxDimension && originalHeight <= maxDimension) {
        targetWidth = originalWidth;
        targetHeight = originalHeight;
      } else {
        // 缩放比例 = 最大边 / 实际最大值
        double scale = maxDimension / max(originalWidth, originalHeight);
        targetWidth = originalWidth * scale;
        targetHeight = originalHeight * scale;
      }
    } else {
      // 外部手动传入的宽高，也做最大限制
      double scale = min(1.0, maxDimension / max(width, height));
      targetWidth = width * scale;
      targetHeight = height * scale;
    }

    // 执行压缩（最终值可能是浮点，取整）
    Uint8List aFile = await compressImage(
      file,
      minWidth: targetWidth.round(),
      minHeight: targetHeight.round(),
    );
    return aFile;
  }

  //上传文件--循环3次
  static Future<ResultData<String>> uploadFileAction(
    String path,
    Uint8List file, {
    int cycle = 3,
    Map<String, dynamic>? header,
  }) async {
    // 获取示例文件路径
    ResultData<String> result = ResultData();
    int count = 0;
    while (count < cycle) {
      JsonResult<Map<String, dynamic>> jsonResult =
          await NetWorkUtil.uploadFile(file, path, header: header);

      if (jsonResult.isSuccess) {
        result.isSuccess = true;
        return result;
      } else {
        count++;
        result.message = jsonResult.message ?? '';
      }
    }
    return result;
  }

  /// 获取上传图片的地址
  static String getUploadText(bool isVideo) {
    DateTime now = DateTime.now();
    String uuid = const Uuid().v1();
    String time =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    String text =
        'filters/images/${time.replaceAll('-', '')}/${uuid.replaceAll('-', '')}.webp';
    if (isVideo) {
      text =
          'filters/videos/${time.replaceAll('-', '')}/${uuid.replaceAll('-', '')}.mp4';
    }

    //  print(text);
    return text;
  }

  //获取图片的宽高
  static Future<Size> getLocalImageDimensions(Uint8List bytes) async {
    final ui.Codec codec = await ui.instantiateImageCodec(bytes);
    final ui.FrameInfo frame = await codec.getNextFrame();
    return Size(frame.image.width.toDouble(), frame.image.height.toDouble());
  }

  //把图片压成80%质量的webp格式: 苹果不能用这个方法
  static Future<Uint8List> compressImage(
    Uint8List file, {
    int minWidth = 1920,
    int minHeight = 1080,
  }) async {
    var quality = 80;
    final imageFile = await FlutterImageCompress.compressWithList(
      file,
      minHeight: minHeight,
      minWidth: minWidth,
      format: CompressFormat.webp,
      quality: quality, // 0-100
    );

    return imageFile;
  }
}
