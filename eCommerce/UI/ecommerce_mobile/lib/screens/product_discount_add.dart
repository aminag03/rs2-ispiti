import 'dart:convert';
import 'dart:io';

import 'package:ecommerce_mobile/model/product.dart';
import 'package:ecommerce_mobile/layouts/master_screen.dart';
import 'package:ecommerce_mobile/model/product_type.dart';
import 'package:ecommerce_mobile/model/product_discount.dart';
import 'package:ecommerce_mobile/model/search_result.dart';
import 'package:ecommerce_mobile/model/unit_of_measure.dart';
import 'package:ecommerce_mobile/providers/product_provider.dart';
import 'package:ecommerce_mobile/providers/product_type_provider.dart';
import 'package:ecommerce_mobile/providers/product_discount_provider.dart';
import 'package:ecommerce_mobile/providers/unit_of_measure_provider.dart';
import 'package:ecommerce_mobile/screens/product_discount_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
// import 'package:file_picker/file_picker.dart';

class ProductDiscountDetailsScreen extends StatefulWidget {
  ProductDiscount? productDiscount;
  ProductDiscountDetailsScreen({super.key, this.productDiscount});

  @override
  State<ProductDiscountDetailsScreen> createState() => _ProductDiscountDetailsScreenState();
}

class _ProductDiscountDetailsScreenState extends State<ProductDiscountDetailsScreen> {
  final formKey = GlobalKey<FormBuilderState>();

  Map<String, dynamic> _initalValue = {};

  late ProductDiscountProvider productDiscountProvider;
  late UnitOfMeasureProvider unitOfMeasureProvider;
  late ProductProvider productProvider;

  SearchResult<UnitOfMeasure>? unitOfMeasures;
  SearchResult<Product>? products;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    productDiscountProvider = Provider.of<ProductDiscountProvider>(context, listen: false);
    unitOfMeasureProvider =
        Provider.of<UnitOfMeasureProvider>(context, listen: false);
    productProvider =
        Provider.of<ProductProvider>(context, listen: false);

    _initalValue = {
      "productId": widget.productDiscount?.productId,
      "discount": widget.productDiscount?.discount?.toString(),
      "validFrom": widget.productDiscount?.validFrom,
      "validUntil": widget.productDiscount?.validUntil
    };
    print("widget.productDiscount");
    print(_initalValue);

    initFormData();
  }

  initFormData() async {
    unitOfMeasures = await unitOfMeasureProvider.get();
    products = await productProvider.get();

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MasterScreen(
      title: "Product Discount Details",
      child: Column(children: [
        _buildForm(),
        _buildSaveButton()
      ],),
    );
  }

  Widget _buildSaveButton() {
    return ElevatedButton(
      onPressed: () async {
        formKey.currentState?.saveAndValidate();
        if (formKey.currentState?.validate() ?? false) {
          print(formKey.currentState?.value.toString());
          var request = Map.from(formKey.currentState?.value ?? {});
          if (request['validFrom'] is DateTime) {
            request['validFrom'] = (request['validFrom'] as DateTime).toIso8601String();
          }
          if (request['validUntil'] is DateTime) {
            request['validUntil'] = (request['validUntil'] as DateTime).toIso8601String();
          }
          try {
            if (widget.productDiscount == null) {
              widget.productDiscount = await productDiscountProvider.insert(request);
            } else {
              widget.productDiscount = await productDiscountProvider.update(widget.productDiscount!.id, request);
            }
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => ProductDiscountList()));
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(e.toString()),
                backgroundColor: Colors.red
              )
            );
          }
        }
      },
      child: Text("Save"),
    );
  }
  
  File? _image;
  String? _base64Image;

  Widget _buildForm() {
    if (isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    return FormBuilder(
        key: formKey,
        initialValue: _initalValue,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                      child: FormBuilderDropdown(
                    name: "productId",
                    decoration: InputDecoration(labelText: "Product"),
                    validator: (value) => value == null ? "Product is required" : null,
                    items: products?.items
                            ?.map((e) => DropdownMenuItem(
                                value: e.id, child: Text(e.name)))
                            .toList() ??
                        [],
                  ))
                ],
              ),
              FormBuilderTextField(
                name: "discount",
                decoration: InputDecoration(labelText: "Discount"),
                validator: (value) => value == null ? "Discount is required" : null
              ),
              FormBuilderDateTimePicker(
                name: "validFrom",
                decoration: InputDecoration(labelText: "Valid From"),
                validator: (value) => value == null ? "Valid From is required" : null
              ),
              FormBuilderDateTimePicker(
                name: "validUntil",
                decoration: InputDecoration(labelText: "Valid Until"),
                validator: (value) => value == null ? "Valid To is required" : null
              ),
              // Row(
              //   children: [
              //     Expanded(
              //         child: FormBuilderField(
              //             name: "image",
              //             builder: (FormFieldState<dynamic> field) {
              //               return TextButton(
              //                 onPressed: () async {
              //                   FilePickerResult? result =
              //                       await FilePicker.platform.pickFiles();
              //                   if (result != null) {
              //                     _image = File(result.files.single.path!);
              //                     _base64Image = base64Encode(_image!.readAsBytesSync());
              //                   }
              //                 },
              //                 child: Text("Upload Image"),
              //               );
              //             }))
              //   ],
              // )
            ],
          ),
        ));
  }
}
