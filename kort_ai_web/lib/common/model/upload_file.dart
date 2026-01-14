// To parse this JSON data, do
//
//     final UploadFileModel = UploadFileModelFromJson(jsonString);

import 'dart:convert';

UploadFileModel uploadFileModelFromJson(String str) =>
    UploadFileModel.fromJson(json.decode(str));

String uploadFileModelToJson(UploadFileModel data) =>
    json.encode(data.toJson());

// 上传文件模型
class UploadFileModel {
  /// 资源url
  String? resourceUrl;

  /// 上传路径工作流
  String? presignedUrl;
  String? httpMethod;
  bool isUpload;
  Map<String, dynamic>? header;
  int counts;

  UploadFileModel({
    this.resourceUrl,
    this.presignedUrl,
    this.httpMethod,
    this.header,
    // 是否上传
    this.isUpload = false,
    this.counts = 0,
  });

  factory UploadFileModel.fromJson(Map<String, dynamic> json) =>
      UploadFileModel(
        resourceUrl: json["resourceUrl"],
        presignedUrl: json["presignedUrl"],
        httpMethod: json["httpMethod"],
        header: (json["headers"]),
      );

  Map<String, dynamic> toJson() => {
    "resourceUrl": resourceUrl,
    "presignedUrl": presignedUrl,
    "httpMethod": httpMethod,
    "headers": header,
  };
}
