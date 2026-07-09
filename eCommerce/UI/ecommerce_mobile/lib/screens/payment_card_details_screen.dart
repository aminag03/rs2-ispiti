import 'dart:convert';
import 'dart:ui';

import 'package:ecommerce_mobile/layouts/master_screen.dart';
import 'package:ecommerce_mobile/models/payment_card.dart';
import 'package:ecommerce_mobile/models/product.dart';
import 'package:ecommerce_mobile/models/search_result.dart';
import 'package:ecommerce_mobile/models/user.dart';
import 'package:ecommerce_mobile/providers/auth_provider.dart';
import 'package:ecommerce_mobile/providers/payment_card_provider.dart';
import 'package:ecommerce_mobile/providers/product_provider.dart';
import 'package:ecommerce_mobile/providers/user_provider.dart';
import 'package:ecommerce_mobile/utils/utils_widgets.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:provider/provider.dart';

import '../models/asset.dart';

class PaymentCardDetailsScreen extends StatefulWidget {
  final PaymentCard? paymentCard;

  const PaymentCardDetailsScreen({super.key, this.paymentCard});

  @override
  State<PaymentCardDetailsScreen> createState() => _PaymentCardDetailsScreenState();
}

class _PaymentCardDetailsScreenState extends State<PaymentCardDetailsScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  Map<String, dynamic> _initalValue = {};

  late PaymentCardProvider _paymentCardProvider;
  bool isLoading = true;
  late UserProvider _userProvider;
  late User user;

  SearchResult<Asset>? assetsResult;

  List<Asset> newAssets = [];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    _initalValue = {
      'cardNumber': widget.paymentCard?.cardNumber,
      'cvc': widget.paymentCard?.cvc.toString(),
      'startAmount': widget.paymentCard?.startAmount.toString(),
      'validUntil': widget.paymentCard?.validUntil,
    };

    _paymentCardProvider = context.read<PaymentCardProvider>();
    _userProvider = context.read<UserProvider>();

    initForm();
  }

  Future initForm() async {
    try {

      //var assets = SearchResult<Asset>();

      if (widget.paymentCard != null) {
        /*assets = await _assetProvider.get(
          filter: {'productId': widget.product!.id},
        );*/
      }

      var result = await _userProvider.getById(
        int.tryParse(AuthProvider.accessTokenDecoded?['Id'] ?? '0') ?? 0,
      );

      setState(() {
        user = result;
        /*if (widget.product != null) {
          assetsResult = assets;
        }*/

        isLoading = false;
      });
    } on Exception catch (e) {
      alertBox(context, "Error", e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return MasterScreen(
      title: widget.paymentCard == null ? "New Card" : "Update Card",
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
              if (widget.paymentCard != null) {
                Map<String, dynamic> request = Map.of(
                  _formKey.currentState!.value,
                );

                request['id'] = widget.paymentCard?.id;

                var startAmount = double.parse(_formKey.currentState!.value['startAmount']);

                request['startAmount'] = startAmount;

                var cvc = int.parse(_formKey.currentState!.value['cvc']);

                request['cvc'] = cvc;

                var validUntil = (_formKey.currentState!.value['validUntil'] as DateTime).toIso8601String();

                request['validUntil'] = validUntil;
                request['userId'] = user.id;
                
                print(request);


                await _paymentCardProvider.update(widget.paymentCard!.id!, request);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("PAyment Card successfully modified")),
                );

                Navigator.pop(context, 'reload');
              } else {
                Map<String, dynamic> request = Map.of(
                  _formKey.currentState!.value,
                );

                var startAmount = double.parse(_formKey.currentState!.value['startAmount']);

                request['startAmount'] = startAmount;

                var cvc = int.parse(_formKey.currentState!.value['cvc']);

                request['cvc'] = cvc;

                var validUntil = (_formKey.currentState!.value['validUntil'] as DateTime).toIso8601String();

                request['validUntil'] = validUntil;
                request['userId'] = user.id;

                await _paymentCardProvider.insert(request);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("PAyment Card successfully added")),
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
                child: FormBuilderTextField(
                  name: 'cardNumber',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return mField;
                    } else {
                      return null;
                    }
                  },
                  decoration: InputDecoration(label: Text("Card Number")),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: FormBuilderTextField(
                  name: 'startAmount',
                  validator: (value) {
                    if (value == null) {
                      return mField;
                    } else if (double.tryParse(value) == null) {
                      return numericField;
                    } else {
                      return null;
                    }
                  },
                  decoration: InputDecoration(label: Text("Start Amount")),
                ),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: FormBuilderTextField(
                  name: 'cvc',
                  validator: (value) {
                    if (value == null) {
                      return mField;
                    } else if (int.tryParse(value) == null) {
                      return numericField;
                    } else {
                      return null;
                    }
                  },
                  decoration: InputDecoration(label: Text("CVC")),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: FormBuilderDateTimePicker(
                  name: 'validUntil',
                  validator: (value) {
                    if (value == null) {
                      return mField;
                    } else {
                      return null;
                    }
                  },
                  decoration: InputDecoration(label: Text("Valid Until")),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
