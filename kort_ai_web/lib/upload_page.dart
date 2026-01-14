import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:kort_ai_web/button_widget.dart';
import 'package:kort_ai_web/common/request/image_upload.dart';

/// 上传数据页面
class UploadDataPage extends StatefulWidget {
  const UploadDataPage({super.key});

  @override
  State<UploadDataPage> createState() => _UploadDataPageState();
}

class _UploadDataPageState extends State<UploadDataPage> {
  RxString imageText = ''.obs;
  RxString videoText = ''.obs;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('上传数据')),
      body: Container(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          // mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(height: 24),
            _loginButtonWidget(),
            SizedBox(height: 24),
            _buildUploadButton(),
            SizedBox(height: 24),
            _buildImageText(),
            _buildUploadVideoButton(),
            SizedBox(height: 24),
            _buildVideoText(),
          ],
        ),
      ),
    );
  }

  Widget _loginButtonWidget() {
    return TextButton(
      onPressed: () {
        KAImageRequest.loginDataAction();
        // imageText.value = "上传成功";
      },
      child: Text("登录"),
    );
  }

  Widget _buildUploadButton() {
    return AddButtonWidget(
      text: "上传图片",
      onSelectedImage: (data) {
        // imageText.value = "上传成功";
        KAImageRequest.uploadFilewithStep(data).then((result) {
          imageText.value = result.data.toString();
        });
      },
    );
  }

  Widget _buildImageText() {
    return Obx(
      () => Padding(
        padding: EdgeInsets.only(top: 12, bottom: 12),
        child: GestureDetector(
          onDoubleTap: () {
            /// 复制文本
            Clipboard.setData(ClipboardData(text: imageText.value));
          },
          child: Text(imageText.value),
        ),
      ),
    );
  }

  Widget _buildVideoText() {
    return Obx(
      () => Padding(
        padding: EdgeInsets.only(top: 12, bottom: 12),
        child: GestureDetector(
          onDoubleTap: () {
            /// 复制文本
            Clipboard.setData(ClipboardData(text: videoText.value));
          },
          child: Text(videoText.value),
        ),
      ),
    );
  }

  Widget _buildUploadVideoButton() {
    return AddButtonWidget(
      text: "上传视频",
      onSelectedImage: (data) {
        // videoText.value = "上传成功";
        print("有没有走这个方法");
        KAImageRequest.uploadFilewithStep(data, isVideo: true).then((result) {
          videoText.value = result.data.toString();
        });
      },
    );
  }
}
