//环境方式
enum Env {
  prod,
  // test,
  dev,
}

class Environment {
  //当前环境
  static Env env = Env.dev;

  static String webBaseUrl() {
    switch (env) {
      case Env.prod:
        return 'https://api-prod.phoma.info';
      case Env.dev:
        return 'http://35.92.149.180:8080';
      default:
        return 'https://api-dev.phoma.info';
    }
  }

  //当前环境的baseUrl
  static String baseUrl() {
    switch (env) {
      case Env.prod:
        return 'https://api-test.kortai.info';
      case Env.dev:
        return 'https://api-test.kortai.info';
      default:
        return 'https://api-test.kortai.info';
    }
  }
}
