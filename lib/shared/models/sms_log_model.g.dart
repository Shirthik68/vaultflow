// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sms_log_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetSmsLogModelCollection on Isar {
  IsarCollection<SmsLogModel> get smsLogModels => this.collection();
}

const SmsLogModelSchema = CollectionSchema(
  name: r'SmsLogModel',
  id: 3464510399445149710,
  properties: {
    r'body': PropertySchema(
      id: 0,
      name: r'body',
      type: IsarType.string,
    ),
    r'isParsedSuccessfully': PropertySchema(
      id: 1,
      name: r'isParsedSuccessfully',
      type: IsarType.bool,
    ),
    r'parsedAmount': PropertySchema(
      id: 2,
      name: r'parsedAmount',
      type: IsarType.double,
    ),
    r'parsedCategory': PropertySchema(
      id: 3,
      name: r'parsedCategory',
      type: IsarType.string,
    ),
    r'sender': PropertySchema(
      id: 4,
      name: r'sender',
      type: IsarType.string,
    ),
    r'timestamp': PropertySchema(
      id: 5,
      name: r'timestamp',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _smsLogModelEstimateSize,
  serialize: _smsLogModelSerialize,
  deserialize: _smsLogModelDeserialize,
  deserializeProp: _smsLogModelDeserializeProp,
  idName: r'id',
  indexes: {
    r'sender': IndexSchema(
      id: -329123861705681426,
      name: r'sender',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'sender',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'timestamp': IndexSchema(
      id: 1852253767416892198,
      name: r'timestamp',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'timestamp',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _smsLogModelGetId,
  getLinks: _smsLogModelGetLinks,
  attach: _smsLogModelAttach,
  version: '3.1.0+1',
);

int _smsLogModelEstimateSize(
  SmsLogModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.body.length * 3;
  {
    final value = object.parsedCategory;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.sender.length * 3;
  return bytesCount;
}

void _smsLogModelSerialize(
  SmsLogModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.body);
  writer.writeBool(offsets[1], object.isParsedSuccessfully);
  writer.writeDouble(offsets[2], object.parsedAmount);
  writer.writeString(offsets[3], object.parsedCategory);
  writer.writeString(offsets[4], object.sender);
  writer.writeDateTime(offsets[5], object.timestamp);
}

SmsLogModel _smsLogModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = SmsLogModel();
  object.body = reader.readString(offsets[0]);
  object.id = id;
  object.isParsedSuccessfully = reader.readBool(offsets[1]);
  object.parsedAmount = reader.readDoubleOrNull(offsets[2]);
  object.parsedCategory = reader.readStringOrNull(offsets[3]);
  object.sender = reader.readString(offsets[4]);
  object.timestamp = reader.readDateTime(offsets[5]);
  return object;
}

P _smsLogModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readBool(offset)) as P;
    case 2:
      return (reader.readDoubleOrNull(offset)) as P;
    case 3:
      return (reader.readStringOrNull(offset)) as P;
    case 4:
      return (reader.readString(offset)) as P;
    case 5:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _smsLogModelGetId(SmsLogModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _smsLogModelGetLinks(SmsLogModel object) {
  return [];
}

void _smsLogModelAttach(
    IsarCollection<dynamic> col, Id id, SmsLogModel object) {
  object.id = id;
}

extension SmsLogModelQueryWhereSort
    on QueryBuilder<SmsLogModel, SmsLogModel, QWhere> {
  QueryBuilder<SmsLogModel, SmsLogModel, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterWhere> anyTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'timestamp'),
      );
    });
  }
}

extension SmsLogModelQueryWhere
    on QueryBuilder<SmsLogModel, SmsLogModel, QWhereClause> {
  QueryBuilder<SmsLogModel, SmsLogModel, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterWhereClause> idNotEqualTo(
      Id id) {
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

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterWhereClause> idGreaterThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterWhereClause> idBetween(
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

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterWhereClause> senderEqualTo(
      String sender) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'sender',
        value: [sender],
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterWhereClause> senderNotEqualTo(
      String sender) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'sender',
              lower: [],
              upper: [sender],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'sender',
              lower: [sender],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'sender',
              lower: [sender],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'sender',
              lower: [],
              upper: [sender],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterWhereClause> timestampEqualTo(
      DateTime timestamp) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'timestamp',
        value: [timestamp],
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterWhereClause> timestampNotEqualTo(
      DateTime timestamp) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'timestamp',
              lower: [],
              upper: [timestamp],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'timestamp',
              lower: [timestamp],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'timestamp',
              lower: [timestamp],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'timestamp',
              lower: [],
              upper: [timestamp],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterWhereClause>
      timestampGreaterThan(
    DateTime timestamp, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'timestamp',
        lower: [timestamp],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterWhereClause> timestampLessThan(
    DateTime timestamp, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'timestamp',
        lower: [],
        upper: [timestamp],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterWhereClause> timestampBetween(
    DateTime lowerTimestamp,
    DateTime upperTimestamp, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'timestamp',
        lower: [lowerTimestamp],
        includeLower: includeLower,
        upper: [upperTimestamp],
        includeUpper: includeUpper,
      ));
    });
  }
}

extension SmsLogModelQueryFilter
    on QueryBuilder<SmsLogModel, SmsLogModel, QFilterCondition> {
  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition> bodyEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'body',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition> bodyGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'body',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition> bodyLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'body',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition> bodyBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'body',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition> bodyStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'body',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition> bodyEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'body',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition> bodyContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'body',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition> bodyMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'body',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition> bodyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'body',
        value: '',
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition>
      bodyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'body',
        value: '',
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition> idBetween(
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

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition>
      isParsedSuccessfullyEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isParsedSuccessfully',
        value: value,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition>
      parsedAmountIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'parsedAmount',
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition>
      parsedAmountIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'parsedAmount',
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition>
      parsedAmountEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'parsedAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition>
      parsedAmountGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'parsedAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition>
      parsedAmountLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'parsedAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition>
      parsedAmountBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'parsedAmount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition>
      parsedCategoryIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'parsedCategory',
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition>
      parsedCategoryIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'parsedCategory',
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition>
      parsedCategoryEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'parsedCategory',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition>
      parsedCategoryGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'parsedCategory',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition>
      parsedCategoryLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'parsedCategory',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition>
      parsedCategoryBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'parsedCategory',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition>
      parsedCategoryStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'parsedCategory',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition>
      parsedCategoryEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'parsedCategory',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition>
      parsedCategoryContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'parsedCategory',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition>
      parsedCategoryMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'parsedCategory',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition>
      parsedCategoryIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'parsedCategory',
        value: '',
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition>
      parsedCategoryIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'parsedCategory',
        value: '',
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition> senderEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sender',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition>
      senderGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'sender',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition> senderLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'sender',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition> senderBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'sender',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition>
      senderStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'sender',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition> senderEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'sender',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition> senderContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'sender',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition> senderMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'sender',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition>
      senderIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sender',
        value: '',
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition>
      senderIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'sender',
        value: '',
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition>
      timestampEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition>
      timestampGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition>
      timestampLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterFilterCondition>
      timestampBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'timestamp',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension SmsLogModelQueryObject
    on QueryBuilder<SmsLogModel, SmsLogModel, QFilterCondition> {}

extension SmsLogModelQueryLinks
    on QueryBuilder<SmsLogModel, SmsLogModel, QFilterCondition> {}

extension SmsLogModelQuerySortBy
    on QueryBuilder<SmsLogModel, SmsLogModel, QSortBy> {
  QueryBuilder<SmsLogModel, SmsLogModel, QAfterSortBy> sortByBody() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'body', Sort.asc);
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterSortBy> sortByBodyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'body', Sort.desc);
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterSortBy>
      sortByIsParsedSuccessfully() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isParsedSuccessfully', Sort.asc);
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterSortBy>
      sortByIsParsedSuccessfullyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isParsedSuccessfully', Sort.desc);
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterSortBy> sortByParsedAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'parsedAmount', Sort.asc);
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterSortBy>
      sortByParsedAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'parsedAmount', Sort.desc);
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterSortBy> sortByParsedCategory() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'parsedCategory', Sort.asc);
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterSortBy>
      sortByParsedCategoryDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'parsedCategory', Sort.desc);
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterSortBy> sortBySender() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sender', Sort.asc);
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterSortBy> sortBySenderDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sender', Sort.desc);
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterSortBy> sortByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.asc);
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterSortBy> sortByTimestampDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.desc);
    });
  }
}

extension SmsLogModelQuerySortThenBy
    on QueryBuilder<SmsLogModel, SmsLogModel, QSortThenBy> {
  QueryBuilder<SmsLogModel, SmsLogModel, QAfterSortBy> thenByBody() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'body', Sort.asc);
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterSortBy> thenByBodyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'body', Sort.desc);
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterSortBy>
      thenByIsParsedSuccessfully() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isParsedSuccessfully', Sort.asc);
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterSortBy>
      thenByIsParsedSuccessfullyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isParsedSuccessfully', Sort.desc);
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterSortBy> thenByParsedAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'parsedAmount', Sort.asc);
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterSortBy>
      thenByParsedAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'parsedAmount', Sort.desc);
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterSortBy> thenByParsedCategory() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'parsedCategory', Sort.asc);
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterSortBy>
      thenByParsedCategoryDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'parsedCategory', Sort.desc);
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterSortBy> thenBySender() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sender', Sort.asc);
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterSortBy> thenBySenderDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sender', Sort.desc);
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterSortBy> thenByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.asc);
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QAfterSortBy> thenByTimestampDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.desc);
    });
  }
}

extension SmsLogModelQueryWhereDistinct
    on QueryBuilder<SmsLogModel, SmsLogModel, QDistinct> {
  QueryBuilder<SmsLogModel, SmsLogModel, QDistinct> distinctByBody(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'body', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QDistinct>
      distinctByIsParsedSuccessfully() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isParsedSuccessfully');
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QDistinct> distinctByParsedAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'parsedAmount');
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QDistinct> distinctByParsedCategory(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'parsedCategory',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QDistinct> distinctBySender(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sender', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<SmsLogModel, SmsLogModel, QDistinct> distinctByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'timestamp');
    });
  }
}

extension SmsLogModelQueryProperty
    on QueryBuilder<SmsLogModel, SmsLogModel, QQueryProperty> {
  QueryBuilder<SmsLogModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<SmsLogModel, String, QQueryOperations> bodyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'body');
    });
  }

  QueryBuilder<SmsLogModel, bool, QQueryOperations>
      isParsedSuccessfullyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isParsedSuccessfully');
    });
  }

  QueryBuilder<SmsLogModel, double?, QQueryOperations> parsedAmountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'parsedAmount');
    });
  }

  QueryBuilder<SmsLogModel, String?, QQueryOperations>
      parsedCategoryProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'parsedCategory');
    });
  }

  QueryBuilder<SmsLogModel, String, QQueryOperations> senderProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sender');
    });
  }

  QueryBuilder<SmsLogModel, DateTime, QQueryOperations> timestampProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'timestamp');
    });
  }
}
