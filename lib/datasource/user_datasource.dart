import 'package:fpdart/fpdart.dart';
import 'package:job_portal/core/api_client.dart';
import 'package:job_portal/core/failure.dart';
import 'package:job_portal/models/user_model.dart';

class UserDatasource {
  final ApiClient _apiClient;

  UserDatasource(this._apiClient);

  Future<Either<Failure, UserModel>> loginUser({
    required String userId,
    required String password,
  }) async {
    final data = {"userId": userId, "password": password};
    print(data);
    final result = await _apiClient.post<Map<String, dynamic>>(
      '/auth/login',
      data: data,
      parser: (responseData) => responseData,
      customErrorMessage: "Failed to login",
    );
    return result.fold((failure) => left(failure), (responseData) async {
      if (responseData["message"] == "Success") {
        UserModel userModel = UserModel.fromJson(responseData["data"][0]);
        return right(userModel);
      }
      if (responseData['data'] == 'Invalid Token') {
        return left(Failure('Invalid username or password'));
      }
      if (responseData['message'] == 'false') {
        if (responseData['data'] == 'Device ID mismatch observed.') {
          return left(Failure('Device ID mismatch observed.'));
        }
        return left(Failure('Invalid username or password'));
      }
      return left(Failure(responseData["message"]));
    });
  }
}
