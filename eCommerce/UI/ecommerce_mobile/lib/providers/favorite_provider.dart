import 'dart:convert';

import 'package:ecommerce_mobile/providers/base_provider.dart';
import 'package:http/http.dart' as http;

import '../models/favorite.dart';


class FavoriteProvider extends BaseProvider<Favorite> {
  FavoriteProvider() : super("Favorite");

  @override
  Favorite fromJson(data) {
    return Favorite.fromJson(data);
  }

  Future<dynamic> getFirstUserProductFavorite(int userId, int productId) async {
    var url = "${BaseProvider.baseUrl}$endpoint/UserProductFavorite?userId=${userId}&productId=${productId}";
    
    var uri = Uri.parse(url);

    var headers = createHeaders();

    http.Response response = await http.get(uri, headers: headers);

    if (response.statusCode == 404) {
      return null;
    }

    validateResponse(response);

    if (response.body.isEmpty || response.body == "null") {
    return null;
  }

  var data = jsonDecode(response.body);
  return fromJson(data);
  }
}