import 'dart:convert';
import 'dart:ui';

import 'package:ecommerce_mobile/layouts/master_screen.dart';
import 'package:ecommerce_mobile/models/product.dart';
import 'package:ecommerce_mobile/models/product_discount.dart';
import 'package:ecommerce_mobile/models/search_result.dart';
import 'package:ecommerce_mobile/providers/product_provider.dart';
import 'package:ecommerce_mobile/providers/product_discount_provider.dart';
import 'package:ecommerce_mobile/utils/utils_widgets.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:provider/provider.dart';

class ProductDiscountDetailsScreen extends StatefulWidget {
  final ProductDiscount? productDiscount;

  const ProductDiscountDetailsScreen({super.key, this.productDiscount});

  @override
  State<ProductDiscountDetailsScreen> createState() => _ProductDiscountDetailsScreenState();
}

class _ProductDiscountDetailsScreenState extends State<ProductDiscountDetailsScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  Map<String, dynamic> _initalValue = {};

  late ProductDiscountProvider _productDiscountProvider;
  late ProductProvider _productProvider;

  bool isLoading = true;

  SearchResult<Product>? productsResult;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    _initalValue = { // TODO: change attributes
      'productId': widget.productDiscount?.productId,
      'discount': widget.productDiscount?.discount.toString(),
      'validFrom': widget.productDiscount?.validFrom,
      'validTo': widget.productDiscount?.validTo,
    };

    _productDiscountProvider = context.read<ProductDiscountProvider>();
    _productProvider = context.read<ProductProvider>();

    initForm();
  }

  Future initForm() async {
    try {
      var products = await _productProvider.get(filter: {});

      setState(() {
        productsResult = products;

        isLoading = false;
      });
    } on Exception catch (e) {
      alertBox(context, "Error", e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return MasterScreen(
      title: widget.productDiscount == null ? "New Product Discount" : "Update Product Discount",
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              _buildForm(),
              _saveButton(context),
            ],
          ),
        ),
      ),
    );
  }

  Padding _saveButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: ElevatedButton(
        onPressed: () async {
          _formKey.currentState?.save();

          try {
            if (_formKey.currentState!.validate()) {
              var discount = double.parse(_formKey.currentState!.value['discount']);
              var validFrom = _formKey.currentState!.value['validFrom'];
              var validTo = _formKey.currentState!.value['validTo'];

              if (widget.productDiscount != null) {
                Map<String, dynamic> request = Map.of(
                  _formKey.currentState!.value,
                );

                request['id'] = widget.productDiscount?.id;

                request['discount'] = discount;

                request['validFrom'] = validFrom.toIso8601String();
                request['validTo'] = validTo.toIso8601String();

                print(request);

                await _productDiscountProvider.update(widget.productDiscount!.id!, request);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Product Discount successfully modified")),
                );

                Navigator.pop(context, 'reload');
              } else {
                Map<String, dynamic> request = Map.of(
                  _formKey.currentState!.value,
                );
                request['discount'] = discount;

                var validFrom = _formKey.currentState!.value['validFrom'];
                var validTo = _formKey.currentState!.value['validTo'];

                request['validFrom'] = validFrom.toIso8601String();
                request['validTo'] = validTo.toIso8601String();

                await _productDiscountProvider.insert(request);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Product Discount successfully added")),
                );

                Navigator.pop(context, 'reload');
              }
            }
          } on Exception catch (e) {
            alertBox(context, "Error", e.toString());
          }
        },
        child: Text("Save", style: const TextStyle(fontSize: 15)),
      ),
    );
  }

  Widget _buildForm() {
    if (isLoading) {
      return Center(child: CircularProgressIndicator());
    }
    return FormBuilder(
      key: _formKey,
      initialValue: _initalValue,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: FormBuilderDropdown(
                  name: "productId",
                  decoration: InputDecoration(labelText: "Product"),
                  items:
                      productsResult?.items
                          ?.map(
                            (e) => DropdownMenuItem(
                              value: e.id,
                              child: Text(e.name!),
                            ),
                          )
                          .toList() ??
                      [],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: FormBuilderTextField(
                  name: 'discount',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return mField;
                    } else {
                      return null;
                    }
                  },
                  decoration: InputDecoration(label: Text("Discount")),
                ),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: FormBuilderDateTimePicker(
                  name: 'validFrom',
                  validator: (value) {
                    if (value == null) {
                      return mField;
                    } else {
                      return null;
                    }
                  },
                  decoration: InputDecoration(label: Text("Valid From")),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: FormBuilderDateTimePicker(
                  name: 'validTo',
                  validator: (value) {
                    if (value == null) {
                      return mField;
                    } else {
                      return null;
                    }
                  },
                  decoration: InputDecoration(label: Text("Valid To")),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
