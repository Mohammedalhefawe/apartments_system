class Apartment {
  final int id;
  final int number;
  final String location;
  final int price;
  final String description;
  final int rooms;
  final int bathrooms;
  final int area;
  final List<String> images;
  final bool isAvailable;
  final bool isFavorite;

  Apartment({
    required this.id,
    required this.number,
    required this.location,
    required this.price,
    required this.description,
    required this.rooms,
    required this.bathrooms,
    required this.area,
    required this.images,
    this.isAvailable = false,
    this.isFavorite = false,
  });

  factory Apartment.fromJson(Map<String, dynamic> json) {
    var imageList = json['images'] as List<dynamic>? ?? [];
    List<String> images = imageList.map((i) => i.toString()).toList();

    return Apartment(
      id: json['id'],
      number: json['number'],
      location: json['location'],
      price: json['price'],
      description: json['description'] ?? '',
      rooms: json['rooms'],
      bathrooms: json['bathrooms'],
      area: json['area'],
      images: images,
      isAvailable: json['is_available'] == 1,
    );
  }

  Apartment copyWith({
    int? id,
    int? number,
    String? location,
    int? price,
    String? description,
    int? rooms,
    int? bathrooms,
    int? area,
    List<String>? images,
    bool? isAvailable,
    bool? isFavorite,
  }) {
    return Apartment(
      id: id ?? this.id,
      number: number ?? this.number,
      location: location ?? this.location,
      price: price ?? this.price,
      description: description ?? this.description,
      rooms: rooms ?? this.rooms,
      bathrooms: bathrooms ?? this.bathrooms,
      area: area ?? this.area,
      images: images ?? this.images,
      isAvailable: isAvailable ?? this.isAvailable,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
