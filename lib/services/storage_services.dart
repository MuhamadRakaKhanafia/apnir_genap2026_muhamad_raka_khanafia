import 'package:shared_preferences/shared_preferences.dart';


class StorageServices {

  Future<void> saveData(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('username',value);
  }

  Future<String?> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('username');
  }  
}
