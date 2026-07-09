import 'package:ecommerce_mobile/providers/base_provider.dart';

import '../models/payment_card.dart';


class PaymentCardProvider extends BaseProvider<PaymentCard> {
  PaymentCardProvider() : super("PaymentCard");

  @override
  PaymentCard fromJson(data) {
    return PaymentCard.fromJson(data);
  }
}