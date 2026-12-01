import 'package:dio/dio.dart';

/// The one and only Dio client for the whole app.
/// Every service uses [ApiClient.dio]; no request sets its own headers or timeouts.
class ApiClient {
  ApiClient._(); // private constructor: nobody can create an ApiClient object

  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: "https://kitsu.app/api/edge",

      // How long to wait while opening the connection to the server.
      connectTimeout: const Duration(seconds: 10),

      // How long to wait for the server to send the response back.
      receiveTimeout: const Duration(seconds: 15),

      // How long to wait while uploading the request body.
      sendTimeout: const Duration(seconds: 10),

      // Headers sent with every request. Kitsu uses the JSON:API format.
      headers: {
        "Accept": "application/vnd.api+json",
        "Content-Type": "application/vnd.api+json",
      },
    ),
  );
}
