
// class IpConfig {
//  static String apiHost = "cloudbusai.com";
//  static String apiAddress = "https://" + apiHost;
//  }



class IpConfig {
  static String apiIp = "192.168.29.25";
  static String apiPort = "8081";
  // static String apiAddress = "http://$apiIp:$apiPort";
  static String apiAddress = "http://" + apiIp + ":" + apiPort;

}

