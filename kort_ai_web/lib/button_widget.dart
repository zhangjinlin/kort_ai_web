import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_dropzone/flutter_dropzone.dart';

/// 图片添加组件 -----
class AddButtonWidget extends StatefulWidget {
  final String text;
  final Function(Uint8List data)? onSelectedImage;
  const AddButtonWidget({super.key, this.onSelectedImage, required this.text});

  @override
  State<AddButtonWidget> createState() => _AddButtonWidgetState();
}

class _AddButtonWidgetState extends State<AddButtonWidget> {
  /// 拖拽控制器
  late DropzoneViewController controller;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        buildZone(context),
        GestureDetector(
          onTap: () {
            _pickImage();
          },
          child: Container(
            width: 150,
            height: 50,

            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              color: Colors.green,
            ),
            alignment: Alignment.center,
            child: Text(widget.text),

            // child: buildZone(context),
          ),
        ),
      ],
    );
  }

  Future<void> _pickImage() async {
    var files = await controller.pickFiles(
      mime: ['image/jpeg', 'image/png', 'image/webp', 'image/jpg', 'video/mp4'],
    );
    if (files.isNotEmpty) {
      final file = files.first;
      final name = await controller.getFilename(file);
      final data = await controller.getFileData(file);
      widget.onSelectedImage?.call(data);
      debugPrint("收到图片：$name，大小 ${data.lengthInBytes} 字节");
    }
  }

  Widget buildZone(BuildContext context) => Builder(
    builder: (context) => Container(
      width: 1,
      height: 1,
      child: DropzoneView(
        operation: DragOperation.copy,
        cursor: CursorType.pointer,
        onCreated: (ctrl) => controller = ctrl,
        onLoaded: () => debugPrint('Zone 1 loaded'),
        onError: (error) => debugPrint('Zone 1 error: $error'),
        onHover: () => debugPrint('Zone 1 hovered'),
        onLeave: () => debugPrint('Zone 1 left'),
        onDropFile: (file) async {
          var list = ['image/jpeg', 'image/png', 'image/webp', 'image/jpg'];
          if (list.contains(file.type.toLowerCase())) {
            final name = await controller.getFilename(file);
            final data = await controller.getFileData(file);
            widget.onSelectedImage?.call(data);
            debugPrint("收到图片：$name，大小 ${data.lengthInBytes} 字节");
          } else {}
        },
        onDropString: (s) {},
        onDropInvalid: (mime) => debugPrint('Zone 1 invalid MIME: $mime'),
        onDropFiles: (files) => debugPrint('Zone 1 drop multiple: $files'),
        onDropStrings: (strings) =>
            debugPrint('Zone 1 drop multiple: $strings'),
      ),
    ),
  );
}
