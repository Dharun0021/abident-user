import './models/booking.dart';

final List<Treatment> sampleTreatments = [
  Treatment(
    id: '1',
    name: 'Routine Cleaning',
    price: 95.00,
    description: 'Professional cleaning and checkup',
    icon: '🪥',
  ),
  Treatment(
    id: '2',
    name: 'Teeth Whitening',
    price: 200.00,
    description: 'Laser-whitened teeth',
    icon: '✨',
  ),
  Treatment(
    id: '3',
    name: 'Oral Consultation',
    price: 75.00,
    description: 'Expert consultation for diagnose',
    icon: '👨‍⚕️',
  ),
  Treatment(
    id: '4',
    name: 'Breath Freshening',
    price: 150.00,
    description: 'Complete teeth cleaning/oral',
    icon: '💨',
  ),
];

final List<String> availableTimes = [
  '09:00 AM',
  '10:30 AM',
  '11:10 AM',
  '02:00 PM',
  '03:30 PM',
  '04:45 PM',
];

final List<String> visitReasons = [
  'General Checkup',
  'Pain/Discomfort',
  'Cosmetic Inquiry',
  'Second Opinion',
  'Follow-up',
];
