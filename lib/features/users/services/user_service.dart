
import 'package:hisabio/core/network/models/api_response.dart';
import 'package:hisabio/model_classes/user/add_user_request.dart';
import 'package:hisabio/model_classes/user/user.dart';
import 'package:hisabio/core/network/api_service.dart';
import 'package:hisabio/core/network/response_result.dart';

class UserService {
  final ApiService _api;

  UserService(this._api);

  static const String _user = "/user";
  static const String _users = "/users";

  // GET USERS
  Future<ResponseResult<List<User>>> getUsers({
    bool showLoader = true,
  }) async {
    final result = await _api.get<Map<String, dynamic>>(
      path: "$_users/get",
      showLoader: showLoader,
    );

    if (result.isFailure) {
      return ResponseResult.error(
        errorMessage:
        result.errorMessage ?? "Something went wrong",
        statusCode: result.statusCode,
      );
    }

    final List<User> users =
    (result.data!["users"] as List<dynamic>)
        .map((e) => User.fromJson(e))
        .toList();

    return ResponseResult.success(
      users,
      result.statusCode,
    );
  }

  // GET USER WITH ROLES
  Future<ResponseResult<Map<String, dynamic>>> getUserWithRoles(
      int userId, {
        bool showLoader = true,
      }) async {
    final result = await _api.get<Map<String, dynamic>>(
      path: '/role/user/get/$userId',
      showLoader: showLoader,
    );

    if (result.isFailure || result.data == null) {
      return ResponseResult.error(
        errorMessage:
        result.errorMessage ?? 'Failed to fetch user roles',
        statusCode: result.statusCode,
      );
    }

    return ResponseResult.success(
      result.data!,
      result.statusCode,
    );
  }

  // UPDATE USER ROLES
  Future<ResponseResult<Map<String, dynamic>>> updateUserRoles({
    required int userId,
    required List<String> roleNames,
  }) async {
    final result = await _api.put<Map<String, dynamic>>(
      path: '/user/roles/$userId',
      data: {
        'roleNames': roleNames,
      },
      showLoader: false,
    );

    if (result.isFailure || result.data == null) {
      return ResponseResult.error(
        errorMessage:
        result.errorMessage ?? 'Failed to update user roles',
        statusCode: result.statusCode,
      );
    }

    return ResponseResult.success(
      result.data!,
      result.statusCode,
    );
  }

  // SEARCH USERS
  // SEARCH USERS
  Future<ResponseResult<List<User>>> searchUsers({
    required String keyword,
    bool showLoader = true,
  }) async {
    final result = await _api.get<dynamic>(
      path: "$_users/search",
      queryParameters: {
        "keyword": keyword,
      },
      showLoader: showLoader,
    );

    if (result.isFailure) {
      return ResponseResult.error(
        errorMessage: result.errorMessage ?? "Something went wrong",
        statusCode: result.statusCode,
      );
    }

    final data = result.data;

    if (data is! List) {
      return ResponseResult.error(
        errorMessage: "Invalid users search response",
        statusCode: result.statusCode,
      );
    }

    final List<User> users = data
        .whereType<Map<String, dynamic>>()
        .map(User.fromJson)
        .toList();

    return ResponseResult.success(
      users,
      result.statusCode,
    );
  }

  // ADD USER
  Future<ResponseResult<ApiResponse>> addUser(
      AddUserRequest request,
      ) async {
    final result = await _api.post<Map<String, dynamic>>(
      path: "$_user/add",
      data: request.toJson(),
    );

    if (result.isFailure) {
      return ResponseResult.error(
        errorMessage:
        result.errorMessage ?? "Something went wrong",
        statusCode: result.statusCode,
      );
    }

    final response = ApiResponse.fromJson(result.data!);

    if (!response.success) {
      return ResponseResult.error(
        errorMessage: response.message,
        statusCode: result.statusCode,
      );
    }

    return ResponseResult.success(
      response,
      result.statusCode,
    );
  }

  // UPDATE PASSWORD
  Future<ResponseResult<ApiResponse>> updatePassword({
    required Map<String, dynamic> body,
  }) async {
    final result = await _api.put<Map<String, dynamic>>(
      path: "/admin/change/password",
      data: body,
    );

    if (result.isFailure) {
      return ResponseResult.error(
        errorMessage:
        result.errorMessage ?? "Something went wrong",
        statusCode: result.statusCode,
      );
    }

    final response = ApiResponse.fromJson(result.data!);

    if (!response.success) {
      return ResponseResult.error(
        errorMessage: response.message,
        statusCode: result.statusCode,
      );
    }

    return ResponseResult.success(
      response,
      result.statusCode,
    );
  }

  // DELETE USER
  Future<ResponseResult<ApiResponse>> deleteUser(int id) async {
    final result = await _api.post<Map<String, dynamic>>(
      path: "$_user/delete/$id",
    );

    if (result.isFailure) {
      return ResponseResult.error(
        errorMessage:
        result.errorMessage ?? "Something went wrong",
        statusCode: result.statusCode,
      );
    }

    final response = ApiResponse.fromJson(result.data!);

    if (!response.success) {
      return ResponseResult.error(
        errorMessage: response.message,
        statusCode: result.statusCode,
      );
    }

    return ResponseResult.success(
      response,
      result.statusCode,
    );
  }
}
