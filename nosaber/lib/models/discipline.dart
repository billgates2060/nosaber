import 'package:hive/hive.dart';

part 'discipline.g.dart';

@HiveType(typeId: 5)
class Discipline extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String displayName;

  @HiveField(3)
  String? description;

  @HiveField(4)
  String color;

  @HiveField(5)
  String icon;

  @HiveField(6)
  int contentCount;

  @HiveField(7)
  bool isActive;

  Discipline({
    required this.id,
    required this.name,
    required this.displayName,
    this.description,
    required this.color,
    required this.icon,
    this.contentCount = 0,
    this.isActive = true,
  });

  factory Discipline.create({
    required String name,
    required String displayName,
    String? description,
    required String color,
    required String icon,
  }) {
    return Discipline(
      id: name.toLowerCase().replaceAll(' ', '_'),
      name: name,
      displayName: displayName,
      description: description,
      color: color,
      icon: icon,
    );
  }

  Discipline copyWith({
    String? id,
    String? name,
    String? displayName,
    String? description,
    String? color,
    String? icon,
    int? contentCount,
    bool? isActive,
  }) {
    return Discipline(
      id: id ?? this.id,
      name: name ?? this.name,
      displayName: displayName ?? this.displayName,
      description: description ?? this.description,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      contentCount: contentCount ?? this.contentCount,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'displayName': displayName,
      'description': description,
      'color': color,
      'icon': icon,
      'contentCount': contentCount,
      'isActive': isActive,
    };
  }

  factory Discipline.fromJson(Map<String, dynamic> json) {
    return Discipline(
      id: json['id'],
      name: json['name'],
      displayName: json['displayName'],
      description: json['description'],
      color: json['color'],
      icon: json['icon'],
      contentCount: json['contentCount'] ?? 0,
      isActive: json['isActive'] ?? true,
    );
  }
}

// Disciplinas padrão do sistema
class DefaultDisciplines {
  static List<Discipline> get disciplines => [
    Discipline.create(
      name: 'matematica',
      displayName: 'Matemática',
      description: 'Álgebra, geometria, cálculo e estatística',
      color: '#FF6B6B',
      icon: 'calculate',
    ),
    Discipline.create(
      name: 'portugues',
      displayName: 'Português',
      description: 'Gramática, literatura e redação',
      color: '#4ECDC4',
      icon: 'book',
    ),
    Discipline.create(
      name: 'ciencias',
      displayName: 'Ciências',
      description: 'Física, química e biologia',
      color: '#45B7D1',
      icon: 'science',
    ),
    Discipline.create(
      name: 'historia',
      displayName: 'História',
      description: 'História do Brasil e mundial',
      color: '#96CEB4',
      icon: 'history_edu',
    ),
    Discipline.create(
      name: 'geografia',
      displayName: 'Geografia',
      description: 'Geografia física e humana',
      color: '#FFEAA7',
      icon: 'public',
    ),
    Discipline.create(
      name: 'fisica',
      displayName: 'Física',
      description: 'Mecânica, termodinâmica e eletromagnetismo',
      color: '#DDA0DD',
      icon: 'speed',
    ),
    Discipline.create(
      name: 'quimica',
      displayName: 'Química',
      description: 'Química orgânica e inorgânica',
      color: '#98D8C8',
      icon: 'biotech',
    ),
    Discipline.create(
      name: 'biologia',
      displayName: 'Biologia',
      description: 'Biologia celular, genética e ecologia',
      color: '#F7DC6F',
      icon: 'eco',
    ),
    Discipline.create(
      name: 'ingles',
      displayName: 'Inglês',
      description: 'Gramática e conversação em inglês',
      color: '#BB8FCE',
      icon: 'language',
    ),
    Discipline.create(
      name: 'filosofia',
      displayName: 'Filosofia',
      description: 'Ética, lógica e história da filosofia',
      color: '#85C1E9',
      icon: 'psychology',
    ),
    Discipline.create(
      name: 'sociologia',
      displayName: 'Sociologia',
      description: 'Sociedade, cultura e política',
      color: '#F8C471',
      icon: 'groups',
    ),
    Discipline.create(
      name: 'artes',
      displayName: 'Artes',
      description: 'História da arte e expressão artística',
      color: '#F1948A',
      icon: 'palette',
    ),
    Discipline.create(
      name: 'educacao_fisica',
      displayName: 'Educação Física',
      description: 'Atividades físicas e esportes',
      color: '#82E0AA',
      icon: 'sports',
    ),
    Discipline.create(
      name: 'outros',
      displayName: 'Outros',
      description: 'Outras disciplinas e temas',
      color: '#D5DBDB',
      icon: 'category',
    ),
  ];
}
