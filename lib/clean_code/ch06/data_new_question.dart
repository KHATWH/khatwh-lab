/// Data structures: the fields are open, and the logic lives in functions outside.
sealed class Payment {
  const Payment();
}

class Cash extends Payment {
  const Cash({this.collectionFee = 15});
  final double collectionFee;
}

class Card extends Payment {
  const Card({this.percent = 2.5});
  final double percent;
}

class Wallet extends Payment {
  const Wallet({this.percent = 1});
  final double percent;
}

double feeOf(Payment payment, double amount) => switch (payment) {
  Cash(:final collectionFee) => collectionFee,
  Card(:final percent) => amount * percent / 100,
  Wallet(:final percent) => amount * percent / 100,
};

String labelOf(Payment payment) => switch (payment) {
  Cash() => 'الدفع عند الاستلام',
  Card() => 'بطاقة بنكية',
  Wallet() => 'محفظة موبايل',
};

int refundDaysOf(Payment payment) => switch (payment) {
  Cash() => 0,
  Card() => 14,
  Wallet() => 1,
};

bool isPaidNow(Payment payment) => switch (payment) {
  Cash() => false,
  Card() => true,
  Wallet() => true,
};
