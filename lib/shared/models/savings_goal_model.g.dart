// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'savings_goal_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetSavingsGoalModelCollection on Isar {
  IsarCollection<SavingsGoalModel> get savingsGoalModels => this.collection();
}

const SavingsGoalModelSchema = CollectionSchema(
  name: r'SavingsGoalModel',
  id: -5019217194559033104,
  properties: {
    r'category': PropertySchema(
      id: 0,
      name: r'category',
      type: IsarType.string,
    ),
    r'contributionDates': PropertySchema(
      id: 1,
      name: r'contributionDates',
      type: IsarType.dateTimeList,
    ),
    r'contributionHistory': PropertySchema(
      id: 2,
      name: r'contributionHistory',
      type: IsarType.doubleList,
    ),
    r'createdAt': PropertySchema(
      id: 3,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'currentAmount': PropertySchema(
      id: 4,
      name: r'currentAmount',
      type: IsarType.double,
    ),
    r'daysLeft': PropertySchema(
      id: 5,
      name: r'daysLeft',
      type: IsarType.long,
    ),
    r'deadline': PropertySchema(
      id: 6,
      name: r'deadline',
      type: IsarType.dateTime,
    ),
    r'isCompleted': PropertySchema(
      id: 7,
      name: r'isCompleted',
      type: IsarType.bool,
    ),
    r'isExpired': PropertySchema(
      id: 8,
      name: r'isExpired',
      type: IsarType.bool,
    ),
    r'isMilestone100': PropertySchema(
      id: 9,
      name: r'isMilestone100',
      type: IsarType.bool,
    ),
    r'isMilestone25': PropertySchema(
      id: 10,
      name: r'isMilestone25',
      type: IsarType.bool,
    ),
    r'isMilestone50': PropertySchema(
      id: 11,
      name: r'isMilestone50',
      type: IsarType.bool,
    ),
    r'isMilestone75': PropertySchema(
      id: 12,
      name: r'isMilestone75',
      type: IsarType.bool,
    ),
    r'name': PropertySchema(
      id: 13,
      name: r'name',
      type: IsarType.string,
    ),
    r'progress': PropertySchema(
      id: 14,
      name: r'progress',
      type: IsarType.double,
    ),
    r'remaining': PropertySchema(
      id: 15,
      name: r'remaining',
      type: IsarType.double,
    ),
    r'requiredDailyContribution': PropertySchema(
      id: 16,
      name: r'requiredDailyContribution',
      type: IsarType.double,
    ),
    r'requiredMonthlyContribution': PropertySchema(
      id: 17,
      name: r'requiredMonthlyContribution',
      type: IsarType.double,
    ),
    r'targetAmount': PropertySchema(
      id: 18,
      name: r'targetAmount',
      type: IsarType.double,
    ),
    r'uid': PropertySchema(
      id: 19,
      name: r'uid',
      type: IsarType.string,
    ),
    r'updatedAt': PropertySchema(
      id: 20,
      name: r'updatedAt',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _savingsGoalModelEstimateSize,
  serialize: _savingsGoalModelSerialize,
  deserialize: _savingsGoalModelDeserialize,
  deserializeProp: _savingsGoalModelDeserializeProp,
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
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _savingsGoalModelGetId,
  getLinks: _savingsGoalModelGetLinks,
  attach: _savingsGoalModelAttach,
  version: '3.1.0+1',
);

int _savingsGoalModelEstimateSize(
  SavingsGoalModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.category.length * 3;
  bytesCount += 3 + object.contributionDates.length * 8;
  bytesCount += 3 + object.contributionHistory.length * 8;
  bytesCount += 3 + object.name.length * 3;
  bytesCount += 3 + object.uid.length * 3;
  return bytesCount;
}

void _savingsGoalModelSerialize(
  SavingsGoalModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.category);
  writer.writeDateTimeList(offsets[1], object.contributionDates);
  writer.writeDoubleList(offsets[2], object.contributionHistory);
  writer.writeDateTime(offsets[3], object.createdAt);
  writer.writeDouble(offsets[4], object.currentAmount);
  writer.writeLong(offsets[5], object.daysLeft);
  writer.writeDateTime(offsets[6], object.deadline);
  writer.writeBool(offsets[7], object.isCompleted);
  writer.writeBool(offsets[8], object.isExpired);
  writer.writeBool(offsets[9], object.isMilestone100);
  writer.writeBool(offsets[10], object.isMilestone25);
  writer.writeBool(offsets[11], object.isMilestone50);
  writer.writeBool(offsets[12], object.isMilestone75);
  writer.writeString(offsets[13], object.name);
  writer.writeDouble(offsets[14], object.progress);
  writer.writeDouble(offsets[15], object.remaining);
  writer.writeDouble(offsets[16], object.requiredDailyContribution);
  writer.writeDouble(offsets[17], object.requiredMonthlyContribution);
  writer.writeDouble(offsets[18], object.targetAmount);
  writer.writeString(offsets[19], object.uid);
  writer.writeDateTime(offsets[20], object.updatedAt);
}

SavingsGoalModel _savingsGoalModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = SavingsGoalModel();
  object.category = reader.readString(offsets[0]);
  object.contributionDates = reader.readDateTimeList(offsets[1]) ?? [];
  object.contributionHistory = reader.readDoubleList(offsets[2]) ?? [];
  object.createdAt = reader.readDateTime(offsets[3]);
  object.currentAmount = reader.readDouble(offsets[4]);
  object.deadline = reader.readDateTime(offsets[6]);
  object.id = id;
  object.isCompleted = reader.readBool(offsets[7]);
  object.name = reader.readString(offsets[13]);
  object.targetAmount = reader.readDouble(offsets[18]);
  object.uid = reader.readString(offsets[19]);
  object.updatedAt = reader.readDateTime(offsets[20]);
  return object;
}

P _savingsGoalModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readDateTimeList(offset) ?? []) as P;
    case 2:
      return (reader.readDoubleList(offset) ?? []) as P;
    case 3:
      return (reader.readDateTime(offset)) as P;
    case 4:
      return (reader.readDouble(offset)) as P;
    case 5:
      return (reader.readLong(offset)) as P;
    case 6:
      return (reader.readDateTime(offset)) as P;
    case 7:
      return (reader.readBool(offset)) as P;
    case 8:
      return (reader.readBool(offset)) as P;
    case 9:
      return (reader.readBool(offset)) as P;
    case 10:
      return (reader.readBool(offset)) as P;
    case 11:
      return (reader.readBool(offset)) as P;
    case 12:
      return (reader.readBool(offset)) as P;
    case 13:
      return (reader.readString(offset)) as P;
    case 14:
      return (reader.readDouble(offset)) as P;
    case 15:
      return (reader.readDouble(offset)) as P;
    case 16:
      return (reader.readDouble(offset)) as P;
    case 17:
      return (reader.readDouble(offset)) as P;
    case 18:
      return (reader.readDouble(offset)) as P;
    case 19:
      return (reader.readString(offset)) as P;
    case 20:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _savingsGoalModelGetId(SavingsGoalModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _savingsGoalModelGetLinks(SavingsGoalModel object) {
  return [];
}

void _savingsGoalModelAttach(
    IsarCollection<dynamic> col, Id id, SavingsGoalModel object) {
  object.id = id;
}

extension SavingsGoalModelByIndex on IsarCollection<SavingsGoalModel> {
  Future<SavingsGoalModel?> getByUid(String uid) {
    return getByIndex(r'uid', [uid]);
  }

  SavingsGoalModel? getByUidSync(String uid) {
    return getByIndexSync(r'uid', [uid]);
  }

  Future<bool> deleteByUid(String uid) {
    return deleteByIndex(r'uid', [uid]);
  }

  bool deleteByUidSync(String uid) {
    return deleteByIndexSync(r'uid', [uid]);
  }

  Future<List<SavingsGoalModel?>> getAllByUid(List<String> uidValues) {
    final values = uidValues.map((e) => [e]).toList();
    return getAllByIndex(r'uid', values);
  }

  List<SavingsGoalModel?> getAllByUidSync(List<String> uidValues) {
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

  Future<Id> putByUid(SavingsGoalModel object) {
    return putByIndex(r'uid', object);
  }

  Id putByUidSync(SavingsGoalModel object, {bool saveLinks = true}) {
    return putByIndexSync(r'uid', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByUid(List<SavingsGoalModel> objects) {
    return putAllByIndex(r'uid', objects);
  }

  List<Id> putAllByUidSync(List<SavingsGoalModel> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'uid', objects, saveLinks: saveLinks);
  }
}

extension SavingsGoalModelQueryWhereSort
    on QueryBuilder<SavingsGoalModel, SavingsGoalModel, QWhere> {
  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension SavingsGoalModelQueryWhere
    on QueryBuilder<SavingsGoalModel, SavingsGoalModel, QWhereClause> {
  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterWhereClause> idEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterWhereClause>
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

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterWhereClause>
      uidEqualTo(String uid) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'uid',
        value: [uid],
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterWhereClause>
      uidNotEqualTo(String uid) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'uid',
              lower: [],
              upper: [uid],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'uid',
              lower: [uid],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'uid',
              lower: [uid],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'uid',
              lower: [],
              upper: [uid],
              includeUpper: false,
            ));
      }
    });
  }
}

extension SavingsGoalModelQueryFilter
    on QueryBuilder<SavingsGoalModel, SavingsGoalModel, QFilterCondition> {
  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      categoryEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'category',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      categoryGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'category',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      categoryLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'category',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      categoryBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'category',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      categoryStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'category',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      categoryEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'category',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      categoryContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'category',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      categoryMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'category',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      categoryIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'category',
        value: '',
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      categoryIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'category',
        value: '',
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      contributionDatesElementEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'contributionDates',
        value: value,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      contributionDatesElementGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'contributionDates',
        value: value,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      contributionDatesElementLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'contributionDates',
        value: value,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      contributionDatesElementBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'contributionDates',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      contributionDatesLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'contributionDates',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      contributionDatesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'contributionDates',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      contributionDatesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'contributionDates',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      contributionDatesLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'contributionDates',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      contributionDatesLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'contributionDates',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      contributionDatesLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'contributionDates',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      contributionHistoryElementEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'contributionHistory',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      contributionHistoryElementGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'contributionHistory',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      contributionHistoryElementLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'contributionHistory',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      contributionHistoryElementBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'contributionHistory',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      contributionHistoryLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'contributionHistory',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      contributionHistoryIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'contributionHistory',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      contributionHistoryIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'contributionHistory',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      contributionHistoryLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'contributionHistory',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      contributionHistoryLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'contributionHistory',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      contributionHistoryLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'contributionHistory',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      createdAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      createdAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      createdAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      createdAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'createdAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      currentAmountEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'currentAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      currentAmountGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'currentAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      currentAmountLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'currentAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      currentAmountBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'currentAmount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      daysLeftEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'daysLeft',
        value: value,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      daysLeftGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'daysLeft',
        value: value,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      daysLeftLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'daysLeft',
        value: value,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      daysLeftBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'daysLeft',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      deadlineEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'deadline',
        value: value,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      deadlineGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'deadline',
        value: value,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      deadlineLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'deadline',
        value: value,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      deadlineBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'deadline',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      isCompletedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isCompleted',
        value: value,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      isExpiredEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isExpired',
        value: value,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      isMilestone100EqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isMilestone100',
        value: value,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      isMilestone25EqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isMilestone25',
        value: value,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      isMilestone50EqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isMilestone50',
        value: value,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      isMilestone75EqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isMilestone75',
        value: value,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      nameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      nameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      nameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      nameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'name',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      nameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      nameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      nameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      nameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'name',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      nameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'name',
        value: '',
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      nameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'name',
        value: '',
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      progressEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'progress',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      progressGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'progress',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      progressLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'progress',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      progressBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'progress',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      remainingEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'remaining',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      remainingGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'remaining',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      remainingLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'remaining',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      remainingBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'remaining',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      requiredDailyContributionEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'requiredDailyContribution',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      requiredDailyContributionGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'requiredDailyContribution',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      requiredDailyContributionLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'requiredDailyContribution',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      requiredDailyContributionBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'requiredDailyContribution',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      requiredMonthlyContributionEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'requiredMonthlyContribution',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      requiredMonthlyContributionGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'requiredMonthlyContribution',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      requiredMonthlyContributionLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'requiredMonthlyContribution',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      requiredMonthlyContributionBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'requiredMonthlyContribution',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      targetAmountEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'targetAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      targetAmountGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'targetAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      targetAmountLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'targetAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      targetAmountBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'targetAmount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      uidEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'uid',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      uidGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'uid',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      uidLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'uid',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      uidBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'uid',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      uidStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'uid',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      uidEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'uid',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      uidContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'uid',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      uidMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'uid',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      uidIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'uid',
        value: '',
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      uidIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'uid',
        value: '',
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      updatedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      updatedAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      updatedAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterFilterCondition>
      updatedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'updatedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension SavingsGoalModelQueryObject
    on QueryBuilder<SavingsGoalModel, SavingsGoalModel, QFilterCondition> {}

extension SavingsGoalModelQueryLinks
    on QueryBuilder<SavingsGoalModel, SavingsGoalModel, QFilterCondition> {}

extension SavingsGoalModelQuerySortBy
    on QueryBuilder<SavingsGoalModel, SavingsGoalModel, QSortBy> {
  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByCategory() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'category', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByCategoryDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'category', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByCurrentAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currentAmount', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByCurrentAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currentAmount', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByDaysLeft() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'daysLeft', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByDaysLeftDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'daysLeft', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByDeadline() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deadline', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByDeadlineDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deadline', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByIsCompleted() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isCompleted', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByIsCompletedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isCompleted', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByIsExpired() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isExpired', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByIsExpiredDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isExpired', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByIsMilestone100() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isMilestone100', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByIsMilestone100Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isMilestone100', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByIsMilestone25() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isMilestone25', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByIsMilestone25Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isMilestone25', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByIsMilestone50() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isMilestone50', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByIsMilestone50Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isMilestone50', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByIsMilestone75() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isMilestone75', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByIsMilestone75Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isMilestone75', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy> sortByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByProgress() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progress', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByProgressDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progress', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByRemaining() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'remaining', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByRemainingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'remaining', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByRequiredDailyContribution() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'requiredDailyContribution', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByRequiredDailyContributionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'requiredDailyContribution', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByRequiredMonthlyContribution() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'requiredMonthlyContribution', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByRequiredMonthlyContributionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'requiredMonthlyContribution', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByTargetAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetAmount', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByTargetAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetAmount', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy> sortByUid() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uid', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByUidDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uid', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      sortByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }
}

extension SavingsGoalModelQuerySortThenBy
    on QueryBuilder<SavingsGoalModel, SavingsGoalModel, QSortThenBy> {
  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByCategory() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'category', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByCategoryDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'category', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByCurrentAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currentAmount', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByCurrentAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currentAmount', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByDaysLeft() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'daysLeft', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByDaysLeftDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'daysLeft', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByDeadline() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deadline', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByDeadlineDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deadline', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByIsCompleted() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isCompleted', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByIsCompletedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isCompleted', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByIsExpired() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isExpired', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByIsExpiredDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isExpired', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByIsMilestone100() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isMilestone100', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByIsMilestone100Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isMilestone100', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByIsMilestone25() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isMilestone25', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByIsMilestone25Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isMilestone25', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByIsMilestone50() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isMilestone50', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByIsMilestone50Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isMilestone50', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByIsMilestone75() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isMilestone75', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByIsMilestone75Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isMilestone75', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy> thenByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByProgress() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progress', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByProgressDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progress', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByRemaining() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'remaining', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByRemainingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'remaining', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByRequiredDailyContribution() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'requiredDailyContribution', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByRequiredDailyContributionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'requiredDailyContribution', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByRequiredMonthlyContribution() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'requiredMonthlyContribution', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByRequiredMonthlyContributionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'requiredMonthlyContribution', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByTargetAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetAmount', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByTargetAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetAmount', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy> thenByUid() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uid', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByUidDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uid', Sort.desc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QAfterSortBy>
      thenByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }
}

extension SavingsGoalModelQueryWhereDistinct
    on QueryBuilder<SavingsGoalModel, SavingsGoalModel, QDistinct> {
  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QDistinct>
      distinctByCategory({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'category', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QDistinct>
      distinctByContributionDates() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'contributionDates');
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QDistinct>
      distinctByContributionHistory() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'contributionHistory');
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QDistinct>
      distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QDistinct>
      distinctByCurrentAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'currentAmount');
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QDistinct>
      distinctByDaysLeft() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'daysLeft');
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QDistinct>
      distinctByDeadline() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'deadline');
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QDistinct>
      distinctByIsCompleted() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isCompleted');
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QDistinct>
      distinctByIsExpired() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isExpired');
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QDistinct>
      distinctByIsMilestone100() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isMilestone100');
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QDistinct>
      distinctByIsMilestone25() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isMilestone25');
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QDistinct>
      distinctByIsMilestone50() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isMilestone50');
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QDistinct>
      distinctByIsMilestone75() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isMilestone75');
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QDistinct> distinctByName(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'name', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QDistinct>
      distinctByProgress() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'progress');
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QDistinct>
      distinctByRemaining() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'remaining');
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QDistinct>
      distinctByRequiredDailyContribution() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'requiredDailyContribution');
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QDistinct>
      distinctByRequiredMonthlyContribution() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'requiredMonthlyContribution');
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QDistinct>
      distinctByTargetAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'targetAmount');
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QDistinct> distinctByUid(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'uid', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<SavingsGoalModel, SavingsGoalModel, QDistinct>
      distinctByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedAt');
    });
  }
}

extension SavingsGoalModelQueryProperty
    on QueryBuilder<SavingsGoalModel, SavingsGoalModel, QQueryProperty> {
  QueryBuilder<SavingsGoalModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<SavingsGoalModel, String, QQueryOperations> categoryProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'category');
    });
  }

  QueryBuilder<SavingsGoalModel, List<DateTime>, QQueryOperations>
      contributionDatesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'contributionDates');
    });
  }

  QueryBuilder<SavingsGoalModel, List<double>, QQueryOperations>
      contributionHistoryProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'contributionHistory');
    });
  }

  QueryBuilder<SavingsGoalModel, DateTime, QQueryOperations>
      createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<SavingsGoalModel, double, QQueryOperations>
      currentAmountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'currentAmount');
    });
  }

  QueryBuilder<SavingsGoalModel, int, QQueryOperations> daysLeftProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'daysLeft');
    });
  }

  QueryBuilder<SavingsGoalModel, DateTime, QQueryOperations>
      deadlineProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'deadline');
    });
  }

  QueryBuilder<SavingsGoalModel, bool, QQueryOperations> isCompletedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isCompleted');
    });
  }

  QueryBuilder<SavingsGoalModel, bool, QQueryOperations> isExpiredProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isExpired');
    });
  }

  QueryBuilder<SavingsGoalModel, bool, QQueryOperations>
      isMilestone100Property() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isMilestone100');
    });
  }

  QueryBuilder<SavingsGoalModel, bool, QQueryOperations>
      isMilestone25Property() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isMilestone25');
    });
  }

  QueryBuilder<SavingsGoalModel, bool, QQueryOperations>
      isMilestone50Property() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isMilestone50');
    });
  }

  QueryBuilder<SavingsGoalModel, bool, QQueryOperations>
      isMilestone75Property() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isMilestone75');
    });
  }

  QueryBuilder<SavingsGoalModel, String, QQueryOperations> nameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'name');
    });
  }

  QueryBuilder<SavingsGoalModel, double, QQueryOperations> progressProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'progress');
    });
  }

  QueryBuilder<SavingsGoalModel, double, QQueryOperations> remainingProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'remaining');
    });
  }

  QueryBuilder<SavingsGoalModel, double, QQueryOperations>
      requiredDailyContributionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'requiredDailyContribution');
    });
  }

  QueryBuilder<SavingsGoalModel, double, QQueryOperations>
      requiredMonthlyContributionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'requiredMonthlyContribution');
    });
  }

  QueryBuilder<SavingsGoalModel, double, QQueryOperations>
      targetAmountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'targetAmount');
    });
  }

  QueryBuilder<SavingsGoalModel, String, QQueryOperations> uidProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'uid');
    });
  }

  QueryBuilder<SavingsGoalModel, DateTime, QQueryOperations>
      updatedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedAt');
    });
  }
}
