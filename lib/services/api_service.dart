import 'dart:convert';

import 'package:campus_lost_found/models/post_model.dart';
import 'package:campus_lost_found/models/user_model.dart';
import 'package:campus_lost_found/services/shared_preferences_service.dart';
import 'package:http/http.dart';
import 'package:logger/logger.dart';

class ApiService {
  static final Logger _logger = Logger();

  static final String _baseUrl =
      "https://campus-lost-found-app-9dac6aab.fastapicloud.dev";

  static Future<dynamic> getUsers() async {
    try {
      final response = await get(Uri.parse("$_baseUrl/users"));

      final result = jsonDecode(response.body);

      _logger.i(result);

      return result;
    } catch (e) {
      _logger.e(e.toString());
      return e.toString();
    }
  }

  static Future<dynamic> getOneUser({required String uid}) async {
    try {
      final response = await get(Uri.parse("$_baseUrl/users/$uid"));

      final result = jsonDecode(response.body);

      _logger.i(result[0]);

      return result[0];
    } catch (e) {
      _logger.e(e.toString());
      return e.toString();
    }
  }

  static Future<dynamic> getPosts() async {
    try {
      final response = await get(Uri.parse("$_baseUrl/posts"));

      final result = jsonDecode(response.body);

      _logger.i(result);

      return result;
    } catch (e) {
      _logger.e(e.toString());
      return e.toString();
    }
  }

  static Future<dynamic> getOnePost({required String itemId}) async {
    try {
      final response = await get(Uri.parse("$_baseUrl/posts/$itemId"));

      final result = jsonDecode(response.body);

      _logger.i(result);

      return result;
    } catch (e) {
      _logger.e(e.toString());
      return e.toString();
    }
  }

  static Future<dynamic> getPostsByCategory({required String category}) async {
    try {
      final response = await get(
        Uri.parse("$_baseUrl/posts/category/$category"),
      );

      final result = jsonDecode(response.body);

      _logger.i(result);

      return result;
    } catch (e) {
      _logger.e(e.toString());
      return e.toString();
    }
  }

  static Future<dynamic> getPostsByType({required String type}) async {
    try {
      final response = await get(Uri.parse("$_baseUrl/posts/type/$type"));

      final result = jsonDecode(response.body);

      _logger.i(result);

      return result;
    } catch (e) {
      _logger.e(e.toString());
      return e.toString();
    }
  }

  static Future<dynamic> getPostsByUid({required String uID}) async {
    try {
      final response = await get(Uri.parse("$_baseUrl/posts/uid/$uID"));

      final result = jsonDecode(response.body);

      _logger.i(result);

      return result;
    } catch (e) {
      _logger.e(e.toString());
      return e.toString();
    }
  }

  static Future<bool> createUser({required UserModel userModel}) async {
    try {
      final response = await post(
        Uri.parse("$_baseUrl/users"),
        body: jsonEncode({
          "email": userModel.email,
          "password": userModel.password,
        }),
        headers: {"Content-Type": "application/json"},
      );

      final decoded = jsonDecode(response.body);

      _logger.i(decoded);

      if (response.statusCode == 200) {
        await SharedPreferencesService.saveUserEmail(
          userEmail: decoded['email'],
        );
        return true;
      }

      return false;
    } catch (e) {
      _logger.e(e.toString());

      return false;
    }
  }

  static Future<bool> loginUser({required UserModel userModel}) async {
    try {
      final response = await post(
        Uri.parse("$_baseUrl/user/login"),
        body: jsonEncode({
          "email": userModel.email,
          "password": userModel.password,
        }),
        headers: {"Content-Type": "application/json"},
      );

      final decoded = jsonDecode(response.body);
      _logger.i(decoded);

      if (response.statusCode == 200) {
        await SharedPreferencesService.saveUserEmail(
          userEmail: decoded['email'],
        );
        return true;
      }

      return false;
    } catch (e) {
      _logger.e(e.toString());

      return false;
    }
  }

  static Future<void> createPost({required PostModel postModel}) async {
    try {
      final postBody = {
        "item_title": postModel.itemTitle,
        "item_category": postModel.itemCategory,
        "item_description": postModel.itemDescription,
        "item_photo": postModel.itemPhoto,
        "campus_building": postModel.campusBuilding,
        "specific_location": " ",
        "date": postModel.date,
        "uid": postModel.uid,
        "post_type": postModel.postType,
      };

      final response = await post(
        Uri.parse("$_baseUrl/posts"),
        body: jsonEncode(postBody),
        headers: {"Content-Type": "application/json"},
      );

      _logger.i(response.body);
    } catch (e) {
      _logger.e(e.toString());
    }
  }

  static Future<void> deletePost({required String itemId}) async {
    try {
      final response = await delete(
        Uri.parse("$_baseUrl/posts/$itemId"),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
      );

      if (response.statusCode == 200) {
        _logger.i("Post $itemId has been deleted");
      } else {
        _logger.e("Something went wrong");
      }
    } catch (e) {
      _logger.e(e.toString());
    }
  }
}
