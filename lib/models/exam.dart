class Exam {
  final String id;
  final String title;
  final String description;
  final String category;
  final int duration;
  final int totalQuestions;
  final String difficulty;
  final String imageUrl;

  Exam({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.duration,
    required this.totalQuestions,
    required this.difficulty,
    required this.imageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'duration': duration,
      'totalQuestions': totalQuestions,
      'difficulty': difficulty,
      'imageUrl': imageUrl,
    };
  }

  factory Exam.fromMap(Map<String, dynamic> map) {
    return Exam(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      category: map['category'],
      duration: map['duration'],
      totalQuestions: map['totalQuestions'],
      difficulty: map['difficulty'],
      imageUrl: map['imageUrl'],
    );
  }
}
