import 'package:ecommerce_mobile/models/product.dart';
import 'package:ecommerce_mobile/models/product_discount.dart';
import 'package:ecommerce_mobile/models/search_result.dart';
import 'package:ecommerce_mobile/providers/cart_provider.dart';
import 'package:ecommerce_mobile/providers/product_provider.dart';
import 'package:ecommerce_mobile/providers/product_discount_provider.dart';
import 'package:ecommerce_mobile/screens/product_discount_add.dart';
import 'package:ecommerce_mobile/utils/utils_widgets.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProductDiscountListScreen extends StatefulWidget {
  const ProductDiscountListScreen({super.key});

  @override
  State<ProductDiscountListScreen> createState() => _ProductDiscountListScreenState();
}

class _ProductDiscountListScreenState extends State<ProductDiscountListScreen> {
  late ProductDiscountProvider _productDiscountProvider;
  late CartProvider _cartProvider;

  SearchResult<ProductDiscount>? productDiscountResult;

  bool isLoading = true;
  bool hasMore = true;
  int page = 1;
  double discountSum = 0;
  DateTime? discountDate;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    _productDiscountProvider = context.read<ProductDiscountProvider>();
    _cartProvider = context.read<CartProvider>();

    initData();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          !isLoading &&
          hasMore) {
        addNextPageData();
      }
    });

    _searchController.addListener(() {
      initData();
    });
  }

  Future<void> addNextPageData() async {
    try {
      page++;

      var data = await _productDiscountProvider.get(
        filter: {
          'page': page,
          'fts': _searchController.text,
          'discountDate': discountDate?.toIso8601String(),
        },
      );

      if (data.items!.isEmpty) {
        hasMore = false;
        return;
      }

      setState(() {
        productDiscountResult!.items!.addAll(data.items!);
        isLoading = false;
      });
    } on Exception catch (e) {
      alertBox(context, 'Error', e.toString());
    }
  }

  final ScrollController _scrollController = ScrollController();

  Future<void> initData() async {
    try {
      var data = await _productDiscountProvider.get(
        filter: {'fts': _searchController.text, 'discountDate': discountDate?.toIso8601String()},
      );
      debugPrint(discountDate.toString());

      discountSum = 0;
      for (var item in data.items!) {
          discountSum += item.totalSaved;
      }

      //print(data.items?[0].assets[0].base64Content);
      setState(() {
        productDiscountResult = data;
        isLoading = false;
      });
    } on Exception catch (e) {
      alertBox(context, 'Error', e.toString());
    }
  }

  Future<void> _pickDiscountDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: discountDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() => discountDate = picked);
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
          Text('Total Saved on Discounts: ${discountSum}')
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
          itemCount: productDiscountResult?.items?.length ?? 0,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 5,
            childAspectRatio: 0.6,
          ),
          itemBuilder: (_, int index) {
            var productDiscount = productDiscountResult!.items![index];

            return InkWell(
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ProductDiscountDetailsScreen(productDiscount: productDiscount),
                  ),
                );

                if (result == 'reload') {
                  await initData();
                }
              },
              child: Column(
                children: [
                  SizedBox(
                    height: 200,
                    child: productDiscount.assets.firstOrNull != null
                        ? imageFromBase64String(
                            productDiscount.assets[0].base64Content!,
                          )
                        : placeholderImage(),
                  ),
                  SizedBox(height: 8.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          productDiscount.productName ?? "No name",
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          "Old Price: ${productDiscount.oldPrice}",
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          "Discount: ${productDiscount.discount}",
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          "New Price: ${productDiscount.newPrice}",
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          "Validity Period: ${productDiscount.validFrom.toString()} - ${productDiscount.validTo.toString()}",
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () async {
                          await _productDiscountProvider.remove(productDiscount.id);
                          initData();
                        },
                        icon: Icon(Icons.delete),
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
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search Product Discounts',
                prefixIcon: Icon(Icons.search),
                contentPadding: EdgeInsets.symmetric(
                  vertical: 14.0,
                  horizontal: 16.0,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28.0),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[300],
              ),
            ),
          ),
          Expanded(
            child: OutlinedButton(
              onPressed: _pickDiscountDate,
              child: Text(discountDate == null 
                ? 'Discount Date'
                : discountDate!.toString())
            ),
          ),
          IconButton(
            onPressed: () async {
              await initData();
            },
            icon: Icon(Icons.search),
            style: IconButton.styleFrom(
              iconSize: 20,
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                side: BorderSide(width: 1),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          IconButton(
            onPressed: () async {
              final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ProductDiscountDetailsScreen(),
                  ),
                );

              if (result == 'reload') {
                await initData();
              }
            },
            icon: Icon(Icons.add),
            style: IconButton.styleFrom(
              iconSize: 20,
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                side: BorderSide(width: 1),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
