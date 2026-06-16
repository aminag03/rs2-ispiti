import 'dart:convert';

import 'package:ecommerce_mobile/model/user.dart';
import 'package:ecommerce_mobile/model/search_result.dart';
import 'package:ecommerce_mobile/providers/base_provider.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:ecommerce_mobile/providers/auth_provider.dart';
import 'package:ecommerce_mobile/model/search_result.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';

class UserProvider extends BaseProvider<User> {
  static String? _baseUrl = const String.fromEnvironment("baseUrl",
        defaultValue: "https://localhost:7093/api/");

  UserProvider() : super("users");

  @override
  User fromJson(dynamic json) {
    return User.fromJson(json);
  }

  Future<SearchResult<User>> getAll({dynamic filter}) async {
    var url = "${_baseUrl}users";

    if (filter != null) {
      var queryString = getQueryString(filter);
      url = "$url?$queryString";
    }

    var uri = Uri.parse(url);
    var headers = createHeaders();

    var response = await http.get(uri, headers: headers);

    if (isValidResponse(response)) {
      var data = jsonDecode(response.body);

      var result = SearchResult<User>();

      result.totalCount = data.length;
      result.items =  List<User>.from(data.map((e) => fromJson(e)));

      return result;
    } else {
      throw new Exception("Unknown error");
    }
    // print("response: ${response.request} ${response.statusCode}, ${response.body}");
  }

  bool isValidResponse(Response response) {
    if (response.statusCode < 299) {
      return true;
    } else if (response.statusCode == 401) {
      throw new Exception("Unauthorized");
    } else {
      print(response.body);
      throw new Exception("Something bad happened please try again");
    }
  }
}