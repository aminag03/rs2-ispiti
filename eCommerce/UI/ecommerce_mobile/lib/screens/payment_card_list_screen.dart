import 'package:ecommerce_mobile/layouts/master_screen.dart';
import 'package:ecommerce_mobile/models/payment_card.dart';
import 'package:ecommerce_mobile/models/product.dart';
import 'package:ecommerce_mobile/models/search_result.dart';
import 'package:ecommerce_mobile/models/user.dart';
import 'package:ecommerce_mobile/providers/auth_provider.dart';
import 'package:ecommerce_mobile/providers/payment_card_provider.dart';
import 'package:ecommerce_mobile/providers/product_provider.dart';
import 'package:ecommerce_mobile/providers/user_provider.dart';
import 'package:ecommerce_mobile/screens/payment_card_details_screen.dart';
import 'package:ecommerce_mobile/screens/product_details_screen.dart';
import 'package:ecommerce_mobile/utils/utils_widgets.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PaymentCardList extends StatefulWidget {
  const PaymentCardList({super.key});

  @override
  State<PaymentCardList> createState() => _PaymentCardListState();
}

class _PaymentCardListState extends State<PaymentCardList> {
  late PaymentCardProvider _paymentCardProvider;
  SearchResult<PaymentCard>? result;
  bool isLoading = true;
  late UserProvider _userProvider;
  late User? user;

  TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    _paymentCardProvider = context.read<PaymentCardProvider>();
    _userProvider = context.read<UserProvider>();

    initData();
  }

  Future<void> initData() async {
    try {
      var result = await _userProvider.getById(
        int.tryParse(AuthProvider.accessTokenDecoded?['Id'] ?? '0') ?? 0,
      );

      setState(() {
        user = result;
        isLoading = false;
      });

      initTable();
    } on Exception catch (e) {
      alertBox(context, 'Error', e.toString());
    }
  }

  Future<void> initTable() async {
    try {
      var data = await _paymentCardProvider.get(filter: {'userId': user!.id});
      debugPrint(user!.id.toString());

      setState(() {
        result = data;
        isLoading = false;
      });
    } on Exception catch (e) {
      alertBox(context, 'Error', e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return MasterScreen(
      title: "Payment Card List",
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildSearch(),
            isLoading ? CircularProgressIndicator() : _buildTable()
          ],
        ),
      ),
    );
  }

  Expanded _buildTable() {
    return Expanded(
          child: SizedBox(
            width: double.infinity,
            child: SingleChildScrollView(
              child: DataTable(
                columns: [
                  DataColumn(label: Text("Card Number")),
                  DataColumn(label: Text("CVC")),
                  DataColumn(label: Text("Start Amount")),
                  DataColumn(label: Text("Valid Until")),
                  DataColumn(label: Text("Delete")),
                ],
                  rows: result?.items
                  ?.map(
                    (e) => DataRow(
                      onSelectChanged: (value) async {
                        var refresh = await Navigator.of(context)
                                .push(MaterialPageRoute(
                              builder: (context) => PaymentCardDetailsScreen(paymentCard: e),
                            ));
                        
                        if (refresh == "reload") {
                          initTable();
                        }
                      },
                      cells: [
                      DataCell(Text(e.cardNumber)),
                      DataCell(Text(e.cvc.toString())),
                      DataCell(Text(e.startAmount.toString())),
                      DataCell(Text(e.validUntil.toString())),
                      DataCell(
                        IconButton(
                          icon: Icon(Icons.delete),
                          onPressed: () async {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text("Delete"),
                                content: Text("Are you sure you want to delete this product?"),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                    child: Text("Cancel"),
                                  ),
                                  ElevatedButton(
                                    onPressed: () async {
                                      try {
                                        await _paymentCardProvider.remove(e.id!);

                                         ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  "Payment Card deleted successfully",
                                                ),
                                              ),
                                            );
                                            
                                            Navigator.pop(context);

                                            setState(() {
                                              initTable();
                                            });
                                      } on Exception catch (e) {
                                        alertBoxMoveBack(context, "Error", e.toString());
                                      }
                                    },
                                    child: Text("Yes"),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ]),
                  )
                  .toList() ?? List.empty(),
            ),
            ),
          ));
  }

  Padding _buildSearch() {
    return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    controller: _nameController,
                    decoration: InputDecoration(label: Text("Name")),
                  ),
                ),
              ),
              ElevatedButton(onPressed: () async{
                   try {
                        var data = await _paymentCardProvider.get(filter: {"name": _nameController.text});

                        setState(() {
                          result = data;
                          isLoading = false;
                        });
                      } on Exception catch (e) {
                        alertBox(context, 'Error', e.toString());
                      }
              }, child: Text("Search")),
              SizedBox(
                width: 10,
              ),
              ElevatedButton(onPressed: () async {
                var refresh = await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const PaymentCardDetailsScreen(
                      paymentCard: null,
                    )
                  )
                );

                if( refresh == "reload"){
                  initTable();
                }
              }, child: Text("New")),
            ],
          ),
        );
  }
}
