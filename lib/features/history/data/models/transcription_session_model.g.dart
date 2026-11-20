// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transcription_session_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetTranscriptionSessionModelCollection on Isar {
  IsarCollection<TranscriptionSessionModel> get transcriptionSessionModels =>
      this.collection();
}

const TranscriptionSessionModelSchema = CollectionSchema(
  name: r'TranscriptionSessionModel',
  id: -730511398836000707,
  properties: {
    r'cleanedText': PropertySchema(
      id: 0,
      name: r'cleanedText',
      type: IsarType.string,
    ),
    r'createdAt': PropertySchema(
      id: 1,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'durationSeconds': PropertySchema(
      id: 2,
      name: r'durationSeconds',
      type: IsarType.long,
    ),
    r'language': PropertySchema(
      id: 3,
      name: r'language',
      type: IsarType.string,
      enumMap: _TranscriptionSessionModellanguageEnumValueMap,
    ),
    r'lastTransformResult': PropertySchema(
      id: 4,
      name: r'lastTransformResult',
      type: IsarType.string,
    ),
    r'lastTransformType': PropertySchema(
      id: 5,
      name: r'lastTransformType',
      type: IsarType.string,
      enumMap: _TranscriptionSessionModellastTransformTypeEnumValueMap,
    ),
    r'rawText': PropertySchema(id: 6, name: r'rawText', type: IsarType.string),
    r'uid': PropertySchema(id: 7, name: r'uid', type: IsarType.string),
    r'wordCount': PropertySchema(
      id: 8,
      name: r'wordCount',
      type: IsarType.long,
    ),
    r'wpm': PropertySchema(id: 9, name: r'wpm', type: IsarType.double),
  },

  estimateSize: _transcriptionSessionModelEstimateSize,
  serialize: _transcriptionSessionModelSerialize,
  deserialize: _transcriptionSessionModelDeserialize,
  deserializeProp: _transcriptionSessionModelDeserializeProp,
  idName: r'id',
  indexes: {
    r'uid': IndexSchema(
      id: 8193695471701937315,
      name: r'uid',
      unique: true,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'uid',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
    r'createdAt': IndexSchema(
      id: -3433535483987302584,
      name: r'createdAt',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'createdAt',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _transcriptionSessionModelGetId,
  getLinks: _transcriptionSessionModelGetLinks,
  attach: _transcriptionSessionModelAttach,
  version: '3.4.1',
);

int _transcriptionSessionModelEstimateSize(
  TranscriptionSessionModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.cleanedText.length * 3;
  bytesCount += 3 + object.language.name.length * 3;
  {
    final value = object.lastTransformResult;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.lastTransformType;
    if (value != null) {
      bytesCount += 3 + value.name.length * 3;
    }
  }
  bytesCount += 3 + object.rawText.length * 3;
  bytesCount += 3 + object.uid.length * 3;
  return bytesCount;
}

void _transcriptionSessionModelSerialize(
  TranscriptionSessionModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.cleanedText);
  writer.writeDateTime(offsets[1], object.createdAt);
  writer.writeLong(offsets[2], object.durationSeconds);
  writer.writeString(offsets[3], object.language.name);
  writer.writeString(offsets[4], object.lastTransformResult);
  writer.writeString(offsets[5], object.lastTransformType?.name);
  writer.writeString(offsets[6], object.rawText);
  writer.writeString(offsets[7], object.uid);
  writer.writeLong(offsets[8], object.wordCount);
  writer.writeDouble(offsets[9], object.wpm);
}

TranscriptionSessionModel _transcriptionSessionModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = TranscriptionSessionModel();
  object.cleanedText = reader.readString(offsets[0]);
  object.createdAt = reader.readDateTime(offsets[1]);
  object.durationSeconds = reader.readLong(offsets[2]);
  object.id = id;
  object.language =
      _TranscriptionSessionModellanguageValueEnumMap[reader.readStringOrNull(
        offsets[3],
      )] ??
      DictationLanguage.fr;
  object.lastTransformResult = reader.readStringOrNull(offsets[4]);
  object.lastTransformType =
      _TranscriptionSessionModellastTransformTypeValueEnumMap[reader
          .readStringOrNull(offsets[5])];
  object.rawText = reader.readString(offsets[6]);
  object.uid = reader.readString(offsets[7]);
  object.wordCount = reader.readLong(offsets[8]);
  object.wpm = reader.readDouble(offsets[9]);
  return object;
}

P _transcriptionSessionModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readDateTime(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    case 3:
      return (_TranscriptionSessionModellanguageValueEnumMap[reader
                  .readStringOrNull(offset)] ??
              DictationLanguage.fr)
          as P;
    case 4:
      return (reader.readStringOrNull(offset)) as P;
    case 5:
      return (_TranscriptionSessionModellastTransformTypeValueEnumMap[reader
              .readStringOrNull(offset)])
          as P;
    case 6:
      return (reader.readString(offset)) as P;
    case 7:
      return (reader.readString(offset)) as P;
    case 8:
      return (reader.readLong(offset)) as P;
    case 9:
      return (reader.readDouble(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _TranscriptionSessionModellanguageEnumValueMap = {
  r'fr': r'fr',
  r'en': r'en',
};
const _TranscriptionSessionModellanguageValueEnumMap = {
  r'fr': DictationLanguage.fr,
  r'en': DictationLanguage.en,
};
const _TranscriptionSessionModellastTransformTypeEnumValueMap = {
  r'formal': r'formal',
  r'summary': r'summary',
  r'short': r'short',
  r'long': r'long',
  r'bullets': r'bullets',
};
const _TranscriptionSessionModellastTransformTypeValueEnumMap = {
  r'formal': TransformType.formal,
  r'summary': TransformType.summary,
  r'short': TransformType.short,
  r'long': TransformType.long,
  r'bullets': TransformType.bullets,
};

Id _transcriptionSessionModelGetId(TranscriptionSessionModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _transcriptionSessionModelGetLinks(
  TranscriptionSessionModel object,
) {
  return [];
}

void _transcriptionSessionModelAttach(
  IsarCollection<dynamic> col,
  Id id,
  TranscriptionSessionModel object,
) {
  object.id = id;
}

extension TranscriptionSessionModelByIndex
    on IsarCollection<TranscriptionSessionModel> {
  Future<TranscriptionSessionModel?> getByUid(String uid) {
    return getByIndex(r'uid', [uid]);
  }

  TranscriptionSessionModel? getByUidSync(String uid) {
    return getByIndexSync(r'uid', [uid]);
  }

  Future<bool> deleteByUid(String uid) {
    return deleteByIndex(r'uid', [uid]);
  }

  bool deleteByUidSync(String uid) {
    return deleteByIndexSync(r'uid', [uid]);
  }

  Future<List<TranscriptionSessionModel?>> getAllByUid(List<String> uidValues) {
    final values = uidValues.map((e) => [e]).toList();
    return getAllByIndex(r'uid', values);
  }

  List<TranscriptionSessionModel?> getAllByUidSync(List<String> uidValues) {
    final values = uidValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'uid', values);
  }

  Future<int> deleteAllByUid(List<String> uidValues) {
    final values = uidValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'uid', values);
  }

  int deleteAllByUidSync(List<String> uidValues) {
    final values = uidValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'uid', values);
  }

  Future<Id> putByUid(TranscriptionSessionModel object) {
    return putByIndex(r'uid', object);
  }

  Id putByUidSync(TranscriptionSessionModel object, {bool saveLinks = true}) {
    return putByIndexSync(r'uid', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByUid(List<TranscriptionSessionModel> objects) {
    return putAllByIndex(r'uid', objects);
  }

  List<Id> putAllByUidSync(
    List<TranscriptionSessionModel> objects, {
    bool saveLinks = true,
  }) {
    return putAllByIndexSync(r'uid', objects, saveLinks: saveLinks);
  }
}

extension TranscriptionSessionModelQueryWhereSort
    on
        QueryBuilder<
          TranscriptionSessionModel,
          TranscriptionSessionModel,
          QWhere
        > {
  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterWhere
  >
  anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterWhere
  >
  anyCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'createdAt'),
      );
    });
  }
}

extension TranscriptionSessionModelQueryWhere
    on
        QueryBuilder<
          TranscriptionSessionModel,
          TranscriptionSessionModel,
          QWhereClause
        > {
  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterWhereClause
  >
  idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterWhereClause
  >
  idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterWhereClause
  >
  idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterWhereClause
  >
  idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterWhereClause
  >
  idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerId,
          includeLower: includeLower,
          upper: upperId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterWhereClause
  >
  uidEqualTo(String uid) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'uid', value: [uid]),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterWhereClause
  >
  uidNotEqualTo(String uid) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'uid',
                lower: [],
                upper: [uid],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'uid',
                lower: [uid],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'uid',
                lower: [uid],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'uid',
                lower: [],
                upper: [uid],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterWhereClause
  >
  createdAtEqualTo(DateTime createdAt) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'createdAt', value: [createdAt]),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterWhereClause
  >
  createdAtNotEqualTo(DateTime createdAt) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'createdAt',
                lower: [],
                upper: [createdAt],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'createdAt',
                lower: [createdAt],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'createdAt',
                lower: [createdAt],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'createdAt',
                lower: [],
                upper: [createdAt],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterWhereClause
  >
  createdAtGreaterThan(DateTime createdAt, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'createdAt',
          lower: [createdAt],
          includeLower: include,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterWhereClause
  >
  createdAtLessThan(DateTime createdAt, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'createdAt',
          lower: [],
          upper: [createdAt],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterWhereClause
  >
  createdAtBetween(
    DateTime lowerCreatedAt,
    DateTime upperCreatedAt, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'createdAt',
          lower: [lowerCreatedAt],
          includeLower: includeLower,
          upper: [upperCreatedAt],
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension TranscriptionSessionModelQueryFilter
    on
        QueryBuilder<
          TranscriptionSessionModel,
          TranscriptionSessionModel,
          QFilterCondition
        > {
  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  cleanedTextEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'cleanedText',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  cleanedTextGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'cleanedText',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  cleanedTextLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'cleanedText',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  cleanedTextBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'cleanedText',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  cleanedTextStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'cleanedText',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  cleanedTextEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'cleanedText',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  cleanedTextContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'cleanedText',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  cleanedTextMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'cleanedText',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  cleanedTextIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'cleanedText', value: ''),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  cleanedTextIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'cleanedText', value: ''),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  createdAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'createdAt', value: value),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  createdAtGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'createdAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  createdAtLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'createdAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  createdAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'createdAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  durationSecondsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'durationSeconds', value: value),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  durationSecondsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'durationSeconds',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  durationSecondsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'durationSeconds',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  durationSecondsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'durationSeconds',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  idGreaterThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  idLessThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  languageEqualTo(DictationLanguage value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'language',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  languageGreaterThan(
    DictationLanguage value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'language',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  languageLessThan(
    DictationLanguage value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'language',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  languageBetween(
    DictationLanguage lower,
    DictationLanguage upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'language',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  languageStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'language',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  languageEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'language',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  languageContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'language',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  languageMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'language',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  languageIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'language', value: ''),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  languageIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'language', value: ''),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  lastTransformResultIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'lastTransformResult'),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  lastTransformResultIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'lastTransformResult'),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  lastTransformResultEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'lastTransformResult',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  lastTransformResultGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lastTransformResult',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  lastTransformResultLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lastTransformResult',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  lastTransformResultBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lastTransformResult',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  lastTransformResultStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'lastTransformResult',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  lastTransformResultEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'lastTransformResult',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  lastTransformResultContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'lastTransformResult',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  lastTransformResultMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'lastTransformResult',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  lastTransformResultIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lastTransformResult', value: ''),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  lastTransformResultIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          property: r'lastTransformResult',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  lastTransformTypeIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'lastTransformType'),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  lastTransformTypeIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'lastTransformType'),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  lastTransformTypeEqualTo(TransformType? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'lastTransformType',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  lastTransformTypeGreaterThan(
    TransformType? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lastTransformType',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  lastTransformTypeLessThan(
    TransformType? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lastTransformType',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  lastTransformTypeBetween(
    TransformType? lower,
    TransformType? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lastTransformType',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  lastTransformTypeStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'lastTransformType',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  lastTransformTypeEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'lastTransformType',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  lastTransformTypeContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'lastTransformType',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  lastTransformTypeMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'lastTransformType',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  lastTransformTypeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lastTransformType', value: ''),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  lastTransformTypeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'lastTransformType', value: ''),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  rawTextEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'rawText',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  rawTextGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'rawText',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  rawTextLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'rawText',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  rawTextBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'rawText',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  rawTextStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'rawText',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  rawTextEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'rawText',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  rawTextContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'rawText',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  rawTextMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'rawText',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  rawTextIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'rawText', value: ''),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  rawTextIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'rawText', value: ''),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  uidEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'uid',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  uidGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'uid',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  uidLessThan(String value, {bool include = false, bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'uid',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  uidBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'uid',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  uidStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'uid',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  uidEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'uid',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  uidContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'uid',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  uidMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'uid',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  uidIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'uid', value: ''),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  uidIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'uid', value: ''),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  wordCountEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'wordCount', value: value),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  wordCountGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'wordCount',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  wordCountLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'wordCount',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  wordCountBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'wordCount',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  wpmEqualTo(double value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'wpm',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  wpmGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'wpm',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  wpmLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'wpm',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterFilterCondition
  >
  wpmBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'wpm',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }
}

extension TranscriptionSessionModelQueryObject
    on
        QueryBuilder<
          TranscriptionSessionModel,
          TranscriptionSessionModel,
          QFilterCondition
        > {}

extension TranscriptionSessionModelQueryLinks
    on
        QueryBuilder<
          TranscriptionSessionModel,
          TranscriptionSessionModel,
          QFilterCondition
        > {}

extension TranscriptionSessionModelQuerySortBy
    on
        QueryBuilder<
          TranscriptionSessionModel,
          TranscriptionSessionModel,
          QSortBy
        > {
  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  sortByCleanedText() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cleanedText', Sort.asc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  sortByCleanedTextDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cleanedText', Sort.desc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  sortByDurationSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'durationSeconds', Sort.asc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  sortByDurationSecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'durationSeconds', Sort.desc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  sortByLanguage() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'language', Sort.asc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  sortByLanguageDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'language', Sort.desc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  sortByLastTransformResult() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastTransformResult', Sort.asc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  sortByLastTransformResultDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastTransformResult', Sort.desc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  sortByLastTransformType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastTransformType', Sort.asc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  sortByLastTransformTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastTransformType', Sort.desc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  sortByRawText() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rawText', Sort.asc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  sortByRawTextDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rawText', Sort.desc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  sortByUid() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uid', Sort.asc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  sortByUidDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uid', Sort.desc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  sortByWordCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'wordCount', Sort.asc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  sortByWordCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'wordCount', Sort.desc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  sortByWpm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'wpm', Sort.asc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  sortByWpmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'wpm', Sort.desc);
    });
  }
}

extension TranscriptionSessionModelQuerySortThenBy
    on
        QueryBuilder<
          TranscriptionSessionModel,
          TranscriptionSessionModel,
          QSortThenBy
        > {
  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  thenByCleanedText() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cleanedText', Sort.asc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  thenByCleanedTextDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cleanedText', Sort.desc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  thenByDurationSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'durationSeconds', Sort.asc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  thenByDurationSecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'durationSeconds', Sort.desc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  thenByLanguage() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'language', Sort.asc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  thenByLanguageDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'language', Sort.desc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  thenByLastTransformResult() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastTransformResult', Sort.asc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  thenByLastTransformResultDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastTransformResult', Sort.desc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  thenByLastTransformType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastTransformType', Sort.asc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  thenByLastTransformTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastTransformType', Sort.desc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  thenByRawText() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rawText', Sort.asc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  thenByRawTextDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rawText', Sort.desc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  thenByUid() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uid', Sort.asc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  thenByUidDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uid', Sort.desc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  thenByWordCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'wordCount', Sort.asc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  thenByWordCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'wordCount', Sort.desc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  thenByWpm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'wpm', Sort.asc);
    });
  }

  QueryBuilder<
    TranscriptionSessionModel,
    TranscriptionSessionModel,
    QAfterSortBy
  >
  thenByWpmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'wpm', Sort.desc);
    });
  }
}

extension TranscriptionSessionModelQueryWhereDistinct
    on
        QueryBuilder<
          TranscriptionSessionModel,
          TranscriptionSessionModel,
          QDistinct
        > {
  QueryBuilder<TranscriptionSessionModel, TranscriptionSessionModel, QDistinct>
  distinctByCleanedText({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cleanedText', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<TranscriptionSessionModel, TranscriptionSessionModel, QDistinct>
  distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<TranscriptionSessionModel, TranscriptionSessionModel, QDistinct>
  distinctByDurationSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'durationSeconds');
    });
  }

  QueryBuilder<TranscriptionSessionModel, TranscriptionSessionModel, QDistinct>
  distinctByLanguage({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'language', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<TranscriptionSessionModel, TranscriptionSessionModel, QDistinct>
  distinctByLastTransformResult({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'lastTransformResult',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<TranscriptionSessionModel, TranscriptionSessionModel, QDistinct>
  distinctByLastTransformType({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'lastTransformType',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<TranscriptionSessionModel, TranscriptionSessionModel, QDistinct>
  distinctByRawText({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'rawText', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<TranscriptionSessionModel, TranscriptionSessionModel, QDistinct>
  distinctByUid({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'uid', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<TranscriptionSessionModel, TranscriptionSessionModel, QDistinct>
  distinctByWordCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'wordCount');
    });
  }

  QueryBuilder<TranscriptionSessionModel, TranscriptionSessionModel, QDistinct>
  distinctByWpm() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'wpm');
    });
  }
}

extension TranscriptionSessionModelQueryProperty
    on
        QueryBuilder<
          TranscriptionSessionModel,
          TranscriptionSessionModel,
          QQueryProperty
        > {
  QueryBuilder<TranscriptionSessionModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<TranscriptionSessionModel, String, QQueryOperations>
  cleanedTextProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cleanedText');
    });
  }

  QueryBuilder<TranscriptionSessionModel, DateTime, QQueryOperations>
  createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<TranscriptionSessionModel, int, QQueryOperations>
  durationSecondsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'durationSeconds');
    });
  }

  QueryBuilder<TranscriptionSessionModel, DictationLanguage, QQueryOperations>
  languageProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'language');
    });
  }

  QueryBuilder<TranscriptionSessionModel, String?, QQueryOperations>
  lastTransformResultProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastTransformResult');
    });
  }

  QueryBuilder<TranscriptionSessionModel, TransformType?, QQueryOperations>
  lastTransformTypeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastTransformType');
    });
  }

  QueryBuilder<TranscriptionSessionModel, String, QQueryOperations>
  rawTextProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'rawText');
    });
  }

  QueryBuilder<TranscriptionSessionModel, String, QQueryOperations>
  uidProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'uid');
    });
  }

  QueryBuilder<TranscriptionSessionModel, int, QQueryOperations>
  wordCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'wordCount');
    });
  }

  QueryBuilder<TranscriptionSessionModel, double, QQueryOperations>
  wpmProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'wpm');
    });
  }
}
