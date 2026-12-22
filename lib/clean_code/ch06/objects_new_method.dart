/// Objects: every payment method hides its own numbers and answers for itself.
abstract interface class Payment {
  double fee(double amount);
  String get label;
  int get refundDays;
}

class Cash implements Payment {
  const Cash([this._collectionFee = 15]);
  final double _collectionFee;
  @override
  double fee(double amount) => _collectionFee;
  @override
  String get label => 'الدفع عند الاستلام';
  @override
  int get refundDays => 0;
}

class Card implements Payment {
  const Card([this._percent = 2.5]);
  final double _percent;
  @override
  double fee(double amount) => amount * _percent / 100;
  @override
  String get label => 'بطاقة بنكية';
  @override
  int get refundDays => 14;
}

class Wallet implements Payment {
  const Wallet([this._percent = 1]);
  final double _percent;
  @override
  double fee(double amount) => amount * _percent / 100;
  @override
  String get label => 'محفظة موبايل';
  @override
  int get refundDays => 1;
}

class Installments implements Payment {
  const Installments([this._percent = 6]);
  final double _percent;
  @override
  double fee(double amount) => amount * _percent / 100;
  @override
  String get label => 'تقسيط';
  @override
  int get refundDays => 14;
}
