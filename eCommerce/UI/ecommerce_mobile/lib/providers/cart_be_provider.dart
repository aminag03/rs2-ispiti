import 'package:ecommerce_mobile/models/cart_be.dart';
import 'package:ecommerce_mobile/providers/base_provider.dart';
import 'package:ecommerce_mobile/providers/base_provider.dart';

import 'dart:convert';
import 'package:http/http.dart' as http;

class CartBEProvider extends BaseProvider<CartBE> {
  CartBEProvider() : super("Cart");

  @override
  CartBE fromJson(data) {
    return CartBE.fromJson(data);
  }

  Future<CartBE?> getByUserId(int userId) async {
    var url = "${BaseProvider.baseUrl}Cart/User/$userId";
    var uri = Uri.parse(url);
    var headers = createHeaders();

    http.Response response = await http.get(uri, headers: headers);
    print(
      "response: ${response.request} ${response.statusCode}, ${response.body}",
    );

    if (response == null) {
      return null;
    }

    validateResponse(response);
    var data = jsonDecode(response.body);

    return fromJson(data);
  }

  Future clearCart(int id) async {
    var url = "${BaseProvider.baseUrl}Cart/ClearCart/$id";
    var uri = Uri.parse(url);
    var headers = createHeaders();

    var response = await http.delete(uri, headers: headers);

    validateResponse(response);
  }
}
