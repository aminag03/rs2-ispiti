import 'package:ecommerce_mobile/layouts/master_screen.dart';
import 'package:ecommerce_mobile/model/cart_provider.dart';
import 'package:ecommerce_mobile/model/product.dart';
import 'package:ecommerce_mobile/model/product_discount.dart';
import 'package:ecommerce_mobile/model/search_result.dart';
import 'package:ecommerce_mobile/providers/utils.dart';
import 'package:ecommerce_mobile/screens/product_discount_add.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ecommerce_mobile/providers/product_provider.dart';
import 'package:ecommerce_mobile/providers/product_discount_provider.dart';

class ProductDiscountList extends StatefulWidget {
  const ProductDiscountList({super.key});

  @override
  State<ProductDiscountList> createState() => _ProductDiscountListState();
}

class _ProductDiscountListState extends State<ProductDiscountList> {
  late ProductDiscountProvider productDiscountProvider;
  late CartProvider cartProvider;

  TextEditingController searchController = TextEditingController();

  SearchResult<ProductDiscount>? data;
  String totalSaved = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  
  }

  @override
  void initState() {
    super.initState();
    productDiscountProvider = context.read<ProductDiscountProvider>();
    cartProvider = context.read<CartProvider>();
    searchController.addListener(() {
        loadData();
    });
    loadData();
  }

  void loadData() async {
    var productDiscounts = await productDiscountProvider.get(filter: {
      "fts": searchController.text,
    });
    this.data = productDiscounts;
    this.totalSaved = data?.totalSavedMoney?.toString() ?? '0';
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return MasterScreen(
      title: "Product Discount List",
      child: Center(
        child: Column(
          children: [
            _buildSearch(),
            _buildResultView(),
            Text(totalSaved)
          ],
        ),
      ),
    );
  }

  Widget _buildSearch() {
    return Padding(
        padding: EdgeInsets.all(10),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: "Search",
                  border: OutlineInputBorder(),
                ),
                controller: searchController,
              ),
            ),
            SizedBox(width: 10),
            ElevatedButton(
              onPressed: () async {
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => ProductDiscountDetailsScreen()));
              },
              child: Text("Add New Discount"),
            ),
            SizedBox(width: 10),
          ],
        ));
  }
  

  Widget _buildResultView() {
    return Expanded(child: Container(
      width: double.infinity,
      child: SingleChildScrollView(
        child: Container(
              height: 600,
              child: GridView(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 4 / 4,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 30
                ),
                scrollDirection: Axis.horizontal,
                children: _buildProductCardList(),
              ),
            ),
      ),
    ));
  }

    List<Widget> _buildProductCardList() {
    if (data == null || data?.items?.length == 0) {
      return [Text("No data...")];
    }

    List<Widget> list = data!.items!.map((x) => Container(
      child: Column(
        children: [
          Container(
            height: 100,
            width: 100,
            child: x.assets.firstOrNull == null ? Placeholder() : imageFromString(x.assets.first.base64Content),
          ),
          Text(x.productName),
          Text("Discount: " + formatNumber(x.discount)),
          Text("Old price: " + formatNumber(x.oldProductPrice)),
          Text("New price: " + formatNumber(x.newProductPrice)),
          Text("Valid from " + x.validFrom.toString() + " to " + x.validUntil.toString()),
          ElevatedButton(
              onPressed: () async {
                var filter = {
                  "fts": searchController.text,
                };
                debugPrint(filter.toString());
                await productDiscountProvider.delete(x.id);
                var productDiscounts = await productDiscountProvider.get(filter: filter);
                this.data = productDiscounts;
                setState(() {});
              },
              child: Text("Delete"),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => ProductDiscountDetailsScreen(productDiscount: x)));
              },
              child: Text("Edit"),
            )
        ],
      ),
    )).cast<Widget>().toList();
    
    return list;
  }

}
