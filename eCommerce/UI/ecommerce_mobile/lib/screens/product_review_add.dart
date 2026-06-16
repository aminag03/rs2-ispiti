import 'dart:convert';
import 'dart:io';

import 'package:ecommerce_mobile/layouts/master_screen.dart';
import 'package:ecommerce_mobile/model/product.dart';
import 'package:ecommerce_mobile/model/user.dart';
import 'package:ecommerce_mobile/model/product_type.dart';
import 'package:ecommerce_mobile/model/product_review.dart';
import 'package:ecommerce_mobile/model/search_result.dart';
import 'package:ecommerce_mobile/model/unit_of_measure.dart';
import 'package:ecommerce_mobile/providers/product_provider.dart';
import 'package:ecommerce_mobile/providers/user_provider.dart';
import 'package:ecommerce_mobile/providers/product_type_provider.dart';
import 'package:ecommerce_mobile/providers/product_review_provider.dart';
import 'package:ecommerce_mobile/providers/unit_of_measure_provider.dart';
import 'package:ecommerce_mobile/screens/product_review_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
// import 'package:file_picker/file_picker.dart';

class ProductReviewAddScreen extends StatefulWidget {
  ProductReview? productReview;
  ProductReviewAddScreen({super.key, this.productReview});

  @override
  State<ProductReviewAddScreen> createState() => _ProductReviewAddScreenState();
}

class _ProductReviewAddScreenState extends State<ProductReviewAddScreen> {
  final formKey = GlobalKey<FormBuilderState>();

  Map<String, dynamic> _initalValue = {};

  late ProductProvider productProvider;
  late ProductReviewProvider productReviewProvider;
  late UserProvider userProvider;


  SearchResult<Product>? products;
  SearchResult<User>? users;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    productReviewProvider = Provider.of<ProductReviewProvider>(context, listen: false);
    productProvider =
        Provider.of<ProductProvider>(context, listen: false);
    userProvider =
        Provider.of<UserProvider>(context, listen: false);

    _initalValue = { //TODO: change attributes
      "productId": widget.productReview?.productId,
      "userId": widget.productReview?.userId,
      "comment": widget.productReview?.comment,
      "rating": widget.productReview?.rating,
    };
    print("widget.product_review");
    print(_initalValue);

    initFormData();
  }

  initFormData() async {
  print('fetching products...');
  products = await productProvider.get();
  print('products done, fetching users...');
  users = await userProvider.getAll();
  print('all done');
  setState(() => isLoading = false);

  }

  @override
  Widget build(BuildContext context) {
    return MasterScreen(
      title: "Product Review Details",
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

          try{
          if (widget.productReview == null) {
            widget.productReview = await productReviewProvider.insert(request);
          } else {
            widget.productReview = await productReviewProvider.update(widget.productReview!.id, request);
          }
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => ProductReviewList()));
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(e.toString()),
                backgroundColor: Colors.red,
              ),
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
                    validator: (value) => value == null ? "Odaberite proizvod" : null,
                    items: products?.items
                            ?.map((e) => DropdownMenuItem(
                                value: e.id, child: Text(e.name)))
                            .toList() ??
                        [],
                  )),
                  Expanded(
                      child: FormBuilderDropdown(
                    name: "userId",
                    decoration: InputDecoration(labelText: "User"),
                    validator: (value) => value == null ? "Odaberite korisnika" : null,
                    items: users?.items
                            ?.map((e) => DropdownMenuItem(
                                value: e.id, child: Text(e.username)))
                            .toList() ??
                        [],
                  ))
                ],
              ),
              FormBuilderTextField(
                name: "comment",
                decoration: InputDecoration(labelText: "Comment"),
                validator: (value) => (value == null || value.isEmpty) ? "Unesite komentar" : null,
              ),
              FormBuilderDropdown<int>(
                name: "rating",
                decoration: InputDecoration(labelText: "Rating"),
                validator: (value) => value == null ? "Odaberite ocjenu" : null,
                items: [1, 2, 3, 4, 5]
                    .map((e) => DropdownMenuItem(value: e, child: Text(e.toString())))
                    .toList(),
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
