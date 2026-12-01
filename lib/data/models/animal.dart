enum Species { dog, cat }

Species speciesFromString(String? value) {
  return value == 'cat' ? Species.cat : Species.dog;
}

String speciesToString(Species species) {
  return species == Species.cat ? 'cat' : 'dog';
}

class Animal {
  final String id;
  final String name;
  final String breed;
  final String age;
  final String city;
  final Species species;
  final String healthBadge;
  final String imageUrl;
  final String description;
  final String protetorId;
  final String protetorName;

  const Animal({
    required this.id,
    required this.name,
    required this.breed,
    required this.age,
    required this.city,
    required this.species,
    required this.healthBadge,
    required this.imageUrl,
    required this.description,
    required this.protetorId,
    required this.protetorName,
  });

  factory Animal.fromMap(String id, Map<String, dynamic> map) {
    return Animal(
      id: id,
      name: map['name'] as String? ?? '',
      breed: map['breed'] as String? ?? '',
      age: map['age'] as String? ?? '',
      city: map['city'] as String? ?? '',
      species: speciesFromString(map['species'] as String?),
      healthBadge: map['healthBadge'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
      description: map['description'] as String? ?? '',
      protetorId: map['protetorId'] as String? ?? '',
      protetorName: map['protetorName'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'breed': breed,
      'age': age,
      'city': city,
      'species': speciesToString(species),
      'healthBadge': healthBadge,
      'imageUrl': imageUrl,
      'description': description,
      'protetorId': protetorId,
      'protetorName': protetorName,
    };
  }

  Animal copyWith({
    String? name,
    String? breed,
    String? age,
    String? city,
    Species? species,
    String? healthBadge,
    String? imageUrl,
    String? description,
  }) {
    return Animal(
      id: id,
      name: name ?? this.name,
      breed: breed ?? this.breed,
      age: age ?? this.age,
      city: city ?? this.city,
      species: species ?? this.species,
      healthBadge: healthBadge ?? this.healthBadge,
      imageUrl: imageUrl ?? this.imageUrl,
      description: description ?? this.description,
      protetorId: protetorId,
      protetorName: protetorName,
    );
  }
}
