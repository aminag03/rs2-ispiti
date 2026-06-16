import 'package:ecommerce_mobile/model/product_review.dart';
import 'package:ecommerce_mobile/model/review_search_result.dart';
import 'package:ecommerce_mobile/providers/base_provider.dart';
import 'dart:convert';

import 'package:ecommerce_mobile/model/search_result.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:ecommerce_mobile/providers/auth_provider.dart';
import 'package:http/http.dart';

class ProductReviewProvider extends BaseProvider<ProductReview> {
  static String? _baseUrl = const String.fromEnvironment("baseUrl",
        defaultValue: "https://localhost:7093/api/");

  ProductReviewProvider() : super("productReview");

  @override
  ProductReview fromJson(dynamic json) {
    return ProductReview.fromJson(json);
  }

  Future<ReviewSearchResult<ProductReview>> getReviews({dynamic filter}) async {
    var url = "${_baseUrl}productReview/reviews";

    if (filter != null) {
      var queryString = getQueryString(filter);
      url = "$url?$queryString";
    }

    var uri = Uri.parse(url);
    var headers = createHeaders();

    var response = await http.get(uri, headers: headers);

    if (isValidResponse(response)) {
      var data = jsonDecode(response.body);

      var result = ReviewSearchResult<ProductReview>();

debugPrint("total count: " + result.totalCount.toString());
      result.totalCount = data['totalCount'];
      result.items = List<ProductReview>.from(data["items"].map((e) => fromJson(e)));
      result.averageRating = (data['averageRating'] as num?)?.toDouble() ?? 0.0;
debugPrint("averageRating: ${result.averageRating}"); // now prints real value

      return result;
    } else {
      throw new Exception("Unknown error");
    }
    print("response: ${response.request} ${response.statusCode}, ${response.body}");
  }
} 