class Flight {
  final String airline;
  final String logo;
  final String departureTime;
  final String arrivalTime;
  final String duration;
  final String price;
  final String from;
  final String fromCity;
  final String to;
  final String toCity;
  final String date;
  final String seatClass;
  final String flightNumber;

  Flight({
    required this.airline,
    required this.logo,
    required this.departureTime,
    required this.arrivalTime,
    required this.duration,
    required this.price,
    required this.from,
    required this.fromCity,
    required this.to,
    required this.toCity,
    required this.date,
    required this.seatClass,
    required this.flightNumber,
  });
}

final List<Flight> dummyFlights = [
  Flight(
    airline: "Emirates",
    logo: "https://upload.wikimedia.org/wikipedia/commons/d/d0/Emirates_logo.svg",
    departureTime: "10:30 AM",
    arrivalTime: "02:45 PM",
    duration: "4h 15m",
    price: "\$450",
    from: "DXB",
    fromCity: "Dubai",
    to: "LHR",
    toCity: "Lahore",
    date: "25 Oct 2023",
    seatClass: "Economy",
    flightNumber: "EK-201",
  ),
  Flight(
    airline: "Qatar Airways",
    logo: "https://upload.wikimedia.org/wikipedia/en/9/9b/Qatar_Airways_Logo.svg",
    departureTime: "08:00 PM",
    arrivalTime: "11:30 PM",
    duration: "3h 30m",
    price: "\$380",
    from: "DOH",
    fromCity: "Doha",
    to: "IST",
    toCity: "Islamabad",
    date: "26 Oct 2023",
    seatClass: "Business",
    flightNumber: "QR-104",
  ),
  Flight(
    airline: "American Airlines",
    logo: "https://upload.wikimedia.org/wikipedia/commons/0/00/Turkish_Airlines_logo_2019.svg",
    departureTime: "05:15 AM",
    arrivalTime: "09:00 AM",
    duration: "3h 45m",
    price: "\$320",
    from: "IST",
    fromCity: "Islamabad",
    to: "NYK",
    toCity: "New York",
    date: "27 Oct 2023",
    seatClass: "Economy",
    flightNumber: "TK-001",
  ),
];
