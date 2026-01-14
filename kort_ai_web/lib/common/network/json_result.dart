class JsonResult<T> {
  bool isSuccess = false;
  String? message = "";
  T? data;
  String? code;
  String? responsetraceid = "";
}

//数据返回结果
class ResultData<T> {
  //是否成功
  bool isSuccess;
  //消息
  String message = "";
  //数据
  T? data;
  //状态码
  String? code;
  //请求时间
  double time;
  //额外的数据
  double cutoutTime;
  double maskTime;
  double scale;
  Map<String, dynamic>? ext;
  //构造函数
  ResultData({
    this.isSuccess = false,
    this.message = '',
    this.data,
    this.code = '',
    this.time = 0,
    this.cutoutTime = 0,
    this.maskTime = 0,
    this.scale = 0,
    this.ext,
  });
}
