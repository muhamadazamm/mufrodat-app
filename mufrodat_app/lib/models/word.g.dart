// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'word.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Word _$WordFromJson(Map<String, dynamic> json) => Word(
  key: json['key'] as String,
  arab: json['arab'] as String,
  indo: json['indo'] as String,
  eng: json['eng'] as String,
  category: json['category'] as String,
  image: json['image'] as String?,
);

Map<String, dynamic> _$WordToJson(Word instance) => <String, dynamic>{
  'key': instance.key,
  'arab': instance.arab,
  'indo': instance.indo,
  'eng': instance.eng,
  'category': instance.category,
  'image': instance.image,
};
