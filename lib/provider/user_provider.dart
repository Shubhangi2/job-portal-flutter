import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart';
import 'package:job_portal/core/failure.dart';
import 'package:job_portal/datasource/user_datasource.dart';
import 'package:job_portal/models/user_model.dart';

class UserProvider extends ChangeNotifier {
  final UserDatasource userDatasource;

  UserProvider({required this.userDatasource});

  Future<Either<Failure, UserModel>> loginUser({
    required String userId,
    required String password,
  }) async {
    return await userDatasource.loginUser(userId: userId, password: password);
  }
}
