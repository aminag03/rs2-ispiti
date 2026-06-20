import 'package:ecommerce_mobile/models/product.dart';
import 'package:ecommerce_mobile/models/search_result.dart';
import 'package:ecommerce_mobile/models/user.dart';
import 'package:ecommerce_mobile/models/favorite.dart';
import 'package:ecommerce_mobile/models/cart_be.dart';
import 'package:ecommerce_mobile/models/cart_item_be.dart';
import 'package:ecommerce_mobile/providers/cart_provider.dart';
import 'package:ecommerce_mobile/providers/cart_be_provider.dart';
import 'package:ecommerce_mobile/providers/cart_item_be_provider.dart';
import 'package:ecommerce_mobile/providers/auth_provider.dart';
import 'package:ecommerce_mobile/providers/favorite_provider.dart';
import 'package:ecommerce_mobile/providers/user_provider.dart';
import 'package:ecommerce_mobile/providers/product_provider.dart';
import 'package:ecommerce_mobile/screens/product_details_screen.dart';
import 'package:ecommerce_mobile/utils/utils_widgets.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:collection/collection.dart';

class FavoriteListScreen extends StatefulWidget {
  const FavoriteListScreen({super.key});

  @override
  State<FavoriteListScreen> createState() => _FavoriteListScreenState();
}

class _FavoriteListScreenState extends State<FavoriteListScreen> {
  late ProductProvider _productProvider;
  late CartProvider _cartProvider;
  late CartBEProvider _cartBEProvider;
  late CartItemBEProvider _cartItemBEProvider;
  late FavoriteProvider _favoriteProvider;
  late UserProvider _userProvider;
  late User user;
  CartBE? cart;
  Map<int, Product> _productCache = {};
  DateTime? dateTimeFrom;
  DateTime? dateTimeTo;

  SearchResult<Favorite>? favoriteResult;

  bool isLoading = true;
  bool hasMore = true;
  int page = 1;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    _productProvider = context.read<ProductProvider>();
    _cartProvider = context.read<CartProvider>();
    _favoriteProvider = context.read<FavoriteProvider>();
    _userProvider = context.read<UserProvider>();
    _cartBEProvider = context.read<CartBEProvider>();
    _cartItemBEProvider = context.read<CartItemBEProvider>();

    initData();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          !isLoading &&
          hasMore) {
        addNextPageData();
      }
    });
  }

  Future<void> addNextPageData() async {
    try {
      page++;

      var data = await _favoriteProvider.get(
        filter: {
          'page': page,
          'userId': user!.id,
          if (dateTimeFrom != null) 
            'dateTimeFrom': dateTimeFrom!.toIso8601String()
          ,
          if (dateTimeTo != null) 
            'dateTimeTo': dateTimeTo!.toIso8601String(),
          
        },
      );

      if (data.items!.isEmpty) {
        hasMore = false;
        return;
      }

      if (data.items != null) {
        for (var fav in data.items!) {
          var p = await _productProvider.getById(fav.productId!);
          _productCache[fav.productId!] = p;
        }
      }

      setState(() {
        favoriteResult!.items!.addAll(data.items!);
        isLoading = false;
      });
    } on Exception catch (e) {
      alertBox(context, 'Error', e.toString());
    }
  }

  final ScrollController _scrollController = ScrollController();

  Future<void> initData() async {
    try {
      var resultUser = await _userProvider.getById(
        int.tryParse(AuthProvider.accessTokenDecoded?['Id'] ?? '0') ?? 0,
      );
      var resultCart = await _cartBEProvider.getByUserId(resultUser!.id);

      var data = await _favoriteProvider.get(
        filter: {
          'userId': resultUser!.id,
          if (dateTimeFrom != null) 
            'dateTimeFrom': dateTimeFrom!.toIso8601String()
          ,
          if (dateTimeTo != null) 
            'dateTimeTo': dateTimeTo!.toIso8601String()
          ,
        },
      );

      if (data.items != null) {
        for (var fav in data.items!) {
          var p = await _productProvider.getById(fav.productId!);
          _productCache[fav.productId!] = p;
        }
      }

      //print(data.items?[0].assets[0].base64Content);
      setState(() {
        favoriteResult = data;
        isLoading = false;
        user = resultUser;
        cart = resultCart;
      });
    } on Exception catch (e) {
      alertBox(context, 'Error', e.toString());
    }
  }

  Future<void> pickDateFrom() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: dateTimeFrom ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: dateTimeTo ?? DateTime.now(),
    );
    if (picked != null) {
      setState(() => dateTimeFrom = picked);
      initData();
    }
  }

  Future<void> pickDateTo() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: dateTimeTo ?? DateTime.now(),
      firstDate: dateTimeFrom ?? DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => dateTimeTo = picked.add(const Duration(hours: 23, minutes: 59, seconds: 59)));
      initData();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          _buildSearch(),
          isLoading ? CircularProgressIndicator() : _buildProductsGrid(context),
        ],
      ),
    );
  }

  Expanded _buildProductsGrid(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8.0, 0.0, 8.0, 0.0),
        child: GridView.builder(
          controller: _scrollController,
          itemCount: favoriteResult?.items?.length ?? 0,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 5,
            childAspectRatio: 0.6,
          ),
          itemBuilder: (_, int index) {
            var favorite = favoriteResult!.items![index];
            var product = _productCache[favorite!.productId];

            return InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ProductDetailsScreen(product: product),
                  ),
                );
              },
              child: Column(
                children: [
                  SizedBox(
                    height: 200,
                    child: product!.assets.firstOrNull != null
                        ? imageFromBase64String(
                            product!.assets[0].base64Content!,
                          )
                        : placeholderImage(),
                  ),
                  SizedBox(height: 8.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          product!.name ?? "No name",
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${product!.price?.toStringAsFixed(2)} \$',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Padding _buildSearch() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 12.0),
      child: Row(
        children: [
          IconButton(
            onPressed: () async {
              if (favoriteResult!.items != null) {
                if (cart == null) {
                  cart = await _cartBEProvider.insert({'userId': user!.id});

                  for (var p in _productCache.values) {
                    await _cartItemBEProvider.insert({
                      'cartId': cart!.id,
                      'productId': p.id,
                      'quantity': 1
                    });
                  }
                } else {
                  for (var p in _productCache.values) {
                    CartItemBE? existing = cart!.cartItems.firstWhereOrNull(
                      (ci) => ci.productId == p.id
                    );

                    if (existing != null) {
                      await _cartItemBEProvider.update(existing!.id, {
                        'cartId': existing!.cartId,
                        'productId': existing!.productId,
                        'quantity': existing!.quantity + 1,
                        'updatedAt': DateTime.now().toIso8601String()
                      });
                    } else {
                      await _cartItemBEProvider.insert({
                        'cartId': cart!.id,
                        'productId': p.id,
                        'quantity': 1
                      });
                    }

                    /*if (!cart!.items.isEmpty) {
                      for (var ci in cart!.items!) {
                        if (ci.productId == p.id) {
                          await _cartItemBEProvider.update(ci.id, {
                            'cartId': ci.cartId,
                            'productId': ci.productId,
                            'quantity': ci.quantity + 1,
                            'updatedAt': DateTime.now()
                          });
                        }
                      }
                    } else {
                      await _cartItemBEProvider.insert({
                        'cartId': cart!.id,
                        'productId': p.id,
                        'quantity': 1
                      });
                    }*/
                  }
                }

                for (var fav in favoriteResult!.items!) {
                  await _favoriteProvider.remove(fav!.id);
                }

                initData();
              }
            },
            icon: Icon(Icons.add_shopping_cart),
            style: IconButton.styleFrom(
              iconSize: 18,
              side: BorderSide(
                color: Theme.of(context).colorScheme.primary,
                width: 1.0,
              ),
              foregroundColor: Theme.of(
                context,
              ).colorScheme.primary,
            ),
          ),
          Expanded(
            child: OutlinedButton(
              onPressed: pickDateFrom,
              child: Text(dateTimeFrom == null ? 'From Date' :
              dateTimeFrom!.toLocal().toString())
            )
          ),
          Expanded(
            child: OutlinedButton(
              onPressed: pickDateTo,
              child: Text(dateTimeTo == null ? 'To Date' :
              dateTimeTo!.toLocal().toString())
            )
          ),
        ],
      ),
    );
  }
}
