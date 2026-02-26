import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:dropdown_search/dropdown_search.dart';

class CurrencyConverterMaterialPage extends StatefulWidget {
  const CurrencyConverterMaterialPage({super.key});
  @override
  State<CurrencyConverterMaterialPage> createState() {
    return _CurrencyConverterMaterialPageState();
  }
}

class _CurrencyConverterMaterialPageState
    extends State<CurrencyConverterMaterialPage> {
  double result = 0;
  String fromCurrency = 'USD'; // Default source currency
  String toCurrency = 'INR'; // Default target currency
  final TextEditingController textEditingController = TextEditingController();

  bool isLoading = true;
  String errorMessage = '';
  Map<String, dynamic> rates = {};
  List<String> availableCurrencies = [];

  @override
  void initState() {
    super.initState();
    fetchRates();
  }

  Future<void> fetchRates() async {
    try {
      // The API base is USD by default, but provides relation between all currencies.
      final response =
          await http.get(Uri.parse('https://open.er-api.com/v6/latest/USD'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          rates = data['rates'];
          availableCurrencies = rates.keys.toList();
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Failed to load exchange rates';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Network error occurred. Please check your connection.';
        isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    textEditingController.dispose();
    super.dispose();
  }

  void calculateResult() {
    if (rates.isEmpty ||
        !rates.containsKey(fromCurrency) ||
        !rates.containsKey(toCurrency)) return;
    setState(() {
      double inputAmount = double.tryParse(textEditingController.text) ?? 0.0;

      // Convert logic: (Input / FromRate) * ToRate
      // Since all rates are relative to USD
      double fromRate = (rates[fromCurrency] as num).toDouble();
      double toRate = (rates[toCurrency] as num).toDouble();

      result = (inputAmount / fromRate) * toRate;
    });
  }

  void swapCurrencies() {
    setState(() {
      String temp = fromCurrency;
      fromCurrency = toCurrency;
      toCurrency = temp;
      calculateResult();
    });
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderSide: const BorderSide(
        color: Color.fromARGB(255, 78, 78, 78),
      ),
      borderRadius: BorderRadius.circular(19),
    );

    final dropdownDecoratorProps = DropDownDecoratorProps(
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color.fromARGB(255, 230, 227, 227),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(19),
          borderSide: BorderSide.none,
        ),
      ),
    );

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 78, 78, 78),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 78, 78, 78),
        elevation: 0,
        title: const Row(
          children: [
            Text(
              'Currency Converter',
              style: TextStyle(
                color: Color.fromARGB(255, 255, 255, 255),
              ),
            ),
            SizedBox(width: 8),
            Icon(
              Icons.attach_money_sharp,
              color: Color.fromARGB(255, 255, 255, 255),
            ),
          ],
        ),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : errorMessage.isNotEmpty
                    ? Text(
                        errorMessage,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red, fontSize: 18),
                      )
                    : SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$toCurrency ${result.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.bold,
                                color: Color.fromARGB(255, 255, 255, 255),
                              ),
                            ),
                            const SizedBox(height: 30),
                            TextField(
                              controller: textEditingController,
                              style: const TextStyle(
                                color: Color.fromARGB(255, 28, 28, 28),
                                fontSize: 24,
                              ),
                              textAlign: TextAlign.center,
                              onChanged: (value) => calculateResult(),
                              decoration: InputDecoration(
                                hintText: 'Enter Amount',
                                hintStyle: const TextStyle(
                                    color: Color.fromARGB(255, 100, 100, 100),
                                    fontSize: 20),
                                filled: true,
                                fillColor:
                                    const Color.fromARGB(255, 230, 227, 227),
                                focusedBorder: border,
                                enabledBorder: border,
                              ),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                            ),
                            const SizedBox(height: 30),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Padding(
                                        padding: EdgeInsets.only(
                                            left: 8.0, bottom: 4.0),
                                        child: Text(
                                          "From",
                                          style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: 16),
                                        ),
                                      ),
                                      DropdownSearch<String>(
                                        items: (filter, loadProps) =>
                                            availableCurrencies,
                                        selectedItem: fromCurrency,
                                        decoratorProps: dropdownDecoratorProps,
                                        popupProps: const PopupProps.menu(
                                          showSearchBox: true,
                                          searchFieldProps: TextFieldProps(
                                            decoration: InputDecoration(
                                              hintText: "Search currency",
                                            ),
                                          ),
                                        ),
                                        onChanged: (String? newValue) {
                                          if (newValue != null) {
                                            setState(() {
                                              fromCurrency = newValue;
                                              calculateResult();
                                            });
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10.0),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white24,
                                      shape: BoxShape.circle,
                                    ),
                                    child: IconButton(
                                      icon: const Icon(Icons.swap_horiz,
                                          color: Colors.white),
                                      onPressed: swapCurrencies,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Padding(
                                        padding: EdgeInsets.only(
                                            left: 8.0, bottom: 4.0),
                                        child: Text(
                                          "To",
                                          style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: 16),
                                        ),
                                      ),
                                      DropdownSearch<String>(
                                        items: (filter, loadProps) =>
                                            availableCurrencies,
                                        selectedItem: toCurrency,
                                        decoratorProps: dropdownDecoratorProps,
                                        popupProps: const PopupProps.menu(
                                          showSearchBox: true,
                                          searchFieldProps: TextFieldProps(
                                            decoration: InputDecoration(
                                              hintText: "Search currency",
                                            ),
                                          ),
                                        ),
                                        onChanged: (String? newValue) {
                                          if (newValue != null) {
                                            setState(() {
                                              toCurrency = newValue;
                                              calculateResult();
                                            });
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
          ),
        ),
      ),
    );
  }
}
