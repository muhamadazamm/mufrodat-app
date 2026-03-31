import 'package:json_annotation/json_annotation.dart';

part 'word.g.dart';

@JsonSerializable()
class Word {
  final String key;
  final String arab;
  final String indo;
  final String eng;
  final String category;
  final String? image; // Optional image path/url

  Word({
    required this.key,
    required this.arab,
    required this.indo,
    required this.eng,
    required this.category,
    this.image,
  });

  factory Word.fromJson(Map<String, dynamic> json) => _$WordFromJson(json);
  Map<String, dynamic> toJson() => _$WordToJson(this);
}
