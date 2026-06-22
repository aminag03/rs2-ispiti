import 'package:ecommerce_mobile/models/cart_event.dart';
import 'package:ecommerce_mobile/providers/base_provider.dart';

class CartEventProvider extends BaseProvider<CartEvent> {
  CartEventProvider() : super("CartEvent");

  @override
  CartEvent fromJson(data) {
    return CartEvent.fromJson(data);
  }
}
