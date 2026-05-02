class Treatment {
  final String id;
  final String name;
  final double price;
  final String description;
  final String icon;

  Treatment({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.icon,
  });
}

class BookingData {
  String? selectedTreatmentId;
  bool isFirstVisit = true;
  String? visitReason;
  DateTime? selectedDate;
  String? selectedTime;
  double totalPrice = 0;

  BookingData({
    this.selectedTreatmentId,
    this.isFirstVisit = true,
    this.visitReason,
    this.selectedDate,
    this.selectedTime,
    this.totalPrice = 0,
  });
}
