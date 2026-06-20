import 'package:ecommerce_mobile/providers/base_provider.dart';

import '../models/cart_item_be.dart';


class CartItemBEProvider extends BaseProvider<CartItemBE> {
  CartItemBEProvider() : super("CartItem");

  @override
  CartItemBE fromJson(data) {
    return CartItemBE.fromJson(data);
  }
}