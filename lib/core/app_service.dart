import 'package:job_portal/core/api_client.dart';
import 'package:job_portal/datasource/user_datasource.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:job_portal/provider/user_provider.dart';

class AppService {
  static final ApiClient _apiClient = ApiClient();
  static List<SingleChildWidget> provideMultiProviders() {
    return [
      ChangeNotifierProvider(
        create: (_) => UserProvider(userDatasource: UserDatasource(_apiClient)),
      ),
    ];
  }
}
