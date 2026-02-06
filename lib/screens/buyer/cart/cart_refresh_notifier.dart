import 'package:flutter/foundation.dart';

class CartRefreshNotifier extends ChangeNotifier {
  CartRefreshNotifier._();
  static final CartRefreshNotifier instance = CartRefreshNotifier._();

  void refresh() {
    notifyListeners();
  }
}
