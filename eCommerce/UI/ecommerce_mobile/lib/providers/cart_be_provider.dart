import 'dart:convert';

import 'package:ecommerce_mobile/providers/base_provider.dart';
import 'package:http/http.dart' as http;
import '../models/cart_be.dart';


class CartBEProvider extends BaseProvider<CartBE> {
  CartBEProvider() : super("Cart");

  @override
  CartBE fromJson(data) {
    return CartBE.fromJson(data);
  }

  Future<CartBE?> getByUserId(int userId) async {
    final uri = Uri.parse('${BaseProvider.baseUrl}Cart/User?userId=${userId}');
    final headers = createHeaders();

    final response = await http.get(uri, headers: headers);
    print(
      "response: ${response.request} ${response.statusCode}, ${response.body}",
    );
    validateResponse(response);

    if (response.statusCode == 204 || response.body.isEmpty) {
      return null;
    }

    return CartBE.fromJson(jsonDecode(response.body));
  }
}