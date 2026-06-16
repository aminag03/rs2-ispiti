import 'package:ecommerce_mobile/layouts/master_screen.dart';
import 'package:ecommerce_mobile/model/cart_provider.dart';
import 'package:ecommerce_mobile/model/product.dart';
import 'package:ecommerce_mobile/model/product_review.dart';
import 'package:ecommerce_mobile/model/search_result.dart';
import 'package:ecommerce_mobile/model/review_search_result.dart';
import 'package:ecommerce_mobile/providers/utils.dart';
import 'package:ecommerce_mobile/screens/product_review_add.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ecommerce_mobile/providers/product_provider.dart';
import 'package:ecommerce_mobile/providers/product_review_provider.dart';


class ProductReviewList extends StatefulWidget {
  const ProductReviewList({super.key});

  @override
  State<ProductReviewList> createState() => _ProductReviewListState();
}

class _ProductReviewListState extends State<ProductReviewList> {
  late ProductReviewProvider productReviewProvider;
  late CartProvider cartProvider;

  TextEditingController searchController = TextEditingController();

  ReviewSearchResult<ProductReview>? data;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  
  }

  @override
  void initState() {
    super.initState();
    productReviewProvider = context.read<ProductReviewProvider>();
    cartProvider = context.read<CartProvider>();

    searchController.addListener(() {
      loadData();
    });
    
    loadData();
  }

  void loadData() async {
    var productReviews = await productReviewProvider.getReviews(filter: {
      "fts": searchController.text,
    });
    this.data = productReviews;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return MasterScreen(
      title: "Product Review List",
      child: Center(
        child: Column(
          children: [
            _buildSearch(),
            _buildResultView(),
            Text("Prosječna ocjena: ${data?.averageRating}")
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
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => ProductReviewAddScreen()));
              },
              child: Text("Dodaj recenziju"),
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
                  childAspectRatio: 2 / 2,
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
      return [Text("Loading...")];
    }

    List<Widget> list = data!.items!.map((x) => Container(
      child: Column(
        children: [
          Container(
            height: 100,
            width: 100,
            child: x.assets.firstOrNull == null ? Placeholder() : imageFromString(x.assets.first.base64Content),
          ),
          ElevatedButton(
              onPressed: () async {
                var filter = {
                  "fts": searchController.text,
                };
                await productReviewProvider.delete(x.id);
                var productReviews = await productReviewProvider.getReviews(filter: filter);
                this.data = productReviews;
                setState(() {});
              },
              child: Text("Delete"),
          ),
          ElevatedButton(
              onPressed: () async {
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => ProductReviewAddScreen(productReview: x)));
              },
              child: Text("Edit"),
          ),
          Text(x.productName),
          Text(formatNumber(x.productPrice)),
          Text("Korisnik: ${x.userName}"),
          Text("Ocjena: ${x.rating}"),
          Text("Komentar: ${x.comment}"),
          Text("Datum: ${x.createdAt}"),
          /*IconButton(onPressed: () {
              cartProvider?.addToCart(x);
          }, icon: Icon(Icons.shopping_cart))*/
        ],
      ),
    )).cast<Widget>().toList();
    
    return list;
  }

}
