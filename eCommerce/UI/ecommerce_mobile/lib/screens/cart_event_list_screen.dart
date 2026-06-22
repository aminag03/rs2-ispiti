import 'package:ecommerce_mobile/layouts/master_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user.dart';
import '../models/cart_event.dart';
import '../models/search_result.dart';
import '../providers/user_provider.dart';
import '../providers/cart_event_provider.dart';
import '../utils/utils_widgets.dart';

class CartEventList extends StatefulWidget {
  const CartEventList({super.key});

  @override
  State<CartEventList> createState() => _CartEventListState();
}

class _CartEventListState extends State<CartEventList> {
  late CartEventProvider _cartEventProvider;
  late UserProvider _userProvider;
  SearchResult<CartEvent>? result;
  bool isLoading = true;
  List<User> _users = [];

  int? selectedUserId;
  int? selectedEventType;

  final Map<int, String> eventTypes = {
    0: "Dodavanje proizvoda",
    1: "Uklanjanje Proizvoda",
    2: "Promjena Kolicine",
    3: "Ciscenje Korpe",
    4: "Checkout",
  };

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    _cartEventProvider = context.read<CartEventProvider>();
    _userProvider = context.read<UserProvider>();

    initTable();
    loadUsers();
  }

  Future<void> initTable() async {
    try {
      var data = await _cartEventProvider.get(filter: {'eventType': selectedEventType, 'userId': selectedUserId});

      setState(() {
        result = data;
        isLoading = false;
      });
    } on Exception catch (e) {
      alertBox(context, 'Error', e.toString());
    }
  }

  Future<void> loadUsers() async {
    try {
      var data = await _userProvider.get();

      setState(() {
        _users = data.items ?? [];
      });
    } on Exception catch (e) {
      alertBox(context, 'Error', e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return MasterScreen(
      title: "Cart Event List",
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildSearch(),
            isLoading ? CircularProgressIndicator() : _buildTable()],
        ),
      ),
    );
  }

  Padding _buildSearch() {
    return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField(
                  initialValue: selectedEventType,
                  hint: const Text('Select Event Type'),
                  items: eventTypes.entries.map((entry) {
                    return DropdownMenuItem<int>(
                      value: entry.key,
                      child: entry.key == 0
                          ? Text(entry.value)
                          : Text('${entry.key} - ${entry.value}'),
                    );
                  }).toList(),
                  onChanged:(value) {
                    
                    if(value == 0){
                      value = null;
                    }

                    setState(() {
                      selectedEventType = value;
                    });
                  },
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField(
                  initialValue: selectedUserId,
                  hint: const Text('Select User'),
                  items: _users.map((u) {
                    return DropdownMenuItem<int>(
                      value: u.id,
                      child: Text('${u.firstName} ${u.lastName}'),
                    );
                  }).toList(),
                  onChanged:(value) {
                    
                    if(value == 0){
                      value = null;
                    }

                    setState(() {
                      selectedUserId = value;
                    });
                  },
                ),
              ),
              SizedBox(width: 10),
              ElevatedButton(onPressed: () async{
                 initTable();
              }, child: Text("Search")),
              SizedBox(
                width: 10,
              ),
            ],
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
              DataColumn(label: Text("User")),
              DataColumn(label: Text("Product")),
              DataColumn(label: Text("Event Type")),
              DataColumn(label: Text("Created At")),
            ],
            rows:
                result?.items
                    ?.map(
                      (e) => DataRow(
                        cells: [
                          DataCell(Text(e.userName)),
                          DataCell(Text(e.productName == null ? '/' : e.productName!)),
                          DataCell(Text(e.eventType.toString())),
                          DataCell(Text("${e.createdAt?.year}-${e.createdAt?.month}-${e.createdAt?.day}")),
                        ],
                      ),
                    )
                    .toList() ??
                List.empty(),
          ),
        ),
      ),
    );
  }
}
