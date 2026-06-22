import 'package:ecommerce_mobile/providers/auth_provider.dart';
import 'package:ecommerce_mobile/providers/user_provider.dart';
import 'package:ecommerce_mobile/providers/cart_provider.dart';
import 'package:ecommerce_mobile/providers/cart_be_provider.dart';
import 'package:ecommerce_mobile/providers/cart_item_be_provider.dart';
import 'package:ecommerce_mobile/models/cart_be.dart';
import 'package:ecommerce_mobile/models/cart_item_be.dart';
import 'package:ecommerce_mobile/models/user.dart';
import 'package:ecommerce_mobile/providers/order_provider.dart';
import 'package:ecommerce_mobile/screens/order_detail_screen.dart';
import 'package:ecommerce_mobile/utils/api_client_exception.dart';
import 'package:ecommerce_mobile/utils/utils_widgets.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CartListScreen extends StatefulWidget {
  final VoidCallback? onGoToHome;

  const CartListScreen({super.key, this.onGoToHome});

  @override
  State<CartListScreen> createState() => _CartListScreenState();
}

class _CartListScreenState extends State<CartListScreen> {
  late CartProvider _cartProvider;
  late CartBEProvider _cartBEProvider;
  late CartItemBEProvider _cartItemBEProvider;
  late UserProvider _userProvider;
  late User user;
  CartBE? cart;
  bool _checkoutBusy = false;

  @override
  void initState() {
    super.initState();
    _cartProvider = context.read<CartProvider>();
    _cartBEProvider = context.read<CartBEProvider>();
    _cartItemBEProvider = context.read<CartItemBEProvider>();
    _userProvider = context.read<UserProvider>();

    initData();
  }

  Future<void> initData() async {
    try {
      var result = await _userProvider.getById(
        int.tryParse(AuthProvider.accessTokenDecoded?['Id'] ?? '0') ?? 0,
      );

      var cartResult = await _cartBEProvider.getByUserId(result!.id);

      //print(data.items?[0].assets[0].base64Content);
      setState(() {
        user = result;
        cart = cartResult;
      });
    } on Exception catch (e) {
      alertBox(context, 'Error', e.toString());
    }
  }

  double _subtotal() {
    return cart!.cartItems.fold<double>(
      0,
      (sum, item) =>
          sum + (item.productPrice ?? 0) * item.quantity,
    );
  }

  Future<void> _checkout() async {
    if (AuthProvider.accesstoken == null ||
        AuthProvider.accesstoken!.isEmpty) {
      alertBox(context, 'Login required', 'Please log in to place an order.');
      return;
    }

    if (cart?.cartItems.isEmpty ?? true) {
      return;
    }

    final invalid = cart!.cartItems
        .where((e) => e.productId == null)
        .toList();
    if (invalid.isNotEmpty) {
      alertBox(context, 'Cart error', 'Some items are missing a product id.');
      return;
    }

    setState(() => _checkoutBusy = true);
    try {
      final payload = cart!.cartItems
          .map(
            (e) => <String, dynamic>{
              'productId': e.productId,
              'quantity': e.quantity,
            },
          )
          .toList();
      final order = await context.read<OrderProvider>().checkout(payload, cart!.id);
      debugPrint("checked out");

      await _cartBEProvider.clearCart(cart!.id);

      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => OrderDetailScreen(orderId: order.id),
        ),
      );
    } on ApiClientException catch (e) {
      if (mounted) {
        alertBox(context, 'Order could not be placed', e.message);
      }
    } on Exception catch (e) {
      if (mounted) {
        alertBox(context, 'Checkout', e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _checkoutBusy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, CartBEProvider cartBEProvider, child) {
        return SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(child: _buildItemList()),
              if ((cart?.cartItems.isNotEmpty) ?? false) _buildFooter(cartBEProvider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFooter(CartBEProvider cartBEProvider) {
    final total = _subtotal();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Estimated total', style: TextStyle(fontSize: 16)),
              Text(
                '\$${total.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: _checkoutBusy ? null : _checkout,
              child: _checkoutBusy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Place order'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemList() {
    if (cart == null ||cart!.cartItems.isEmpty) {
      return _buildEmptyCart();
    }
    return ListView.builder(
      itemCount: cart!.cartItems.length,
      itemBuilder: (context, index) {
        var cartItem = cart!.cartItems[index];
        return ListTile(
          title: Text(cartItem.productName ?? ""),
          subtitle: Text('Quantity: ${cartItem.quantity}'),
          trailing: IconButton(
            icon: Icon(Icons.remove_shopping_cart),
            onPressed: () async {
              //_cartProvider.removeFromCart(cartItem.product);
              await _cartItemBEProvider.remove(cartItem.id);
              initData();
            },
          ),
        );
      },
    );
  }

  Widget _buildEmptyCart() {
    return GestureDetector(
      onTap: widget.onGoToHome,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              "Your cart is empty",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              "Tap to browse products",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: widget.onGoToHome,
              icon: Icon(Icons.home),
              label: Text("Go to Home"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Your Cart",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            "Review your selected items before checkout.",
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          ElevatedButton(
            onPressed: () async {
              if (cart != null) {
                await _cartBEProvider.clearCart(cart!.id);
                await initData();
              }
            },
            child: Text("Clear cart"),
          )
        ],
      ),
    );
  }
}
