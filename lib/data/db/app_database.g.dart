// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $PlayerProgressTable extends PlayerProgress
    with TableInfo<$PlayerProgressTable, DbPlayerProgress> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlayerProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nicknameMeta = const VerificationMeta(
    'nickname',
  );
  @override
  late final GeneratedColumn<String> nickname = GeneratedColumn<String>(
    'nickname',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avatarIdMeta = const VerificationMeta(
    'avatarId',
  );
  @override
  late final GeneratedColumn<String> avatarId = GeneratedColumn<String>(
    'avatar_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalXpMeta = const VerificationMeta(
    'totalXp',
  );
  @override
  late final GeneratedColumn<int> totalXp = GeneratedColumn<int>(
    'total_xp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _coinsMeta = const VerificationMeta('coins');
  @override
  late final GeneratedColumn<int> coins = GeneratedColumn<int>(
    'coins',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalCorrectAnswersMeta =
      const VerificationMeta('totalCorrectAnswers');
  @override
  late final GeneratedColumn<int> totalCorrectAnswers = GeneratedColumn<int>(
    'total_correct_answers',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dailyChallengesCompletedMeta =
      const VerificationMeta('dailyChallengesCompleted');
  @override
  late final GeneratedColumn<int> dailyChallengesCompleted =
      GeneratedColumn<int>(
        'daily_challenges_completed',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _onboardedAtMeta = const VerificationMeta(
    'onboardedAt',
  );
  @override
  late final GeneratedColumn<int> onboardedAt = GeneratedColumn<int>(
    'onboarded_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nickname,
    avatarId,
    totalXp,
    coins,
    totalCorrectAnswers,
    dailyChallengesCompleted,
    onboardedAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'player_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbPlayerProgress> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nickname')) {
      context.handle(
        _nicknameMeta,
        nickname.isAcceptableOrUnknown(data['nickname']!, _nicknameMeta),
      );
    } else if (isInserting) {
      context.missing(_nicknameMeta);
    }
    if (data.containsKey('avatar_id')) {
      context.handle(
        _avatarIdMeta,
        avatarId.isAcceptableOrUnknown(data['avatar_id']!, _avatarIdMeta),
      );
    } else if (isInserting) {
      context.missing(_avatarIdMeta);
    }
    if (data.containsKey('total_xp')) {
      context.handle(
        _totalXpMeta,
        totalXp.isAcceptableOrUnknown(data['total_xp']!, _totalXpMeta),
      );
    }
    if (data.containsKey('coins')) {
      context.handle(
        _coinsMeta,
        coins.isAcceptableOrUnknown(data['coins']!, _coinsMeta),
      );
    }
    if (data.containsKey('total_correct_answers')) {
      context.handle(
        _totalCorrectAnswersMeta,
        totalCorrectAnswers.isAcceptableOrUnknown(
          data['total_correct_answers']!,
          _totalCorrectAnswersMeta,
        ),
      );
    }
    if (data.containsKey('daily_challenges_completed')) {
      context.handle(
        _dailyChallengesCompletedMeta,
        dailyChallengesCompleted.isAcceptableOrUnknown(
          data['daily_challenges_completed']!,
          _dailyChallengesCompletedMeta,
        ),
      );
    }
    if (data.containsKey('onboarded_at')) {
      context.handle(
        _onboardedAtMeta,
        onboardedAt.isAcceptableOrUnknown(
          data['onboarded_at']!,
          _onboardedAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbPlayerProgress map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbPlayerProgress(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nickname: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nickname'],
      )!,
      avatarId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_id'],
      )!,
      totalXp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_xp'],
      )!,
      coins: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}coins'],
      )!,
      totalCorrectAnswers: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_correct_answers'],
      )!,
      dailyChallengesCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_challenges_completed'],
      )!,
      onboardedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}onboarded_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PlayerProgressTable createAlias(String alias) {
    return $PlayerProgressTable(attachedDatabase, alias);
  }
}

class DbPlayerProgress extends DataClass
    implements Insertable<DbPlayerProgress> {
  final String id;
  final String nickname;
  final String avatarId;
  final int totalXp;
  final int coins;
  final int totalCorrectAnswers;
  final int dailyChallengesCompleted;
  final int? onboardedAt;
  final int createdAt;
  final int updatedAt;
  const DbPlayerProgress({
    required this.id,
    required this.nickname,
    required this.avatarId,
    required this.totalXp,
    required this.coins,
    required this.totalCorrectAnswers,
    required this.dailyChallengesCompleted,
    this.onboardedAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nickname'] = Variable<String>(nickname);
    map['avatar_id'] = Variable<String>(avatarId);
    map['total_xp'] = Variable<int>(totalXp);
    map['coins'] = Variable<int>(coins);
    map['total_correct_answers'] = Variable<int>(totalCorrectAnswers);
    map['daily_challenges_completed'] = Variable<int>(dailyChallengesCompleted);
    if (!nullToAbsent || onboardedAt != null) {
      map['onboarded_at'] = Variable<int>(onboardedAt);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  PlayerProgressCompanion toCompanion(bool nullToAbsent) {
    return PlayerProgressCompanion(
      id: Value(id),
      nickname: Value(nickname),
      avatarId: Value(avatarId),
      totalXp: Value(totalXp),
      coins: Value(coins),
      totalCorrectAnswers: Value(totalCorrectAnswers),
      dailyChallengesCompleted: Value(dailyChallengesCompleted),
      onboardedAt: onboardedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(onboardedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory DbPlayerProgress.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbPlayerProgress(
      id: serializer.fromJson<String>(json['id']),
      nickname: serializer.fromJson<String>(json['nickname']),
      avatarId: serializer.fromJson<String>(json['avatarId']),
      totalXp: serializer.fromJson<int>(json['totalXp']),
      coins: serializer.fromJson<int>(json['coins']),
      totalCorrectAnswers: serializer.fromJson<int>(
        json['totalCorrectAnswers'],
      ),
      dailyChallengesCompleted: serializer.fromJson<int>(
        json['dailyChallengesCompleted'],
      ),
      onboardedAt: serializer.fromJson<int?>(json['onboardedAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nickname': serializer.toJson<String>(nickname),
      'avatarId': serializer.toJson<String>(avatarId),
      'totalXp': serializer.toJson<int>(totalXp),
      'coins': serializer.toJson<int>(coins),
      'totalCorrectAnswers': serializer.toJson<int>(totalCorrectAnswers),
      'dailyChallengesCompleted': serializer.toJson<int>(
        dailyChallengesCompleted,
      ),
      'onboardedAt': serializer.toJson<int?>(onboardedAt),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  DbPlayerProgress copyWith({
    String? id,
    String? nickname,
    String? avatarId,
    int? totalXp,
    int? coins,
    int? totalCorrectAnswers,
    int? dailyChallengesCompleted,
    Value<int?> onboardedAt = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => DbPlayerProgress(
    id: id ?? this.id,
    nickname: nickname ?? this.nickname,
    avatarId: avatarId ?? this.avatarId,
    totalXp: totalXp ?? this.totalXp,
    coins: coins ?? this.coins,
    totalCorrectAnswers: totalCorrectAnswers ?? this.totalCorrectAnswers,
    dailyChallengesCompleted:
        dailyChallengesCompleted ?? this.dailyChallengesCompleted,
    onboardedAt: onboardedAt.present ? onboardedAt.value : this.onboardedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DbPlayerProgress copyWithCompanion(PlayerProgressCompanion data) {
    return DbPlayerProgress(
      id: data.id.present ? data.id.value : this.id,
      nickname: data.nickname.present ? data.nickname.value : this.nickname,
      avatarId: data.avatarId.present ? data.avatarId.value : this.avatarId,
      totalXp: data.totalXp.present ? data.totalXp.value : this.totalXp,
      coins: data.coins.present ? data.coins.value : this.coins,
      totalCorrectAnswers: data.totalCorrectAnswers.present
          ? data.totalCorrectAnswers.value
          : this.totalCorrectAnswers,
      dailyChallengesCompleted: data.dailyChallengesCompleted.present
          ? data.dailyChallengesCompleted.value
          : this.dailyChallengesCompleted,
      onboardedAt: data.onboardedAt.present
          ? data.onboardedAt.value
          : this.onboardedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbPlayerProgress(')
          ..write('id: $id, ')
          ..write('nickname: $nickname, ')
          ..write('avatarId: $avatarId, ')
          ..write('totalXp: $totalXp, ')
          ..write('coins: $coins, ')
          ..write('totalCorrectAnswers: $totalCorrectAnswers, ')
          ..write('dailyChallengesCompleted: $dailyChallengesCompleted, ')
          ..write('onboardedAt: $onboardedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nickname,
    avatarId,
    totalXp,
    coins,
    totalCorrectAnswers,
    dailyChallengesCompleted,
    onboardedAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbPlayerProgress &&
          other.id == this.id &&
          other.nickname == this.nickname &&
          other.avatarId == this.avatarId &&
          other.totalXp == this.totalXp &&
          other.coins == this.coins &&
          other.totalCorrectAnswers == this.totalCorrectAnswers &&
          other.dailyChallengesCompleted == this.dailyChallengesCompleted &&
          other.onboardedAt == this.onboardedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PlayerProgressCompanion extends UpdateCompanion<DbPlayerProgress> {
  final Value<String> id;
  final Value<String> nickname;
  final Value<String> avatarId;
  final Value<int> totalXp;
  final Value<int> coins;
  final Value<int> totalCorrectAnswers;
  final Value<int> dailyChallengesCompleted;
  final Value<int?> onboardedAt;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const PlayerProgressCompanion({
    this.id = const Value.absent(),
    this.nickname = const Value.absent(),
    this.avatarId = const Value.absent(),
    this.totalXp = const Value.absent(),
    this.coins = const Value.absent(),
    this.totalCorrectAnswers = const Value.absent(),
    this.dailyChallengesCompleted = const Value.absent(),
    this.onboardedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlayerProgressCompanion.insert({
    required String id,
    required String nickname,
    required String avatarId,
    this.totalXp = const Value.absent(),
    this.coins = const Value.absent(),
    this.totalCorrectAnswers = const Value.absent(),
    this.dailyChallengesCompleted = const Value.absent(),
    this.onboardedAt = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nickname = Value(nickname),
       avatarId = Value(avatarId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<DbPlayerProgress> custom({
    Expression<String>? id,
    Expression<String>? nickname,
    Expression<String>? avatarId,
    Expression<int>? totalXp,
    Expression<int>? coins,
    Expression<int>? totalCorrectAnswers,
    Expression<int>? dailyChallengesCompleted,
    Expression<int>? onboardedAt,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nickname != null) 'nickname': nickname,
      if (avatarId != null) 'avatar_id': avatarId,
      if (totalXp != null) 'total_xp': totalXp,
      if (coins != null) 'coins': coins,
      if (totalCorrectAnswers != null)
        'total_correct_answers': totalCorrectAnswers,
      if (dailyChallengesCompleted != null)
        'daily_challenges_completed': dailyChallengesCompleted,
      if (onboardedAt != null) 'onboarded_at': onboardedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlayerProgressCompanion copyWith({
    Value<String>? id,
    Value<String>? nickname,
    Value<String>? avatarId,
    Value<int>? totalXp,
    Value<int>? coins,
    Value<int>? totalCorrectAnswers,
    Value<int>? dailyChallengesCompleted,
    Value<int?>? onboardedAt,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return PlayerProgressCompanion(
      id: id ?? this.id,
      nickname: nickname ?? this.nickname,
      avatarId: avatarId ?? this.avatarId,
      totalXp: totalXp ?? this.totalXp,
      coins: coins ?? this.coins,
      totalCorrectAnswers: totalCorrectAnswers ?? this.totalCorrectAnswers,
      dailyChallengesCompleted:
          dailyChallengesCompleted ?? this.dailyChallengesCompleted,
      onboardedAt: onboardedAt ?? this.onboardedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nickname.present) {
      map['nickname'] = Variable<String>(nickname.value);
    }
    if (avatarId.present) {
      map['avatar_id'] = Variable<String>(avatarId.value);
    }
    if (totalXp.present) {
      map['total_xp'] = Variable<int>(totalXp.value);
    }
    if (coins.present) {
      map['coins'] = Variable<int>(coins.value);
    }
    if (totalCorrectAnswers.present) {
      map['total_correct_answers'] = Variable<int>(totalCorrectAnswers.value);
    }
    if (dailyChallengesCompleted.present) {
      map['daily_challenges_completed'] = Variable<int>(
        dailyChallengesCompleted.value,
      );
    }
    if (onboardedAt.present) {
      map['onboarded_at'] = Variable<int>(onboardedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlayerProgressCompanion(')
          ..write('id: $id, ')
          ..write('nickname: $nickname, ')
          ..write('avatarId: $avatarId, ')
          ..write('totalXp: $totalXp, ')
          ..write('coins: $coins, ')
          ..write('totalCorrectAnswers: $totalCorrectAnswers, ')
          ..write('dailyChallengesCompleted: $dailyChallengesCompleted, ')
          ..write('onboardedAt: $onboardedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LevelProgressTable extends LevelProgress
    with TableInfo<$LevelProgressTable, DbLevelProgress> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LevelProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _levelIdMeta = const VerificationMeta(
    'levelId',
  );
  @override
  late final GeneratedColumn<String> levelId = GeneratedColumn<String>(
    'level_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bestCorrectMeta = const VerificationMeta(
    'bestCorrect',
  );
  @override
  late final GeneratedColumn<int> bestCorrect = GeneratedColumn<int>(
    'best_correct',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalQuestionsMeta = const VerificationMeta(
    'totalQuestions',
  );
  @override
  late final GeneratedColumn<int> totalQuestions = GeneratedColumn<int>(
    'total_questions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _starsMeta = const VerificationMeta('stars');
  @override
  late final GeneratedColumn<int> stars = GeneratedColumn<int>(
    'stars',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isUnlockedMeta = const VerificationMeta(
    'isUnlocked',
  );
  @override
  late final GeneratedColumn<bool> isUnlocked = GeneratedColumn<bool>(
    'is_unlocked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_unlocked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isCompletedMeta = const VerificationMeta(
    'isCompleted',
  );
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
    'is_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _firstCompletedAtMeta = const VerificationMeta(
    'firstCompletedAt',
  );
  @override
  late final GeneratedColumn<int> firstCompletedAt = GeneratedColumn<int>(
    'first_completed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastPlayedAtMeta = const VerificationMeta(
    'lastPlayedAt',
  );
  @override
  late final GeneratedColumn<int> lastPlayedAt = GeneratedColumn<int>(
    'last_played_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    levelId,
    bestCorrect,
    totalQuestions,
    stars,
    isUnlocked,
    isCompleted,
    attempts,
    firstCompletedAt,
    lastPlayedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'level_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbLevelProgress> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('level_id')) {
      context.handle(
        _levelIdMeta,
        levelId.isAcceptableOrUnknown(data['level_id']!, _levelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_levelIdMeta);
    }
    if (data.containsKey('best_correct')) {
      context.handle(
        _bestCorrectMeta,
        bestCorrect.isAcceptableOrUnknown(
          data['best_correct']!,
          _bestCorrectMeta,
        ),
      );
    }
    if (data.containsKey('total_questions')) {
      context.handle(
        _totalQuestionsMeta,
        totalQuestions.isAcceptableOrUnknown(
          data['total_questions']!,
          _totalQuestionsMeta,
        ),
      );
    }
    if (data.containsKey('stars')) {
      context.handle(
        _starsMeta,
        stars.isAcceptableOrUnknown(data['stars']!, _starsMeta),
      );
    }
    if (data.containsKey('is_unlocked')) {
      context.handle(
        _isUnlockedMeta,
        isUnlocked.isAcceptableOrUnknown(data['is_unlocked']!, _isUnlockedMeta),
      );
    }
    if (data.containsKey('is_completed')) {
      context.handle(
        _isCompletedMeta,
        isCompleted.isAcceptableOrUnknown(
          data['is_completed']!,
          _isCompletedMeta,
        ),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('first_completed_at')) {
      context.handle(
        _firstCompletedAtMeta,
        firstCompletedAt.isAcceptableOrUnknown(
          data['first_completed_at']!,
          _firstCompletedAtMeta,
        ),
      );
    }
    if (data.containsKey('last_played_at')) {
      context.handle(
        _lastPlayedAtMeta,
        lastPlayedAt.isAcceptableOrUnknown(
          data['last_played_at']!,
          _lastPlayedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {levelId};
  @override
  DbLevelProgress map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbLevelProgress(
      levelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level_id'],
      )!,
      bestCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}best_correct'],
      )!,
      totalQuestions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_questions'],
      )!,
      stars: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stars'],
      )!,
      isUnlocked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_unlocked'],
      )!,
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_completed'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      firstCompletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_completed_at'],
      ),
      lastPlayedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_played_at'],
      ),
    );
  }

  @override
  $LevelProgressTable createAlias(String alias) {
    return $LevelProgressTable(attachedDatabase, alias);
  }
}

class DbLevelProgress extends DataClass implements Insertable<DbLevelProgress> {
  final String levelId;
  final int bestCorrect;
  final int totalQuestions;
  final int stars;
  final bool isUnlocked;
  final bool isCompleted;
  final int attempts;
  final int? firstCompletedAt;
  final int? lastPlayedAt;
  const DbLevelProgress({
    required this.levelId,
    required this.bestCorrect,
    required this.totalQuestions,
    required this.stars,
    required this.isUnlocked,
    required this.isCompleted,
    required this.attempts,
    this.firstCompletedAt,
    this.lastPlayedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['level_id'] = Variable<String>(levelId);
    map['best_correct'] = Variable<int>(bestCorrect);
    map['total_questions'] = Variable<int>(totalQuestions);
    map['stars'] = Variable<int>(stars);
    map['is_unlocked'] = Variable<bool>(isUnlocked);
    map['is_completed'] = Variable<bool>(isCompleted);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || firstCompletedAt != null) {
      map['first_completed_at'] = Variable<int>(firstCompletedAt);
    }
    if (!nullToAbsent || lastPlayedAt != null) {
      map['last_played_at'] = Variable<int>(lastPlayedAt);
    }
    return map;
  }

  LevelProgressCompanion toCompanion(bool nullToAbsent) {
    return LevelProgressCompanion(
      levelId: Value(levelId),
      bestCorrect: Value(bestCorrect),
      totalQuestions: Value(totalQuestions),
      stars: Value(stars),
      isUnlocked: Value(isUnlocked),
      isCompleted: Value(isCompleted),
      attempts: Value(attempts),
      firstCompletedAt: firstCompletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(firstCompletedAt),
      lastPlayedAt: lastPlayedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPlayedAt),
    );
  }

  factory DbLevelProgress.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbLevelProgress(
      levelId: serializer.fromJson<String>(json['levelId']),
      bestCorrect: serializer.fromJson<int>(json['bestCorrect']),
      totalQuestions: serializer.fromJson<int>(json['totalQuestions']),
      stars: serializer.fromJson<int>(json['stars']),
      isUnlocked: serializer.fromJson<bool>(json['isUnlocked']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      attempts: serializer.fromJson<int>(json['attempts']),
      firstCompletedAt: serializer.fromJson<int?>(json['firstCompletedAt']),
      lastPlayedAt: serializer.fromJson<int?>(json['lastPlayedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'levelId': serializer.toJson<String>(levelId),
      'bestCorrect': serializer.toJson<int>(bestCorrect),
      'totalQuestions': serializer.toJson<int>(totalQuestions),
      'stars': serializer.toJson<int>(stars),
      'isUnlocked': serializer.toJson<bool>(isUnlocked),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'attempts': serializer.toJson<int>(attempts),
      'firstCompletedAt': serializer.toJson<int?>(firstCompletedAt),
      'lastPlayedAt': serializer.toJson<int?>(lastPlayedAt),
    };
  }

  DbLevelProgress copyWith({
    String? levelId,
    int? bestCorrect,
    int? totalQuestions,
    int? stars,
    bool? isUnlocked,
    bool? isCompleted,
    int? attempts,
    Value<int?> firstCompletedAt = const Value.absent(),
    Value<int?> lastPlayedAt = const Value.absent(),
  }) => DbLevelProgress(
    levelId: levelId ?? this.levelId,
    bestCorrect: bestCorrect ?? this.bestCorrect,
    totalQuestions: totalQuestions ?? this.totalQuestions,
    stars: stars ?? this.stars,
    isUnlocked: isUnlocked ?? this.isUnlocked,
    isCompleted: isCompleted ?? this.isCompleted,
    attempts: attempts ?? this.attempts,
    firstCompletedAt: firstCompletedAt.present
        ? firstCompletedAt.value
        : this.firstCompletedAt,
    lastPlayedAt: lastPlayedAt.present ? lastPlayedAt.value : this.lastPlayedAt,
  );
  DbLevelProgress copyWithCompanion(LevelProgressCompanion data) {
    return DbLevelProgress(
      levelId: data.levelId.present ? data.levelId.value : this.levelId,
      bestCorrect: data.bestCorrect.present
          ? data.bestCorrect.value
          : this.bestCorrect,
      totalQuestions: data.totalQuestions.present
          ? data.totalQuestions.value
          : this.totalQuestions,
      stars: data.stars.present ? data.stars.value : this.stars,
      isUnlocked: data.isUnlocked.present
          ? data.isUnlocked.value
          : this.isUnlocked,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      firstCompletedAt: data.firstCompletedAt.present
          ? data.firstCompletedAt.value
          : this.firstCompletedAt,
      lastPlayedAt: data.lastPlayedAt.present
          ? data.lastPlayedAt.value
          : this.lastPlayedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbLevelProgress(')
          ..write('levelId: $levelId, ')
          ..write('bestCorrect: $bestCorrect, ')
          ..write('totalQuestions: $totalQuestions, ')
          ..write('stars: $stars, ')
          ..write('isUnlocked: $isUnlocked, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('attempts: $attempts, ')
          ..write('firstCompletedAt: $firstCompletedAt, ')
          ..write('lastPlayedAt: $lastPlayedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    levelId,
    bestCorrect,
    totalQuestions,
    stars,
    isUnlocked,
    isCompleted,
    attempts,
    firstCompletedAt,
    lastPlayedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbLevelProgress &&
          other.levelId == this.levelId &&
          other.bestCorrect == this.bestCorrect &&
          other.totalQuestions == this.totalQuestions &&
          other.stars == this.stars &&
          other.isUnlocked == this.isUnlocked &&
          other.isCompleted == this.isCompleted &&
          other.attempts == this.attempts &&
          other.firstCompletedAt == this.firstCompletedAt &&
          other.lastPlayedAt == this.lastPlayedAt);
}

class LevelProgressCompanion extends UpdateCompanion<DbLevelProgress> {
  final Value<String> levelId;
  final Value<int> bestCorrect;
  final Value<int> totalQuestions;
  final Value<int> stars;
  final Value<bool> isUnlocked;
  final Value<bool> isCompleted;
  final Value<int> attempts;
  final Value<int?> firstCompletedAt;
  final Value<int?> lastPlayedAt;
  final Value<int> rowid;
  const LevelProgressCompanion({
    this.levelId = const Value.absent(),
    this.bestCorrect = const Value.absent(),
    this.totalQuestions = const Value.absent(),
    this.stars = const Value.absent(),
    this.isUnlocked = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.attempts = const Value.absent(),
    this.firstCompletedAt = const Value.absent(),
    this.lastPlayedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LevelProgressCompanion.insert({
    required String levelId,
    this.bestCorrect = const Value.absent(),
    this.totalQuestions = const Value.absent(),
    this.stars = const Value.absent(),
    this.isUnlocked = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.attempts = const Value.absent(),
    this.firstCompletedAt = const Value.absent(),
    this.lastPlayedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : levelId = Value(levelId);
  static Insertable<DbLevelProgress> custom({
    Expression<String>? levelId,
    Expression<int>? bestCorrect,
    Expression<int>? totalQuestions,
    Expression<int>? stars,
    Expression<bool>? isUnlocked,
    Expression<bool>? isCompleted,
    Expression<int>? attempts,
    Expression<int>? firstCompletedAt,
    Expression<int>? lastPlayedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (levelId != null) 'level_id': levelId,
      if (bestCorrect != null) 'best_correct': bestCorrect,
      if (totalQuestions != null) 'total_questions': totalQuestions,
      if (stars != null) 'stars': stars,
      if (isUnlocked != null) 'is_unlocked': isUnlocked,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (attempts != null) 'attempts': attempts,
      if (firstCompletedAt != null) 'first_completed_at': firstCompletedAt,
      if (lastPlayedAt != null) 'last_played_at': lastPlayedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LevelProgressCompanion copyWith({
    Value<String>? levelId,
    Value<int>? bestCorrect,
    Value<int>? totalQuestions,
    Value<int>? stars,
    Value<bool>? isUnlocked,
    Value<bool>? isCompleted,
    Value<int>? attempts,
    Value<int?>? firstCompletedAt,
    Value<int?>? lastPlayedAt,
    Value<int>? rowid,
  }) {
    return LevelProgressCompanion(
      levelId: levelId ?? this.levelId,
      bestCorrect: bestCorrect ?? this.bestCorrect,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      stars: stars ?? this.stars,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      isCompleted: isCompleted ?? this.isCompleted,
      attempts: attempts ?? this.attempts,
      firstCompletedAt: firstCompletedAt ?? this.firstCompletedAt,
      lastPlayedAt: lastPlayedAt ?? this.lastPlayedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (levelId.present) {
      map['level_id'] = Variable<String>(levelId.value);
    }
    if (bestCorrect.present) {
      map['best_correct'] = Variable<int>(bestCorrect.value);
    }
    if (totalQuestions.present) {
      map['total_questions'] = Variable<int>(totalQuestions.value);
    }
    if (stars.present) {
      map['stars'] = Variable<int>(stars.value);
    }
    if (isUnlocked.present) {
      map['is_unlocked'] = Variable<bool>(isUnlocked.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (firstCompletedAt.present) {
      map['first_completed_at'] = Variable<int>(firstCompletedAt.value);
    }
    if (lastPlayedAt.present) {
      map['last_played_at'] = Variable<int>(lastPlayedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LevelProgressCompanion(')
          ..write('levelId: $levelId, ')
          ..write('bestCorrect: $bestCorrect, ')
          ..write('totalQuestions: $totalQuestions, ')
          ..write('stars: $stars, ')
          ..write('isUnlocked: $isUnlocked, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('attempts: $attempts, ')
          ..write('firstCompletedAt: $firstCompletedAt, ')
          ..write('lastPlayedAt: $lastPlayedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RewardLedgerTable extends RewardLedger
    with TableInfo<$RewardLedgerTable, DbRewardLedger> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RewardLedgerTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  @override
  late final GeneratedColumn<String> transactionId = GeneratedColumn<String>(
    'transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta(
    'idempotencyKey',
  );
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _xpAmountMeta = const VerificationMeta(
    'xpAmount',
  );
  @override
  late final GeneratedColumn<int> xpAmount = GeneratedColumn<int>(
    'xp_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _coinAmountMeta = const VerificationMeta(
    'coinAmount',
  );
  @override
  late final GeneratedColumn<int> coinAmount = GeneratedColumn<int>(
    'coin_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    transactionId,
    idempotencyKey,
    sourceType,
    sourceId,
    xpAmount,
    coinAmount,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reward_ledger';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbRewardLedger> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionIdMeta);
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(
          data['idempotency_key']!,
          _idempotencyKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceTypeMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('xp_amount')) {
      context.handle(
        _xpAmountMeta,
        xpAmount.isAcceptableOrUnknown(data['xp_amount']!, _xpAmountMeta),
      );
    } else if (isInserting) {
      context.missing(_xpAmountMeta);
    }
    if (data.containsKey('coin_amount')) {
      context.handle(
        _coinAmountMeta,
        coinAmount.isAcceptableOrUnknown(data['coin_amount']!, _coinAmountMeta),
      );
    } else if (isInserting) {
      context.missing(_coinAmountMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {transactionId};
  @override
  DbRewardLedger map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbRewardLedger(
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transaction_id'],
      )!,
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      xpAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}xp_amount'],
      )!,
      coinAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}coin_amount'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $RewardLedgerTable createAlias(String alias) {
    return $RewardLedgerTable(attachedDatabase, alias);
  }
}

class DbRewardLedger extends DataClass implements Insertable<DbRewardLedger> {
  final String transactionId;
  final String idempotencyKey;
  final String sourceType;
  final String sourceId;
  final int xpAmount;
  final int coinAmount;
  final int createdAt;
  const DbRewardLedger({
    required this.transactionId,
    required this.idempotencyKey,
    required this.sourceType,
    required this.sourceId,
    required this.xpAmount,
    required this.coinAmount,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['transaction_id'] = Variable<String>(transactionId);
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    map['source_type'] = Variable<String>(sourceType);
    map['source_id'] = Variable<String>(sourceId);
    map['xp_amount'] = Variable<int>(xpAmount);
    map['coin_amount'] = Variable<int>(coinAmount);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  RewardLedgerCompanion toCompanion(bool nullToAbsent) {
    return RewardLedgerCompanion(
      transactionId: Value(transactionId),
      idempotencyKey: Value(idempotencyKey),
      sourceType: Value(sourceType),
      sourceId: Value(sourceId),
      xpAmount: Value(xpAmount),
      coinAmount: Value(coinAmount),
      createdAt: Value(createdAt),
    );
  }

  factory DbRewardLedger.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbRewardLedger(
      transactionId: serializer.fromJson<String>(json['transactionId']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      sourceType: serializer.fromJson<String>(json['sourceType']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      xpAmount: serializer.fromJson<int>(json['xpAmount']),
      coinAmount: serializer.fromJson<int>(json['coinAmount']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'transactionId': serializer.toJson<String>(transactionId),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'sourceType': serializer.toJson<String>(sourceType),
      'sourceId': serializer.toJson<String>(sourceId),
      'xpAmount': serializer.toJson<int>(xpAmount),
      'coinAmount': serializer.toJson<int>(coinAmount),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  DbRewardLedger copyWith({
    String? transactionId,
    String? idempotencyKey,
    String? sourceType,
    String? sourceId,
    int? xpAmount,
    int? coinAmount,
    int? createdAt,
  }) => DbRewardLedger(
    transactionId: transactionId ?? this.transactionId,
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    sourceType: sourceType ?? this.sourceType,
    sourceId: sourceId ?? this.sourceId,
    xpAmount: xpAmount ?? this.xpAmount,
    coinAmount: coinAmount ?? this.coinAmount,
    createdAt: createdAt ?? this.createdAt,
  );
  DbRewardLedger copyWithCompanion(RewardLedgerCompanion data) {
    return DbRewardLedger(
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      xpAmount: data.xpAmount.present ? data.xpAmount.value : this.xpAmount,
      coinAmount: data.coinAmount.present
          ? data.coinAmount.value
          : this.coinAmount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbRewardLedger(')
          ..write('transactionId: $transactionId, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('xpAmount: $xpAmount, ')
          ..write('coinAmount: $coinAmount, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    transactionId,
    idempotencyKey,
    sourceType,
    sourceId,
    xpAmount,
    coinAmount,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbRewardLedger &&
          other.transactionId == this.transactionId &&
          other.idempotencyKey == this.idempotencyKey &&
          other.sourceType == this.sourceType &&
          other.sourceId == this.sourceId &&
          other.xpAmount == this.xpAmount &&
          other.coinAmount == this.coinAmount &&
          other.createdAt == this.createdAt);
}

class RewardLedgerCompanion extends UpdateCompanion<DbRewardLedger> {
  final Value<String> transactionId;
  final Value<String> idempotencyKey;
  final Value<String> sourceType;
  final Value<String> sourceId;
  final Value<int> xpAmount;
  final Value<int> coinAmount;
  final Value<int> createdAt;
  final Value<int> rowid;
  const RewardLedgerCompanion({
    this.transactionId = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.xpAmount = const Value.absent(),
    this.coinAmount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RewardLedgerCompanion.insert({
    required String transactionId,
    required String idempotencyKey,
    required String sourceType,
    required String sourceId,
    required int xpAmount,
    required int coinAmount,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : transactionId = Value(transactionId),
       idempotencyKey = Value(idempotencyKey),
       sourceType = Value(sourceType),
       sourceId = Value(sourceId),
       xpAmount = Value(xpAmount),
       coinAmount = Value(coinAmount),
       createdAt = Value(createdAt);
  static Insertable<DbRewardLedger> custom({
    Expression<String>? transactionId,
    Expression<String>? idempotencyKey,
    Expression<String>? sourceType,
    Expression<String>? sourceId,
    Expression<int>? xpAmount,
    Expression<int>? coinAmount,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (transactionId != null) 'transaction_id': transactionId,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (sourceType != null) 'source_type': sourceType,
      if (sourceId != null) 'source_id': sourceId,
      if (xpAmount != null) 'xp_amount': xpAmount,
      if (coinAmount != null) 'coin_amount': coinAmount,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RewardLedgerCompanion copyWith({
    Value<String>? transactionId,
    Value<String>? idempotencyKey,
    Value<String>? sourceType,
    Value<String>? sourceId,
    Value<int>? xpAmount,
    Value<int>? coinAmount,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return RewardLedgerCompanion(
      transactionId: transactionId ?? this.transactionId,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      sourceType: sourceType ?? this.sourceType,
      sourceId: sourceId ?? this.sourceId,
      xpAmount: xpAmount ?? this.xpAmount,
      coinAmount: coinAmount ?? this.coinAmount,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (transactionId.present) {
      map['transaction_id'] = Variable<String>(transactionId.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (xpAmount.present) {
      map['xp_amount'] = Variable<int>(xpAmount.value);
    }
    if (coinAmount.present) {
      map['coin_amount'] = Variable<int>(coinAmount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RewardLedgerCompanion(')
          ..write('transactionId: $transactionId, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('xpAmount: $xpAmount, ')
          ..write('coinAmount: $coinAmount, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $QuizSessionsTable extends QuizSessions
    with TableInfo<$QuizSessionsTable, DbQuizSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuizSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelIdMeta = const VerificationMeta(
    'levelId',
  );
  @override
  late final GeneratedColumn<String> levelId = GeneratedColumn<String>(
    'level_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateKeyMeta = const VerificationMeta(
    'dateKey',
  );
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
    'date_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _questionIdsMeta = const VerificationMeta(
    'questionIds',
  );
  @override
  late final GeneratedColumn<String> questionIds = GeneratedColumn<String>(
    'question_ids',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _optionOrderMeta = const VerificationMeta(
    'optionOrder',
  );
  @override
  late final GeneratedColumn<String> optionOrder = GeneratedColumn<String>(
    'option_order',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<int> completedAt = GeneratedColumn<int>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contentVersionMeta = const VerificationMeta(
    'contentVersion',
  );
  @override
  late final GeneratedColumn<int> contentVersion = GeneratedColumn<int>(
    'content_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resultJsonMeta = const VerificationMeta(
    'resultJson',
  );
  @override
  late final GeneratedColumn<String> resultJson = GeneratedColumn<String>(
    'result_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    sessionId,
    kind,
    levelId,
    dateKey,
    questionIds,
    optionOrder,
    status,
    startedAt,
    completedAt,
    contentVersion,
    resultJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quiz_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbQuizSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('level_id')) {
      context.handle(
        _levelIdMeta,
        levelId.isAcceptableOrUnknown(data['level_id']!, _levelIdMeta),
      );
    }
    if (data.containsKey('date_key')) {
      context.handle(
        _dateKeyMeta,
        dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta),
      );
    }
    if (data.containsKey('question_ids')) {
      context.handle(
        _questionIdsMeta,
        questionIds.isAcceptableOrUnknown(
          data['question_ids']!,
          _questionIdsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionIdsMeta);
    }
    if (data.containsKey('option_order')) {
      context.handle(
        _optionOrderMeta,
        optionOrder.isAcceptableOrUnknown(
          data['option_order']!,
          _optionOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_optionOrderMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('content_version')) {
      context.handle(
        _contentVersionMeta,
        contentVersion.isAcceptableOrUnknown(
          data['content_version']!,
          _contentVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentVersionMeta);
    }
    if (data.containsKey('result_json')) {
      context.handle(
        _resultJsonMeta,
        resultJson.isAcceptableOrUnknown(data['result_json']!, _resultJsonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sessionId};
  @override
  DbQuizSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbQuizSession(
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      levelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level_id'],
      ),
      dateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_key'],
      ),
      questionIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_ids'],
      )!,
      optionOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}option_order'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at'],
      ),
      contentVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}content_version'],
      )!,
      resultJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result_json'],
      ),
    );
  }

  @override
  $QuizSessionsTable createAlias(String alias) {
    return $QuizSessionsTable(attachedDatabase, alias);
  }
}

class DbQuizSession extends DataClass implements Insertable<DbQuizSession> {
  final String sessionId;
  final String kind;
  final String? levelId;
  final String? dateKey;
  final String questionIds;
  final String optionOrder;
  final String status;
  final int startedAt;
  final int? completedAt;
  final int contentVersion;
  final String? resultJson;
  const DbQuizSession({
    required this.sessionId,
    required this.kind,
    this.levelId,
    this.dateKey,
    required this.questionIds,
    required this.optionOrder,
    required this.status,
    required this.startedAt,
    this.completedAt,
    required this.contentVersion,
    this.resultJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_id'] = Variable<String>(sessionId);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || levelId != null) {
      map['level_id'] = Variable<String>(levelId);
    }
    if (!nullToAbsent || dateKey != null) {
      map['date_key'] = Variable<String>(dateKey);
    }
    map['question_ids'] = Variable<String>(questionIds);
    map['option_order'] = Variable<String>(optionOrder);
    map['status'] = Variable<String>(status);
    map['started_at'] = Variable<int>(startedAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<int>(completedAt);
    }
    map['content_version'] = Variable<int>(contentVersion);
    if (!nullToAbsent || resultJson != null) {
      map['result_json'] = Variable<String>(resultJson);
    }
    return map;
  }

  QuizSessionsCompanion toCompanion(bool nullToAbsent) {
    return QuizSessionsCompanion(
      sessionId: Value(sessionId),
      kind: Value(kind),
      levelId: levelId == null && nullToAbsent
          ? const Value.absent()
          : Value(levelId),
      dateKey: dateKey == null && nullToAbsent
          ? const Value.absent()
          : Value(dateKey),
      questionIds: Value(questionIds),
      optionOrder: Value(optionOrder),
      status: Value(status),
      startedAt: Value(startedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      contentVersion: Value(contentVersion),
      resultJson: resultJson == null && nullToAbsent
          ? const Value.absent()
          : Value(resultJson),
    );
  }

  factory DbQuizSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbQuizSession(
      sessionId: serializer.fromJson<String>(json['sessionId']),
      kind: serializer.fromJson<String>(json['kind']),
      levelId: serializer.fromJson<String?>(json['levelId']),
      dateKey: serializer.fromJson<String?>(json['dateKey']),
      questionIds: serializer.fromJson<String>(json['questionIds']),
      optionOrder: serializer.fromJson<String>(json['optionOrder']),
      status: serializer.fromJson<String>(json['status']),
      startedAt: serializer.fromJson<int>(json['startedAt']),
      completedAt: serializer.fromJson<int?>(json['completedAt']),
      contentVersion: serializer.fromJson<int>(json['contentVersion']),
      resultJson: serializer.fromJson<String?>(json['resultJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionId': serializer.toJson<String>(sessionId),
      'kind': serializer.toJson<String>(kind),
      'levelId': serializer.toJson<String?>(levelId),
      'dateKey': serializer.toJson<String?>(dateKey),
      'questionIds': serializer.toJson<String>(questionIds),
      'optionOrder': serializer.toJson<String>(optionOrder),
      'status': serializer.toJson<String>(status),
      'startedAt': serializer.toJson<int>(startedAt),
      'completedAt': serializer.toJson<int?>(completedAt),
      'contentVersion': serializer.toJson<int>(contentVersion),
      'resultJson': serializer.toJson<String?>(resultJson),
    };
  }

  DbQuizSession copyWith({
    String? sessionId,
    String? kind,
    Value<String?> levelId = const Value.absent(),
    Value<String?> dateKey = const Value.absent(),
    String? questionIds,
    String? optionOrder,
    String? status,
    int? startedAt,
    Value<int?> completedAt = const Value.absent(),
    int? contentVersion,
    Value<String?> resultJson = const Value.absent(),
  }) => DbQuizSession(
    sessionId: sessionId ?? this.sessionId,
    kind: kind ?? this.kind,
    levelId: levelId.present ? levelId.value : this.levelId,
    dateKey: dateKey.present ? dateKey.value : this.dateKey,
    questionIds: questionIds ?? this.questionIds,
    optionOrder: optionOrder ?? this.optionOrder,
    status: status ?? this.status,
    startedAt: startedAt ?? this.startedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    contentVersion: contentVersion ?? this.contentVersion,
    resultJson: resultJson.present ? resultJson.value : this.resultJson,
  );
  DbQuizSession copyWithCompanion(QuizSessionsCompanion data) {
    return DbQuizSession(
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      kind: data.kind.present ? data.kind.value : this.kind,
      levelId: data.levelId.present ? data.levelId.value : this.levelId,
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      questionIds: data.questionIds.present
          ? data.questionIds.value
          : this.questionIds,
      optionOrder: data.optionOrder.present
          ? data.optionOrder.value
          : this.optionOrder,
      status: data.status.present ? data.status.value : this.status,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      contentVersion: data.contentVersion.present
          ? data.contentVersion.value
          : this.contentVersion,
      resultJson: data.resultJson.present
          ? data.resultJson.value
          : this.resultJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbQuizSession(')
          ..write('sessionId: $sessionId, ')
          ..write('kind: $kind, ')
          ..write('levelId: $levelId, ')
          ..write('dateKey: $dateKey, ')
          ..write('questionIds: $questionIds, ')
          ..write('optionOrder: $optionOrder, ')
          ..write('status: $status, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('contentVersion: $contentVersion, ')
          ..write('resultJson: $resultJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    sessionId,
    kind,
    levelId,
    dateKey,
    questionIds,
    optionOrder,
    status,
    startedAt,
    completedAt,
    contentVersion,
    resultJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbQuizSession &&
          other.sessionId == this.sessionId &&
          other.kind == this.kind &&
          other.levelId == this.levelId &&
          other.dateKey == this.dateKey &&
          other.questionIds == this.questionIds &&
          other.optionOrder == this.optionOrder &&
          other.status == this.status &&
          other.startedAt == this.startedAt &&
          other.completedAt == this.completedAt &&
          other.contentVersion == this.contentVersion &&
          other.resultJson == this.resultJson);
}

class QuizSessionsCompanion extends UpdateCompanion<DbQuizSession> {
  final Value<String> sessionId;
  final Value<String> kind;
  final Value<String?> levelId;
  final Value<String?> dateKey;
  final Value<String> questionIds;
  final Value<String> optionOrder;
  final Value<String> status;
  final Value<int> startedAt;
  final Value<int?> completedAt;
  final Value<int> contentVersion;
  final Value<String?> resultJson;
  final Value<int> rowid;
  const QuizSessionsCompanion({
    this.sessionId = const Value.absent(),
    this.kind = const Value.absent(),
    this.levelId = const Value.absent(),
    this.dateKey = const Value.absent(),
    this.questionIds = const Value.absent(),
    this.optionOrder = const Value.absent(),
    this.status = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.contentVersion = const Value.absent(),
    this.resultJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuizSessionsCompanion.insert({
    required String sessionId,
    required String kind,
    this.levelId = const Value.absent(),
    this.dateKey = const Value.absent(),
    required String questionIds,
    required String optionOrder,
    required String status,
    required int startedAt,
    this.completedAt = const Value.absent(),
    required int contentVersion,
    this.resultJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : sessionId = Value(sessionId),
       kind = Value(kind),
       questionIds = Value(questionIds),
       optionOrder = Value(optionOrder),
       status = Value(status),
       startedAt = Value(startedAt),
       contentVersion = Value(contentVersion);
  static Insertable<DbQuizSession> custom({
    Expression<String>? sessionId,
    Expression<String>? kind,
    Expression<String>? levelId,
    Expression<String>? dateKey,
    Expression<String>? questionIds,
    Expression<String>? optionOrder,
    Expression<String>? status,
    Expression<int>? startedAt,
    Expression<int>? completedAt,
    Expression<int>? contentVersion,
    Expression<String>? resultJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sessionId != null) 'session_id': sessionId,
      if (kind != null) 'kind': kind,
      if (levelId != null) 'level_id': levelId,
      if (dateKey != null) 'date_key': dateKey,
      if (questionIds != null) 'question_ids': questionIds,
      if (optionOrder != null) 'option_order': optionOrder,
      if (status != null) 'status': status,
      if (startedAt != null) 'started_at': startedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (contentVersion != null) 'content_version': contentVersion,
      if (resultJson != null) 'result_json': resultJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuizSessionsCompanion copyWith({
    Value<String>? sessionId,
    Value<String>? kind,
    Value<String?>? levelId,
    Value<String?>? dateKey,
    Value<String>? questionIds,
    Value<String>? optionOrder,
    Value<String>? status,
    Value<int>? startedAt,
    Value<int?>? completedAt,
    Value<int>? contentVersion,
    Value<String?>? resultJson,
    Value<int>? rowid,
  }) {
    return QuizSessionsCompanion(
      sessionId: sessionId ?? this.sessionId,
      kind: kind ?? this.kind,
      levelId: levelId ?? this.levelId,
      dateKey: dateKey ?? this.dateKey,
      questionIds: questionIds ?? this.questionIds,
      optionOrder: optionOrder ?? this.optionOrder,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      contentVersion: contentVersion ?? this.contentVersion,
      resultJson: resultJson ?? this.resultJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (levelId.present) {
      map['level_id'] = Variable<String>(levelId.value);
    }
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (questionIds.present) {
      map['question_ids'] = Variable<String>(questionIds.value);
    }
    if (optionOrder.present) {
      map['option_order'] = Variable<String>(optionOrder.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<int>(completedAt.value);
    }
    if (contentVersion.present) {
      map['content_version'] = Variable<int>(contentVersion.value);
    }
    if (resultJson.present) {
      map['result_json'] = Variable<String>(resultJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuizSessionsCompanion(')
          ..write('sessionId: $sessionId, ')
          ..write('kind: $kind, ')
          ..write('levelId: $levelId, ')
          ..write('dateKey: $dateKey, ')
          ..write('questionIds: $questionIds, ')
          ..write('optionOrder: $optionOrder, ')
          ..write('status: $status, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('contentVersion: $contentVersion, ')
          ..write('resultJson: $resultJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionAnswersTable extends SessionAnswers
    with TableInfo<$SessionAnswersTable, DbSessionAnswer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionAnswersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES quiz_sessions (session_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  @override
  late final GeneratedColumn<String> questionId = GeneratedColumn<String>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _selectedOptionIdMeta = const VerificationMeta(
    'selectedOptionId',
  );
  @override
  late final GeneratedColumn<String> selectedOptionId = GeneratedColumn<String>(
    'selected_option_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isCorrectMeta = const VerificationMeta(
    'isCorrect',
  );
  @override
  late final GeneratedColumn<bool> isCorrect = GeneratedColumn<bool>(
    'is_correct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_correct" IN (0, 1))',
    ),
  );
  static const VerificationMeta _livesLostMeta = const VerificationMeta(
    'livesLost',
  );
  @override
  late final GeneratedColumn<int> livesLost = GeneratedColumn<int>(
    'lives_lost',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _outOfLivesMeta = const VerificationMeta(
    'outOfLives',
  );
  @override
  late final GeneratedColumn<bool> outOfLives = GeneratedColumn<bool>(
    'out_of_lives',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("out_of_lives" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _answeredAtMeta = const VerificationMeta(
    'answeredAt',
  );
  @override
  late final GeneratedColumn<int> answeredAt = GeneratedColumn<int>(
    'answered_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    sessionId,
    questionId,
    selectedOptionId,
    isCorrect,
    livesLost,
    outOfLives,
    answeredAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_answers';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbSessionAnswer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('selected_option_id')) {
      context.handle(
        _selectedOptionIdMeta,
        selectedOptionId.isAcceptableOrUnknown(
          data['selected_option_id']!,
          _selectedOptionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_selectedOptionIdMeta);
    }
    if (data.containsKey('is_correct')) {
      context.handle(
        _isCorrectMeta,
        isCorrect.isAcceptableOrUnknown(data['is_correct']!, _isCorrectMeta),
      );
    } else if (isInserting) {
      context.missing(_isCorrectMeta);
    }
    if (data.containsKey('lives_lost')) {
      context.handle(
        _livesLostMeta,
        livesLost.isAcceptableOrUnknown(data['lives_lost']!, _livesLostMeta),
      );
    }
    if (data.containsKey('out_of_lives')) {
      context.handle(
        _outOfLivesMeta,
        outOfLives.isAcceptableOrUnknown(
          data['out_of_lives']!,
          _outOfLivesMeta,
        ),
      );
    }
    if (data.containsKey('answered_at')) {
      context.handle(
        _answeredAtMeta,
        answeredAt.isAcceptableOrUnknown(data['answered_at']!, _answeredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_answeredAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sessionId, questionId};
  @override
  DbSessionAnswer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbSessionAnswer(
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_id'],
      )!,
      selectedOptionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}selected_option_id'],
      )!,
      isCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_correct'],
      )!,
      livesLost: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lives_lost'],
      )!,
      outOfLives: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}out_of_lives'],
      )!,
      answeredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}answered_at'],
      )!,
    );
  }

  @override
  $SessionAnswersTable createAlias(String alias) {
    return $SessionAnswersTable(attachedDatabase, alias);
  }
}

class DbSessionAnswer extends DataClass implements Insertable<DbSessionAnswer> {
  final String sessionId;
  final String questionId;
  final String selectedOptionId;
  final bool isCorrect;
  final int livesLost;
  final bool outOfLives;
  final int answeredAt;
  const DbSessionAnswer({
    required this.sessionId,
    required this.questionId,
    required this.selectedOptionId,
    required this.isCorrect,
    required this.livesLost,
    required this.outOfLives,
    required this.answeredAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_id'] = Variable<String>(sessionId);
    map['question_id'] = Variable<String>(questionId);
    map['selected_option_id'] = Variable<String>(selectedOptionId);
    map['is_correct'] = Variable<bool>(isCorrect);
    map['lives_lost'] = Variable<int>(livesLost);
    map['out_of_lives'] = Variable<bool>(outOfLives);
    map['answered_at'] = Variable<int>(answeredAt);
    return map;
  }

  SessionAnswersCompanion toCompanion(bool nullToAbsent) {
    return SessionAnswersCompanion(
      sessionId: Value(sessionId),
      questionId: Value(questionId),
      selectedOptionId: Value(selectedOptionId),
      isCorrect: Value(isCorrect),
      livesLost: Value(livesLost),
      outOfLives: Value(outOfLives),
      answeredAt: Value(answeredAt),
    );
  }

  factory DbSessionAnswer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbSessionAnswer(
      sessionId: serializer.fromJson<String>(json['sessionId']),
      questionId: serializer.fromJson<String>(json['questionId']),
      selectedOptionId: serializer.fromJson<String>(json['selectedOptionId']),
      isCorrect: serializer.fromJson<bool>(json['isCorrect']),
      livesLost: serializer.fromJson<int>(json['livesLost']),
      outOfLives: serializer.fromJson<bool>(json['outOfLives']),
      answeredAt: serializer.fromJson<int>(json['answeredAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionId': serializer.toJson<String>(sessionId),
      'questionId': serializer.toJson<String>(questionId),
      'selectedOptionId': serializer.toJson<String>(selectedOptionId),
      'isCorrect': serializer.toJson<bool>(isCorrect),
      'livesLost': serializer.toJson<int>(livesLost),
      'outOfLives': serializer.toJson<bool>(outOfLives),
      'answeredAt': serializer.toJson<int>(answeredAt),
    };
  }

  DbSessionAnswer copyWith({
    String? sessionId,
    String? questionId,
    String? selectedOptionId,
    bool? isCorrect,
    int? livesLost,
    bool? outOfLives,
    int? answeredAt,
  }) => DbSessionAnswer(
    sessionId: sessionId ?? this.sessionId,
    questionId: questionId ?? this.questionId,
    selectedOptionId: selectedOptionId ?? this.selectedOptionId,
    isCorrect: isCorrect ?? this.isCorrect,
    livesLost: livesLost ?? this.livesLost,
    outOfLives: outOfLives ?? this.outOfLives,
    answeredAt: answeredAt ?? this.answeredAt,
  );
  DbSessionAnswer copyWithCompanion(SessionAnswersCompanion data) {
    return DbSessionAnswer(
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      selectedOptionId: data.selectedOptionId.present
          ? data.selectedOptionId.value
          : this.selectedOptionId,
      isCorrect: data.isCorrect.present ? data.isCorrect.value : this.isCorrect,
      livesLost: data.livesLost.present ? data.livesLost.value : this.livesLost,
      outOfLives: data.outOfLives.present
          ? data.outOfLives.value
          : this.outOfLives,
      answeredAt: data.answeredAt.present
          ? data.answeredAt.value
          : this.answeredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbSessionAnswer(')
          ..write('sessionId: $sessionId, ')
          ..write('questionId: $questionId, ')
          ..write('selectedOptionId: $selectedOptionId, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('livesLost: $livesLost, ')
          ..write('outOfLives: $outOfLives, ')
          ..write('answeredAt: $answeredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    sessionId,
    questionId,
    selectedOptionId,
    isCorrect,
    livesLost,
    outOfLives,
    answeredAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbSessionAnswer &&
          other.sessionId == this.sessionId &&
          other.questionId == this.questionId &&
          other.selectedOptionId == this.selectedOptionId &&
          other.isCorrect == this.isCorrect &&
          other.livesLost == this.livesLost &&
          other.outOfLives == this.outOfLives &&
          other.answeredAt == this.answeredAt);
}

class SessionAnswersCompanion extends UpdateCompanion<DbSessionAnswer> {
  final Value<String> sessionId;
  final Value<String> questionId;
  final Value<String> selectedOptionId;
  final Value<bool> isCorrect;
  final Value<int> livesLost;
  final Value<bool> outOfLives;
  final Value<int> answeredAt;
  final Value<int> rowid;
  const SessionAnswersCompanion({
    this.sessionId = const Value.absent(),
    this.questionId = const Value.absent(),
    this.selectedOptionId = const Value.absent(),
    this.isCorrect = const Value.absent(),
    this.livesLost = const Value.absent(),
    this.outOfLives = const Value.absent(),
    this.answeredAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionAnswersCompanion.insert({
    required String sessionId,
    required String questionId,
    required String selectedOptionId,
    required bool isCorrect,
    this.livesLost = const Value.absent(),
    this.outOfLives = const Value.absent(),
    required int answeredAt,
    this.rowid = const Value.absent(),
  }) : sessionId = Value(sessionId),
       questionId = Value(questionId),
       selectedOptionId = Value(selectedOptionId),
       isCorrect = Value(isCorrect),
       answeredAt = Value(answeredAt);
  static Insertable<DbSessionAnswer> custom({
    Expression<String>? sessionId,
    Expression<String>? questionId,
    Expression<String>? selectedOptionId,
    Expression<bool>? isCorrect,
    Expression<int>? livesLost,
    Expression<bool>? outOfLives,
    Expression<int>? answeredAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sessionId != null) 'session_id': sessionId,
      if (questionId != null) 'question_id': questionId,
      if (selectedOptionId != null) 'selected_option_id': selectedOptionId,
      if (isCorrect != null) 'is_correct': isCorrect,
      if (livesLost != null) 'lives_lost': livesLost,
      if (outOfLives != null) 'out_of_lives': outOfLives,
      if (answeredAt != null) 'answered_at': answeredAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionAnswersCompanion copyWith({
    Value<String>? sessionId,
    Value<String>? questionId,
    Value<String>? selectedOptionId,
    Value<bool>? isCorrect,
    Value<int>? livesLost,
    Value<bool>? outOfLives,
    Value<int>? answeredAt,
    Value<int>? rowid,
  }) {
    return SessionAnswersCompanion(
      sessionId: sessionId ?? this.sessionId,
      questionId: questionId ?? this.questionId,
      selectedOptionId: selectedOptionId ?? this.selectedOptionId,
      isCorrect: isCorrect ?? this.isCorrect,
      livesLost: livesLost ?? this.livesLost,
      outOfLives: outOfLives ?? this.outOfLives,
      answeredAt: answeredAt ?? this.answeredAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (questionId.present) {
      map['question_id'] = Variable<String>(questionId.value);
    }
    if (selectedOptionId.present) {
      map['selected_option_id'] = Variable<String>(selectedOptionId.value);
    }
    if (isCorrect.present) {
      map['is_correct'] = Variable<bool>(isCorrect.value);
    }
    if (livesLost.present) {
      map['lives_lost'] = Variable<int>(livesLost.value);
    }
    if (outOfLives.present) {
      map['out_of_lives'] = Variable<bool>(outOfLives.value);
    }
    if (answeredAt.present) {
      map['answered_at'] = Variable<int>(answeredAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionAnswersCompanion(')
          ..write('sessionId: $sessionId, ')
          ..write('questionId: $questionId, ')
          ..write('selectedOptionId: $selectedOptionId, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('livesLost: $livesLost, ')
          ..write('outOfLives: $outOfLives, ')
          ..write('answeredAt: $answeredAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LivesTimerTable extends LivesTimer
    with TableInfo<$LivesTimerTable, DbLivesTimer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LivesTimerTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentLivesMeta = const VerificationMeta(
    'currentLives',
  );
  @override
  late final GeneratedColumn<int> currentLives = GeneratedColumn<int>(
    'current_lives',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _regenAnchorAtMeta = const VerificationMeta(
    'regenAnchorAt',
  );
  @override
  late final GeneratedColumn<int> regenAnchorAt = GeneratedColumn<int>(
    'regen_anchor_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    currentLives,
    regenAnchorAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lives_timer';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbLivesTimer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('current_lives')) {
      context.handle(
        _currentLivesMeta,
        currentLives.isAcceptableOrUnknown(
          data['current_lives']!,
          _currentLivesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currentLivesMeta);
    }
    if (data.containsKey('regen_anchor_at')) {
      context.handle(
        _regenAnchorAtMeta,
        regenAnchorAt.isAcceptableOrUnknown(
          data['regen_anchor_at']!,
          _regenAnchorAtMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbLivesTimer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbLivesTimer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      currentLives: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_lives'],
      )!,
      regenAnchorAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}regen_anchor_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LivesTimerTable createAlias(String alias) {
    return $LivesTimerTable(attachedDatabase, alias);
  }
}

class DbLivesTimer extends DataClass implements Insertable<DbLivesTimer> {
  final String id;
  final int currentLives;
  final int? regenAnchorAt;
  final int updatedAt;
  const DbLivesTimer({
    required this.id,
    required this.currentLives,
    this.regenAnchorAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['current_lives'] = Variable<int>(currentLives);
    if (!nullToAbsent || regenAnchorAt != null) {
      map['regen_anchor_at'] = Variable<int>(regenAnchorAt);
    }
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  LivesTimerCompanion toCompanion(bool nullToAbsent) {
    return LivesTimerCompanion(
      id: Value(id),
      currentLives: Value(currentLives),
      regenAnchorAt: regenAnchorAt == null && nullToAbsent
          ? const Value.absent()
          : Value(regenAnchorAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory DbLivesTimer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbLivesTimer(
      id: serializer.fromJson<String>(json['id']),
      currentLives: serializer.fromJson<int>(json['currentLives']),
      regenAnchorAt: serializer.fromJson<int?>(json['regenAnchorAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'currentLives': serializer.toJson<int>(currentLives),
      'regenAnchorAt': serializer.toJson<int?>(regenAnchorAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  DbLivesTimer copyWith({
    String? id,
    int? currentLives,
    Value<int?> regenAnchorAt = const Value.absent(),
    int? updatedAt,
  }) => DbLivesTimer(
    id: id ?? this.id,
    currentLives: currentLives ?? this.currentLives,
    regenAnchorAt: regenAnchorAt.present
        ? regenAnchorAt.value
        : this.regenAnchorAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DbLivesTimer copyWithCompanion(LivesTimerCompanion data) {
    return DbLivesTimer(
      id: data.id.present ? data.id.value : this.id,
      currentLives: data.currentLives.present
          ? data.currentLives.value
          : this.currentLives,
      regenAnchorAt: data.regenAnchorAt.present
          ? data.regenAnchorAt.value
          : this.regenAnchorAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbLivesTimer(')
          ..write('id: $id, ')
          ..write('currentLives: $currentLives, ')
          ..write('regenAnchorAt: $regenAnchorAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, currentLives, regenAnchorAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbLivesTimer &&
          other.id == this.id &&
          other.currentLives == this.currentLives &&
          other.regenAnchorAt == this.regenAnchorAt &&
          other.updatedAt == this.updatedAt);
}

class LivesTimerCompanion extends UpdateCompanion<DbLivesTimer> {
  final Value<String> id;
  final Value<int> currentLives;
  final Value<int?> regenAnchorAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const LivesTimerCompanion({
    this.id = const Value.absent(),
    this.currentLives = const Value.absent(),
    this.regenAnchorAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LivesTimerCompanion.insert({
    required String id,
    required int currentLives,
    this.regenAnchorAt = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       currentLives = Value(currentLives),
       updatedAt = Value(updatedAt);
  static Insertable<DbLivesTimer> custom({
    Expression<String>? id,
    Expression<int>? currentLives,
    Expression<int>? regenAnchorAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (currentLives != null) 'current_lives': currentLives,
      if (regenAnchorAt != null) 'regen_anchor_at': regenAnchorAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LivesTimerCompanion copyWith({
    Value<String>? id,
    Value<int>? currentLives,
    Value<int?>? regenAnchorAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return LivesTimerCompanion(
      id: id ?? this.id,
      currentLives: currentLives ?? this.currentLives,
      regenAnchorAt: regenAnchorAt ?? this.regenAnchorAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (currentLives.present) {
      map['current_lives'] = Variable<int>(currentLives.value);
    }
    if (regenAnchorAt.present) {
      map['regen_anchor_at'] = Variable<int>(regenAnchorAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LivesTimerCompanion(')
          ..write('id: $id, ')
          ..write('currentLives: $currentLives, ')
          ..write('regenAnchorAt: $regenAnchorAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StreakRecordTable extends StreakRecord
    with TableInfo<$StreakRecordTable, DbStreakRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StreakRecordTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentStreakMeta = const VerificationMeta(
    'currentStreak',
  );
  @override
  late final GeneratedColumn<int> currentStreak = GeneratedColumn<int>(
    'current_streak',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _longestStreakMeta = const VerificationMeta(
    'longestStreak',
  );
  @override
  late final GeneratedColumn<int> longestStreak = GeneratedColumn<int>(
    'longest_streak',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastCompletedDateMeta = const VerificationMeta(
    'lastCompletedDate',
  );
  @override
  late final GeneratedColumn<String> lastCompletedDate =
      GeneratedColumn<String>(
        'last_completed_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _runStartDateMeta = const VerificationMeta(
    'runStartDate',
  );
  @override
  late final GeneratedColumn<String> runStartDate = GeneratedColumn<String>(
    'run_start_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    currentStreak,
    longestStreak,
    lastCompletedDate,
    runStartDate,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'streak_record';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbStreakRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('current_streak')) {
      context.handle(
        _currentStreakMeta,
        currentStreak.isAcceptableOrUnknown(
          data['current_streak']!,
          _currentStreakMeta,
        ),
      );
    }
    if (data.containsKey('longest_streak')) {
      context.handle(
        _longestStreakMeta,
        longestStreak.isAcceptableOrUnknown(
          data['longest_streak']!,
          _longestStreakMeta,
        ),
      );
    }
    if (data.containsKey('last_completed_date')) {
      context.handle(
        _lastCompletedDateMeta,
        lastCompletedDate.isAcceptableOrUnknown(
          data['last_completed_date']!,
          _lastCompletedDateMeta,
        ),
      );
    }
    if (data.containsKey('run_start_date')) {
      context.handle(
        _runStartDateMeta,
        runStartDate.isAcceptableOrUnknown(
          data['run_start_date']!,
          _runStartDateMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbStreakRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbStreakRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      currentStreak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_streak'],
      )!,
      longestStreak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}longest_streak'],
      )!,
      lastCompletedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_completed_date'],
      ),
      runStartDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}run_start_date'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $StreakRecordTable createAlias(String alias) {
    return $StreakRecordTable(attachedDatabase, alias);
  }
}

class DbStreakRecord extends DataClass implements Insertable<DbStreakRecord> {
  final String id;
  final int currentStreak;
  final int longestStreak;
  final String? lastCompletedDate;
  final String? runStartDate;
  final int updatedAt;
  const DbStreakRecord({
    required this.id,
    required this.currentStreak,
    required this.longestStreak,
    this.lastCompletedDate,
    this.runStartDate,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['current_streak'] = Variable<int>(currentStreak);
    map['longest_streak'] = Variable<int>(longestStreak);
    if (!nullToAbsent || lastCompletedDate != null) {
      map['last_completed_date'] = Variable<String>(lastCompletedDate);
    }
    if (!nullToAbsent || runStartDate != null) {
      map['run_start_date'] = Variable<String>(runStartDate);
    }
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  StreakRecordCompanion toCompanion(bool nullToAbsent) {
    return StreakRecordCompanion(
      id: Value(id),
      currentStreak: Value(currentStreak),
      longestStreak: Value(longestStreak),
      lastCompletedDate: lastCompletedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastCompletedDate),
      runStartDate: runStartDate == null && nullToAbsent
          ? const Value.absent()
          : Value(runStartDate),
      updatedAt: Value(updatedAt),
    );
  }

  factory DbStreakRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbStreakRecord(
      id: serializer.fromJson<String>(json['id']),
      currentStreak: serializer.fromJson<int>(json['currentStreak']),
      longestStreak: serializer.fromJson<int>(json['longestStreak']),
      lastCompletedDate: serializer.fromJson<String?>(
        json['lastCompletedDate'],
      ),
      runStartDate: serializer.fromJson<String?>(json['runStartDate']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'currentStreak': serializer.toJson<int>(currentStreak),
      'longestStreak': serializer.toJson<int>(longestStreak),
      'lastCompletedDate': serializer.toJson<String?>(lastCompletedDate),
      'runStartDate': serializer.toJson<String?>(runStartDate),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  DbStreakRecord copyWith({
    String? id,
    int? currentStreak,
    int? longestStreak,
    Value<String?> lastCompletedDate = const Value.absent(),
    Value<String?> runStartDate = const Value.absent(),
    int? updatedAt,
  }) => DbStreakRecord(
    id: id ?? this.id,
    currentStreak: currentStreak ?? this.currentStreak,
    longestStreak: longestStreak ?? this.longestStreak,
    lastCompletedDate: lastCompletedDate.present
        ? lastCompletedDate.value
        : this.lastCompletedDate,
    runStartDate: runStartDate.present ? runStartDate.value : this.runStartDate,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DbStreakRecord copyWithCompanion(StreakRecordCompanion data) {
    return DbStreakRecord(
      id: data.id.present ? data.id.value : this.id,
      currentStreak: data.currentStreak.present
          ? data.currentStreak.value
          : this.currentStreak,
      longestStreak: data.longestStreak.present
          ? data.longestStreak.value
          : this.longestStreak,
      lastCompletedDate: data.lastCompletedDate.present
          ? data.lastCompletedDate.value
          : this.lastCompletedDate,
      runStartDate: data.runStartDate.present
          ? data.runStartDate.value
          : this.runStartDate,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbStreakRecord(')
          ..write('id: $id, ')
          ..write('currentStreak: $currentStreak, ')
          ..write('longestStreak: $longestStreak, ')
          ..write('lastCompletedDate: $lastCompletedDate, ')
          ..write('runStartDate: $runStartDate, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    currentStreak,
    longestStreak,
    lastCompletedDate,
    runStartDate,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbStreakRecord &&
          other.id == this.id &&
          other.currentStreak == this.currentStreak &&
          other.longestStreak == this.longestStreak &&
          other.lastCompletedDate == this.lastCompletedDate &&
          other.runStartDate == this.runStartDate &&
          other.updatedAt == this.updatedAt);
}

class StreakRecordCompanion extends UpdateCompanion<DbStreakRecord> {
  final Value<String> id;
  final Value<int> currentStreak;
  final Value<int> longestStreak;
  final Value<String?> lastCompletedDate;
  final Value<String?> runStartDate;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const StreakRecordCompanion({
    this.id = const Value.absent(),
    this.currentStreak = const Value.absent(),
    this.longestStreak = const Value.absent(),
    this.lastCompletedDate = const Value.absent(),
    this.runStartDate = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StreakRecordCompanion.insert({
    required String id,
    this.currentStreak = const Value.absent(),
    this.longestStreak = const Value.absent(),
    this.lastCompletedDate = const Value.absent(),
    this.runStartDate = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt);
  static Insertable<DbStreakRecord> custom({
    Expression<String>? id,
    Expression<int>? currentStreak,
    Expression<int>? longestStreak,
    Expression<String>? lastCompletedDate,
    Expression<String>? runStartDate,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (currentStreak != null) 'current_streak': currentStreak,
      if (longestStreak != null) 'longest_streak': longestStreak,
      if (lastCompletedDate != null) 'last_completed_date': lastCompletedDate,
      if (runStartDate != null) 'run_start_date': runStartDate,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StreakRecordCompanion copyWith({
    Value<String>? id,
    Value<int>? currentStreak,
    Value<int>? longestStreak,
    Value<String?>? lastCompletedDate,
    Value<String?>? runStartDate,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return StreakRecordCompanion(
      id: id ?? this.id,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastCompletedDate: lastCompletedDate ?? this.lastCompletedDate,
      runStartDate: runStartDate ?? this.runStartDate,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (currentStreak.present) {
      map['current_streak'] = Variable<int>(currentStreak.value);
    }
    if (longestStreak.present) {
      map['longest_streak'] = Variable<int>(longestStreak.value);
    }
    if (lastCompletedDate.present) {
      map['last_completed_date'] = Variable<String>(lastCompletedDate.value);
    }
    if (runStartDate.present) {
      map['run_start_date'] = Variable<String>(runStartDate.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StreakRecordCompanion(')
          ..write('id: $id, ')
          ..write('currentStreak: $currentStreak, ')
          ..write('longestStreak: $longestStreak, ')
          ..write('lastCompletedDate: $lastCompletedDate, ')
          ..write('runStartDate: $runStartDate, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AchievementProgressTable extends AchievementProgress
    with TableInfo<$AchievementProgressTable, DbAchievementProgress> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AchievementProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _achievementIdMeta = const VerificationMeta(
    'achievementId',
  );
  @override
  late final GeneratedColumn<String> achievementId = GeneratedColumn<String>(
    'achievement_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _claimedMeta = const VerificationMeta(
    'claimed',
  );
  @override
  late final GeneratedColumn<bool> claimed = GeneratedColumn<bool>(
    'claimed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("claimed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _claimedAtMeta = const VerificationMeta(
    'claimedAt',
  );
  @override
  late final GeneratedColumn<int> claimedAt = GeneratedColumn<int>(
    'claimed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [achievementId, claimed, claimedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'achievement_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbAchievementProgress> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('achievement_id')) {
      context.handle(
        _achievementIdMeta,
        achievementId.isAcceptableOrUnknown(
          data['achievement_id']!,
          _achievementIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_achievementIdMeta);
    }
    if (data.containsKey('claimed')) {
      context.handle(
        _claimedMeta,
        claimed.isAcceptableOrUnknown(data['claimed']!, _claimedMeta),
      );
    }
    if (data.containsKey('claimed_at')) {
      context.handle(
        _claimedAtMeta,
        claimedAt.isAcceptableOrUnknown(data['claimed_at']!, _claimedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {achievementId};
  @override
  DbAchievementProgress map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbAchievementProgress(
      achievementId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}achievement_id'],
      )!,
      claimed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}claimed'],
      )!,
      claimedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}claimed_at'],
      ),
    );
  }

  @override
  $AchievementProgressTable createAlias(String alias) {
    return $AchievementProgressTable(attachedDatabase, alias);
  }
}

class DbAchievementProgress extends DataClass
    implements Insertable<DbAchievementProgress> {
  final String achievementId;
  final bool claimed;
  final int? claimedAt;
  const DbAchievementProgress({
    required this.achievementId,
    required this.claimed,
    this.claimedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['achievement_id'] = Variable<String>(achievementId);
    map['claimed'] = Variable<bool>(claimed);
    if (!nullToAbsent || claimedAt != null) {
      map['claimed_at'] = Variable<int>(claimedAt);
    }
    return map;
  }

  AchievementProgressCompanion toCompanion(bool nullToAbsent) {
    return AchievementProgressCompanion(
      achievementId: Value(achievementId),
      claimed: Value(claimed),
      claimedAt: claimedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(claimedAt),
    );
  }

  factory DbAchievementProgress.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbAchievementProgress(
      achievementId: serializer.fromJson<String>(json['achievementId']),
      claimed: serializer.fromJson<bool>(json['claimed']),
      claimedAt: serializer.fromJson<int?>(json['claimedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'achievementId': serializer.toJson<String>(achievementId),
      'claimed': serializer.toJson<bool>(claimed),
      'claimedAt': serializer.toJson<int?>(claimedAt),
    };
  }

  DbAchievementProgress copyWith({
    String? achievementId,
    bool? claimed,
    Value<int?> claimedAt = const Value.absent(),
  }) => DbAchievementProgress(
    achievementId: achievementId ?? this.achievementId,
    claimed: claimed ?? this.claimed,
    claimedAt: claimedAt.present ? claimedAt.value : this.claimedAt,
  );
  DbAchievementProgress copyWithCompanion(AchievementProgressCompanion data) {
    return DbAchievementProgress(
      achievementId: data.achievementId.present
          ? data.achievementId.value
          : this.achievementId,
      claimed: data.claimed.present ? data.claimed.value : this.claimed,
      claimedAt: data.claimedAt.present ? data.claimedAt.value : this.claimedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbAchievementProgress(')
          ..write('achievementId: $achievementId, ')
          ..write('claimed: $claimed, ')
          ..write('claimedAt: $claimedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(achievementId, claimed, claimedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbAchievementProgress &&
          other.achievementId == this.achievementId &&
          other.claimed == this.claimed &&
          other.claimedAt == this.claimedAt);
}

class AchievementProgressCompanion
    extends UpdateCompanion<DbAchievementProgress> {
  final Value<String> achievementId;
  final Value<bool> claimed;
  final Value<int?> claimedAt;
  final Value<int> rowid;
  const AchievementProgressCompanion({
    this.achievementId = const Value.absent(),
    this.claimed = const Value.absent(),
    this.claimedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AchievementProgressCompanion.insert({
    required String achievementId,
    this.claimed = const Value.absent(),
    this.claimedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : achievementId = Value(achievementId);
  static Insertable<DbAchievementProgress> custom({
    Expression<String>? achievementId,
    Expression<bool>? claimed,
    Expression<int>? claimedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (achievementId != null) 'achievement_id': achievementId,
      if (claimed != null) 'claimed': claimed,
      if (claimedAt != null) 'claimed_at': claimedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AchievementProgressCompanion copyWith({
    Value<String>? achievementId,
    Value<bool>? claimed,
    Value<int?>? claimedAt,
    Value<int>? rowid,
  }) {
    return AchievementProgressCompanion(
      achievementId: achievementId ?? this.achievementId,
      claimed: claimed ?? this.claimed,
      claimedAt: claimedAt ?? this.claimedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (achievementId.present) {
      map['achievement_id'] = Variable<String>(achievementId.value);
    }
    if (claimed.present) {
      map['claimed'] = Variable<bool>(claimed.value);
    }
    if (claimedAt.present) {
      map['claimed_at'] = Variable<int>(claimedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AchievementProgressCompanion(')
          ..write('achievementId: $achievementId, ')
          ..write('claimed: $claimed, ')
          ..write('claimedAt: $claimedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyChallengeRecordTableTable extends DailyChallengeRecordTable
    with TableInfo<$DailyChallengeRecordTableTable, DbDailyChallengeRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyChallengeRecordTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateKeyMeta = const VerificationMeta(
    'dateKey',
  );
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
    'date_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seedMeta = const VerificationMeta('seed');
  @override
  late final GeneratedColumn<int> seed = GeneratedColumn<int>(
    'seed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalQuestionsMeta = const VerificationMeta(
    'totalQuestions',
  );
  @override
  late final GeneratedColumn<int> totalQuestions = GeneratedColumn<int>(
    'total_questions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<int> score = GeneratedColumn<int>(
    'score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isCompletedMeta = const VerificationMeta(
    'isCompleted',
  );
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
    'is_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _rewardClaimedMeta = const VerificationMeta(
    'rewardClaimed',
  );
  @override
  late final GeneratedColumn<bool> rewardClaimed = GeneratedColumn<bool>(
    'reward_claimed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reward_claimed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<int> completedAt = GeneratedColumn<int>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    dateKey,
    sessionId,
    seed,
    totalQuestions,
    score,
    isCompleted,
    rewardClaimed,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_challenge_record';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbDailyChallengeRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date_key')) {
      context.handle(
        _dateKeyMeta,
        dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    }
    if (data.containsKey('seed')) {
      context.handle(
        _seedMeta,
        seed.isAcceptableOrUnknown(data['seed']!, _seedMeta),
      );
    } else if (isInserting) {
      context.missing(_seedMeta);
    }
    if (data.containsKey('total_questions')) {
      context.handle(
        _totalQuestionsMeta,
        totalQuestions.isAcceptableOrUnknown(
          data['total_questions']!,
          _totalQuestionsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalQuestionsMeta);
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    }
    if (data.containsKey('is_completed')) {
      context.handle(
        _isCompletedMeta,
        isCompleted.isAcceptableOrUnknown(
          data['is_completed']!,
          _isCompletedMeta,
        ),
      );
    }
    if (data.containsKey('reward_claimed')) {
      context.handle(
        _rewardClaimedMeta,
        rewardClaimed.isAcceptableOrUnknown(
          data['reward_claimed']!,
          _rewardClaimedMeta,
        ),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dateKey};
  @override
  DbDailyChallengeRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbDailyChallengeRecord(
      dateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_key'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      ),
      seed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seed'],
      )!,
      totalQuestions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_questions'],
      )!,
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}score'],
      )!,
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_completed'],
      )!,
      rewardClaimed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reward_claimed'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at'],
      ),
    );
  }

  @override
  $DailyChallengeRecordTableTable createAlias(String alias) {
    return $DailyChallengeRecordTableTable(attachedDatabase, alias);
  }
}

class DbDailyChallengeRecord extends DataClass
    implements Insertable<DbDailyChallengeRecord> {
  final String dateKey;
  final String? sessionId;
  final int seed;
  final int totalQuestions;
  final int score;
  final bool isCompleted;
  final bool rewardClaimed;
  final int? completedAt;
  const DbDailyChallengeRecord({
    required this.dateKey,
    this.sessionId,
    required this.seed,
    required this.totalQuestions,
    required this.score,
    required this.isCompleted,
    required this.rewardClaimed,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date_key'] = Variable<String>(dateKey);
    if (!nullToAbsent || sessionId != null) {
      map['session_id'] = Variable<String>(sessionId);
    }
    map['seed'] = Variable<int>(seed);
    map['total_questions'] = Variable<int>(totalQuestions);
    map['score'] = Variable<int>(score);
    map['is_completed'] = Variable<bool>(isCompleted);
    map['reward_claimed'] = Variable<bool>(rewardClaimed);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<int>(completedAt);
    }
    return map;
  }

  DailyChallengeRecordTableCompanion toCompanion(bool nullToAbsent) {
    return DailyChallengeRecordTableCompanion(
      dateKey: Value(dateKey),
      sessionId: sessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionId),
      seed: Value(seed),
      totalQuestions: Value(totalQuestions),
      score: Value(score),
      isCompleted: Value(isCompleted),
      rewardClaimed: Value(rewardClaimed),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory DbDailyChallengeRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbDailyChallengeRecord(
      dateKey: serializer.fromJson<String>(json['dateKey']),
      sessionId: serializer.fromJson<String?>(json['sessionId']),
      seed: serializer.fromJson<int>(json['seed']),
      totalQuestions: serializer.fromJson<int>(json['totalQuestions']),
      score: serializer.fromJson<int>(json['score']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      rewardClaimed: serializer.fromJson<bool>(json['rewardClaimed']),
      completedAt: serializer.fromJson<int?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dateKey': serializer.toJson<String>(dateKey),
      'sessionId': serializer.toJson<String?>(sessionId),
      'seed': serializer.toJson<int>(seed),
      'totalQuestions': serializer.toJson<int>(totalQuestions),
      'score': serializer.toJson<int>(score),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'rewardClaimed': serializer.toJson<bool>(rewardClaimed),
      'completedAt': serializer.toJson<int?>(completedAt),
    };
  }

  DbDailyChallengeRecord copyWith({
    String? dateKey,
    Value<String?> sessionId = const Value.absent(),
    int? seed,
    int? totalQuestions,
    int? score,
    bool? isCompleted,
    bool? rewardClaimed,
    Value<int?> completedAt = const Value.absent(),
  }) => DbDailyChallengeRecord(
    dateKey: dateKey ?? this.dateKey,
    sessionId: sessionId.present ? sessionId.value : this.sessionId,
    seed: seed ?? this.seed,
    totalQuestions: totalQuestions ?? this.totalQuestions,
    score: score ?? this.score,
    isCompleted: isCompleted ?? this.isCompleted,
    rewardClaimed: rewardClaimed ?? this.rewardClaimed,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  DbDailyChallengeRecord copyWithCompanion(
    DailyChallengeRecordTableCompanion data,
  ) {
    return DbDailyChallengeRecord(
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      seed: data.seed.present ? data.seed.value : this.seed,
      totalQuestions: data.totalQuestions.present
          ? data.totalQuestions.value
          : this.totalQuestions,
      score: data.score.present ? data.score.value : this.score,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
      rewardClaimed: data.rewardClaimed.present
          ? data.rewardClaimed.value
          : this.rewardClaimed,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbDailyChallengeRecord(')
          ..write('dateKey: $dateKey, ')
          ..write('sessionId: $sessionId, ')
          ..write('seed: $seed, ')
          ..write('totalQuestions: $totalQuestions, ')
          ..write('score: $score, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('rewardClaimed: $rewardClaimed, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    dateKey,
    sessionId,
    seed,
    totalQuestions,
    score,
    isCompleted,
    rewardClaimed,
    completedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbDailyChallengeRecord &&
          other.dateKey == this.dateKey &&
          other.sessionId == this.sessionId &&
          other.seed == this.seed &&
          other.totalQuestions == this.totalQuestions &&
          other.score == this.score &&
          other.isCompleted == this.isCompleted &&
          other.rewardClaimed == this.rewardClaimed &&
          other.completedAt == this.completedAt);
}

class DailyChallengeRecordTableCompanion
    extends UpdateCompanion<DbDailyChallengeRecord> {
  final Value<String> dateKey;
  final Value<String?> sessionId;
  final Value<int> seed;
  final Value<int> totalQuestions;
  final Value<int> score;
  final Value<bool> isCompleted;
  final Value<bool> rewardClaimed;
  final Value<int?> completedAt;
  final Value<int> rowid;
  const DailyChallengeRecordTableCompanion({
    this.dateKey = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.seed = const Value.absent(),
    this.totalQuestions = const Value.absent(),
    this.score = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.rewardClaimed = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyChallengeRecordTableCompanion.insert({
    required String dateKey,
    this.sessionId = const Value.absent(),
    required int seed,
    required int totalQuestions,
    this.score = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.rewardClaimed = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : dateKey = Value(dateKey),
       seed = Value(seed),
       totalQuestions = Value(totalQuestions);
  static Insertable<DbDailyChallengeRecord> custom({
    Expression<String>? dateKey,
    Expression<String>? sessionId,
    Expression<int>? seed,
    Expression<int>? totalQuestions,
    Expression<int>? score,
    Expression<bool>? isCompleted,
    Expression<bool>? rewardClaimed,
    Expression<int>? completedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dateKey != null) 'date_key': dateKey,
      if (sessionId != null) 'session_id': sessionId,
      if (seed != null) 'seed': seed,
      if (totalQuestions != null) 'total_questions': totalQuestions,
      if (score != null) 'score': score,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (rewardClaimed != null) 'reward_claimed': rewardClaimed,
      if (completedAt != null) 'completed_at': completedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyChallengeRecordTableCompanion copyWith({
    Value<String>? dateKey,
    Value<String?>? sessionId,
    Value<int>? seed,
    Value<int>? totalQuestions,
    Value<int>? score,
    Value<bool>? isCompleted,
    Value<bool>? rewardClaimed,
    Value<int?>? completedAt,
    Value<int>? rowid,
  }) {
    return DailyChallengeRecordTableCompanion(
      dateKey: dateKey ?? this.dateKey,
      sessionId: sessionId ?? this.sessionId,
      seed: seed ?? this.seed,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      score: score ?? this.score,
      isCompleted: isCompleted ?? this.isCompleted,
      rewardClaimed: rewardClaimed ?? this.rewardClaimed,
      completedAt: completedAt ?? this.completedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (seed.present) {
      map['seed'] = Variable<int>(seed.value);
    }
    if (totalQuestions.present) {
      map['total_questions'] = Variable<int>(totalQuestions.value);
    }
    if (score.present) {
      map['score'] = Variable<int>(score.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (rewardClaimed.present) {
      map['reward_claimed'] = Variable<bool>(rewardClaimed.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<int>(completedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyChallengeRecordTableCompanion(')
          ..write('dateKey: $dateKey, ')
          ..write('sessionId: $sessionId, ')
          ..write('seed: $seed, ')
          ..write('totalQuestions: $totalQuestions, ')
          ..write('score: $score, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('rewardClaimed: $rewardClaimed, ')
          ..write('completedAt: $completedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppMetaTable extends AppMeta with TableInfo<$AppMetaTable, DbAppMeta> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbAppMeta> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  DbAppMeta map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbAppMeta(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppMetaTable createAlias(String alias) {
    return $AppMetaTable(attachedDatabase, alias);
  }
}

class DbAppMeta extends DataClass implements Insertable<DbAppMeta> {
  final String key;
  final String value;
  const DbAppMeta({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppMetaCompanion toCompanion(bool nullToAbsent) {
    return AppMetaCompanion(key: Value(key), value: Value(value));
  }

  factory DbAppMeta.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbAppMeta(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  DbAppMeta copyWith({String? key, String? value}) =>
      DbAppMeta(key: key ?? this.key, value: value ?? this.value);
  DbAppMeta copyWithCompanion(AppMetaCompanion data) {
    return DbAppMeta(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbAppMeta(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbAppMeta &&
          other.key == this.key &&
          other.value == this.value);
}

class AppMetaCompanion extends UpdateCompanion<DbAppMeta> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppMetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppMetaCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<DbAppMeta> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppMetaCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppMetaCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PlayerProgressTable playerProgress = $PlayerProgressTable(this);
  late final $LevelProgressTable levelProgress = $LevelProgressTable(this);
  late final $RewardLedgerTable rewardLedger = $RewardLedgerTable(this);
  late final $QuizSessionsTable quizSessions = $QuizSessionsTable(this);
  late final $SessionAnswersTable sessionAnswers = $SessionAnswersTable(this);
  late final $LivesTimerTable livesTimer = $LivesTimerTable(this);
  late final $StreakRecordTable streakRecord = $StreakRecordTable(this);
  late final $AchievementProgressTable achievementProgress =
      $AchievementProgressTable(this);
  late final $DailyChallengeRecordTableTable dailyChallengeRecordTable =
      $DailyChallengeRecordTableTable(this);
  late final $AppMetaTable appMeta = $AppMetaTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    playerProgress,
    levelProgress,
    rewardLedger,
    quizSessions,
    sessionAnswers,
    livesTimer,
    streakRecord,
    achievementProgress,
    dailyChallengeRecordTable,
    appMeta,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'quiz_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('session_answers', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$PlayerProgressTableCreateCompanionBuilder =
    PlayerProgressCompanion Function({
      required String id,
      required String nickname,
      required String avatarId,
      Value<int> totalXp,
      Value<int> coins,
      Value<int> totalCorrectAnswers,
      Value<int> dailyChallengesCompleted,
      Value<int?> onboardedAt,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$PlayerProgressTableUpdateCompanionBuilder =
    PlayerProgressCompanion Function({
      Value<String> id,
      Value<String> nickname,
      Value<String> avatarId,
      Value<int> totalXp,
      Value<int> coins,
      Value<int> totalCorrectAnswers,
      Value<int> dailyChallengesCompleted,
      Value<int?> onboardedAt,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$PlayerProgressTableFilterComposer
    extends Composer<_$AppDatabase, $PlayerProgressTable> {
  $$PlayerProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarId => $composableBuilder(
    column: $table.avatarId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalXp => $composableBuilder(
    column: $table.totalXp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get coins => $composableBuilder(
    column: $table.coins,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalCorrectAnswers => $composableBuilder(
    column: $table.totalCorrectAnswers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyChallengesCompleted => $composableBuilder(
    column: $table.dailyChallengesCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get onboardedAt => $composableBuilder(
    column: $table.onboardedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlayerProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $PlayerProgressTable> {
  $$PlayerProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarId => $composableBuilder(
    column: $table.avatarId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalXp => $composableBuilder(
    column: $table.totalXp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get coins => $composableBuilder(
    column: $table.coins,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalCorrectAnswers => $composableBuilder(
    column: $table.totalCorrectAnswers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyChallengesCompleted => $composableBuilder(
    column: $table.dailyChallengesCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get onboardedAt => $composableBuilder(
    column: $table.onboardedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlayerProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlayerProgressTable> {
  $$PlayerProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nickname =>
      $composableBuilder(column: $table.nickname, builder: (column) => column);

  GeneratedColumn<String> get avatarId =>
      $composableBuilder(column: $table.avatarId, builder: (column) => column);

  GeneratedColumn<int> get totalXp =>
      $composableBuilder(column: $table.totalXp, builder: (column) => column);

  GeneratedColumn<int> get coins =>
      $composableBuilder(column: $table.coins, builder: (column) => column);

  GeneratedColumn<int> get totalCorrectAnswers => $composableBuilder(
    column: $table.totalCorrectAnswers,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailyChallengesCompleted => $composableBuilder(
    column: $table.dailyChallengesCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<int> get onboardedAt => $composableBuilder(
    column: $table.onboardedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PlayerProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlayerProgressTable,
          DbPlayerProgress,
          $$PlayerProgressTableFilterComposer,
          $$PlayerProgressTableOrderingComposer,
          $$PlayerProgressTableAnnotationComposer,
          $$PlayerProgressTableCreateCompanionBuilder,
          $$PlayerProgressTableUpdateCompanionBuilder,
          (
            DbPlayerProgress,
            BaseReferences<
              _$AppDatabase,
              $PlayerProgressTable,
              DbPlayerProgress
            >,
          ),
          DbPlayerProgress,
          PrefetchHooks Function()
        > {
  $$PlayerProgressTableTableManager(
    _$AppDatabase db,
    $PlayerProgressTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlayerProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlayerProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlayerProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> nickname = const Value.absent(),
                Value<String> avatarId = const Value.absent(),
                Value<int> totalXp = const Value.absent(),
                Value<int> coins = const Value.absent(),
                Value<int> totalCorrectAnswers = const Value.absent(),
                Value<int> dailyChallengesCompleted = const Value.absent(),
                Value<int?> onboardedAt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlayerProgressCompanion(
                id: id,
                nickname: nickname,
                avatarId: avatarId,
                totalXp: totalXp,
                coins: coins,
                totalCorrectAnswers: totalCorrectAnswers,
                dailyChallengesCompleted: dailyChallengesCompleted,
                onboardedAt: onboardedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String nickname,
                required String avatarId,
                Value<int> totalXp = const Value.absent(),
                Value<int> coins = const Value.absent(),
                Value<int> totalCorrectAnswers = const Value.absent(),
                Value<int> dailyChallengesCompleted = const Value.absent(),
                Value<int?> onboardedAt = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PlayerProgressCompanion.insert(
                id: id,
                nickname: nickname,
                avatarId: avatarId,
                totalXp: totalXp,
                coins: coins,
                totalCorrectAnswers: totalCorrectAnswers,
                dailyChallengesCompleted: dailyChallengesCompleted,
                onboardedAt: onboardedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlayerProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlayerProgressTable,
      DbPlayerProgress,
      $$PlayerProgressTableFilterComposer,
      $$PlayerProgressTableOrderingComposer,
      $$PlayerProgressTableAnnotationComposer,
      $$PlayerProgressTableCreateCompanionBuilder,
      $$PlayerProgressTableUpdateCompanionBuilder,
      (
        DbPlayerProgress,
        BaseReferences<_$AppDatabase, $PlayerProgressTable, DbPlayerProgress>,
      ),
      DbPlayerProgress,
      PrefetchHooks Function()
    >;
typedef $$LevelProgressTableCreateCompanionBuilder =
    LevelProgressCompanion Function({
      required String levelId,
      Value<int> bestCorrect,
      Value<int> totalQuestions,
      Value<int> stars,
      Value<bool> isUnlocked,
      Value<bool> isCompleted,
      Value<int> attempts,
      Value<int?> firstCompletedAt,
      Value<int?> lastPlayedAt,
      Value<int> rowid,
    });
typedef $$LevelProgressTableUpdateCompanionBuilder =
    LevelProgressCompanion Function({
      Value<String> levelId,
      Value<int> bestCorrect,
      Value<int> totalQuestions,
      Value<int> stars,
      Value<bool> isUnlocked,
      Value<bool> isCompleted,
      Value<int> attempts,
      Value<int?> firstCompletedAt,
      Value<int?> lastPlayedAt,
      Value<int> rowid,
    });

class $$LevelProgressTableFilterComposer
    extends Composer<_$AppDatabase, $LevelProgressTable> {
  $$LevelProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get levelId => $composableBuilder(
    column: $table.levelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bestCorrect => $composableBuilder(
    column: $table.bestCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalQuestions => $composableBuilder(
    column: $table.totalQuestions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stars => $composableBuilder(
    column: $table.stars,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isUnlocked => $composableBuilder(
    column: $table.isUnlocked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstCompletedAt => $composableBuilder(
    column: $table.firstCompletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastPlayedAt => $composableBuilder(
    column: $table.lastPlayedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LevelProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $LevelProgressTable> {
  $$LevelProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get levelId => $composableBuilder(
    column: $table.levelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bestCorrect => $composableBuilder(
    column: $table.bestCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalQuestions => $composableBuilder(
    column: $table.totalQuestions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stars => $composableBuilder(
    column: $table.stars,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isUnlocked => $composableBuilder(
    column: $table.isUnlocked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstCompletedAt => $composableBuilder(
    column: $table.firstCompletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastPlayedAt => $composableBuilder(
    column: $table.lastPlayedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LevelProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $LevelProgressTable> {
  $$LevelProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get levelId =>
      $composableBuilder(column: $table.levelId, builder: (column) => column);

  GeneratedColumn<int> get bestCorrect => $composableBuilder(
    column: $table.bestCorrect,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalQuestions => $composableBuilder(
    column: $table.totalQuestions,
    builder: (column) => column,
  );

  GeneratedColumn<int> get stars =>
      $composableBuilder(column: $table.stars, builder: (column) => column);

  GeneratedColumn<bool> get isUnlocked => $composableBuilder(
    column: $table.isUnlocked,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<int> get firstCompletedAt => $composableBuilder(
    column: $table.firstCompletedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastPlayedAt => $composableBuilder(
    column: $table.lastPlayedAt,
    builder: (column) => column,
  );
}

class $$LevelProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LevelProgressTable,
          DbLevelProgress,
          $$LevelProgressTableFilterComposer,
          $$LevelProgressTableOrderingComposer,
          $$LevelProgressTableAnnotationComposer,
          $$LevelProgressTableCreateCompanionBuilder,
          $$LevelProgressTableUpdateCompanionBuilder,
          (
            DbLevelProgress,
            BaseReferences<_$AppDatabase, $LevelProgressTable, DbLevelProgress>,
          ),
          DbLevelProgress,
          PrefetchHooks Function()
        > {
  $$LevelProgressTableTableManager(_$AppDatabase db, $LevelProgressTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LevelProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LevelProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LevelProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> levelId = const Value.absent(),
                Value<int> bestCorrect = const Value.absent(),
                Value<int> totalQuestions = const Value.absent(),
                Value<int> stars = const Value.absent(),
                Value<bool> isUnlocked = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<int?> firstCompletedAt = const Value.absent(),
                Value<int?> lastPlayedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LevelProgressCompanion(
                levelId: levelId,
                bestCorrect: bestCorrect,
                totalQuestions: totalQuestions,
                stars: stars,
                isUnlocked: isUnlocked,
                isCompleted: isCompleted,
                attempts: attempts,
                firstCompletedAt: firstCompletedAt,
                lastPlayedAt: lastPlayedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String levelId,
                Value<int> bestCorrect = const Value.absent(),
                Value<int> totalQuestions = const Value.absent(),
                Value<int> stars = const Value.absent(),
                Value<bool> isUnlocked = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<int?> firstCompletedAt = const Value.absent(),
                Value<int?> lastPlayedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LevelProgressCompanion.insert(
                levelId: levelId,
                bestCorrect: bestCorrect,
                totalQuestions: totalQuestions,
                stars: stars,
                isUnlocked: isUnlocked,
                isCompleted: isCompleted,
                attempts: attempts,
                firstCompletedAt: firstCompletedAt,
                lastPlayedAt: lastPlayedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LevelProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LevelProgressTable,
      DbLevelProgress,
      $$LevelProgressTableFilterComposer,
      $$LevelProgressTableOrderingComposer,
      $$LevelProgressTableAnnotationComposer,
      $$LevelProgressTableCreateCompanionBuilder,
      $$LevelProgressTableUpdateCompanionBuilder,
      (
        DbLevelProgress,
        BaseReferences<_$AppDatabase, $LevelProgressTable, DbLevelProgress>,
      ),
      DbLevelProgress,
      PrefetchHooks Function()
    >;
typedef $$RewardLedgerTableCreateCompanionBuilder =
    RewardLedgerCompanion Function({
      required String transactionId,
      required String idempotencyKey,
      required String sourceType,
      required String sourceId,
      required int xpAmount,
      required int coinAmount,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$RewardLedgerTableUpdateCompanionBuilder =
    RewardLedgerCompanion Function({
      Value<String> transactionId,
      Value<String> idempotencyKey,
      Value<String> sourceType,
      Value<String> sourceId,
      Value<int> xpAmount,
      Value<int> coinAmount,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$RewardLedgerTableFilterComposer
    extends Composer<_$AppDatabase, $RewardLedgerTable> {
  $$RewardLedgerTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get xpAmount => $composableBuilder(
    column: $table.xpAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get coinAmount => $composableBuilder(
    column: $table.coinAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RewardLedgerTableOrderingComposer
    extends Composer<_$AppDatabase, $RewardLedgerTable> {
  $$RewardLedgerTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get xpAmount => $composableBuilder(
    column: $table.xpAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get coinAmount => $composableBuilder(
    column: $table.coinAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RewardLedgerTableAnnotationComposer
    extends Composer<_$AppDatabase, $RewardLedgerTable> {
  $$RewardLedgerTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<int> get xpAmount =>
      $composableBuilder(column: $table.xpAmount, builder: (column) => column);

  GeneratedColumn<int> get coinAmount => $composableBuilder(
    column: $table.coinAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$RewardLedgerTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RewardLedgerTable,
          DbRewardLedger,
          $$RewardLedgerTableFilterComposer,
          $$RewardLedgerTableOrderingComposer,
          $$RewardLedgerTableAnnotationComposer,
          $$RewardLedgerTableCreateCompanionBuilder,
          $$RewardLedgerTableUpdateCompanionBuilder,
          (
            DbRewardLedger,
            BaseReferences<_$AppDatabase, $RewardLedgerTable, DbRewardLedger>,
          ),
          DbRewardLedger,
          PrefetchHooks Function()
        > {
  $$RewardLedgerTableTableManager(_$AppDatabase db, $RewardLedgerTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RewardLedgerTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RewardLedgerTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RewardLedgerTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> transactionId = const Value.absent(),
                Value<String> idempotencyKey = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<int> xpAmount = const Value.absent(),
                Value<int> coinAmount = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RewardLedgerCompanion(
                transactionId: transactionId,
                idempotencyKey: idempotencyKey,
                sourceType: sourceType,
                sourceId: sourceId,
                xpAmount: xpAmount,
                coinAmount: coinAmount,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String transactionId,
                required String idempotencyKey,
                required String sourceType,
                required String sourceId,
                required int xpAmount,
                required int coinAmount,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => RewardLedgerCompanion.insert(
                transactionId: transactionId,
                idempotencyKey: idempotencyKey,
                sourceType: sourceType,
                sourceId: sourceId,
                xpAmount: xpAmount,
                coinAmount: coinAmount,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RewardLedgerTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RewardLedgerTable,
      DbRewardLedger,
      $$RewardLedgerTableFilterComposer,
      $$RewardLedgerTableOrderingComposer,
      $$RewardLedgerTableAnnotationComposer,
      $$RewardLedgerTableCreateCompanionBuilder,
      $$RewardLedgerTableUpdateCompanionBuilder,
      (
        DbRewardLedger,
        BaseReferences<_$AppDatabase, $RewardLedgerTable, DbRewardLedger>,
      ),
      DbRewardLedger,
      PrefetchHooks Function()
    >;
typedef $$QuizSessionsTableCreateCompanionBuilder =
    QuizSessionsCompanion Function({
      required String sessionId,
      required String kind,
      Value<String?> levelId,
      Value<String?> dateKey,
      required String questionIds,
      required String optionOrder,
      required String status,
      required int startedAt,
      Value<int?> completedAt,
      required int contentVersion,
      Value<String?> resultJson,
      Value<int> rowid,
    });
typedef $$QuizSessionsTableUpdateCompanionBuilder =
    QuizSessionsCompanion Function({
      Value<String> sessionId,
      Value<String> kind,
      Value<String?> levelId,
      Value<String?> dateKey,
      Value<String> questionIds,
      Value<String> optionOrder,
      Value<String> status,
      Value<int> startedAt,
      Value<int?> completedAt,
      Value<int> contentVersion,
      Value<String?> resultJson,
      Value<int> rowid,
    });

final class $$QuizSessionsTableReferences
    extends BaseReferences<_$AppDatabase, $QuizSessionsTable, DbQuizSession> {
  $$QuizSessionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SessionAnswersTable, List<DbSessionAnswer>>
  _sessionAnswersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sessionAnswers,
    aliasName: $_aliasNameGenerator(
      db.quizSessions.sessionId,
      db.sessionAnswers.sessionId,
    ),
  );

  $$SessionAnswersTableProcessedTableManager get sessionAnswersRefs {
    final manager = $$SessionAnswersTableTableManager($_db, $_db.sessionAnswers)
        .filter(
          (f) => f.sessionId.sessionId.sqlEquals(
            $_itemColumn<String>('session_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(_sessionAnswersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$QuizSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $QuizSessionsTable> {
  $$QuizSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get levelId => $composableBuilder(
    column: $table.levelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionIds => $composableBuilder(
    column: $table.questionIds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get optionOrder => $composableBuilder(
    column: $table.optionOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get contentVersion => $composableBuilder(
    column: $table.contentVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resultJson => $composableBuilder(
    column: $table.resultJson,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> sessionAnswersRefs(
    Expression<bool> Function($$SessionAnswersTableFilterComposer f) f,
  ) {
    final $$SessionAnswersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessionAnswers,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionAnswersTableFilterComposer(
            $db: $db,
            $table: $db.sessionAnswers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$QuizSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $QuizSessionsTable> {
  $$QuizSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get levelId => $composableBuilder(
    column: $table.levelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionIds => $composableBuilder(
    column: $table.questionIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get optionOrder => $composableBuilder(
    column: $table.optionOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get contentVersion => $composableBuilder(
    column: $table.contentVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resultJson => $composableBuilder(
    column: $table.resultJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QuizSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuizSessionsTable> {
  $$QuizSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get levelId =>
      $composableBuilder(column: $table.levelId, builder: (column) => column);

  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<String> get questionIds => $composableBuilder(
    column: $table.questionIds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get optionOrder => $composableBuilder(
    column: $table.optionOrder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get contentVersion => $composableBuilder(
    column: $table.contentVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get resultJson => $composableBuilder(
    column: $table.resultJson,
    builder: (column) => column,
  );

  Expression<T> sessionAnswersRefs<T extends Object>(
    Expression<T> Function($$SessionAnswersTableAnnotationComposer a) f,
  ) {
    final $$SessionAnswersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessionAnswers,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionAnswersTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionAnswers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$QuizSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuizSessionsTable,
          DbQuizSession,
          $$QuizSessionsTableFilterComposer,
          $$QuizSessionsTableOrderingComposer,
          $$QuizSessionsTableAnnotationComposer,
          $$QuizSessionsTableCreateCompanionBuilder,
          $$QuizSessionsTableUpdateCompanionBuilder,
          (DbQuizSession, $$QuizSessionsTableReferences),
          DbQuizSession,
          PrefetchHooks Function({bool sessionAnswersRefs})
        > {
  $$QuizSessionsTableTableManager(_$AppDatabase db, $QuizSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuizSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuizSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuizSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sessionId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> levelId = const Value.absent(),
                Value<String?> dateKey = const Value.absent(),
                Value<String> questionIds = const Value.absent(),
                Value<String> optionOrder = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> startedAt = const Value.absent(),
                Value<int?> completedAt = const Value.absent(),
                Value<int> contentVersion = const Value.absent(),
                Value<String?> resultJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuizSessionsCompanion(
                sessionId: sessionId,
                kind: kind,
                levelId: levelId,
                dateKey: dateKey,
                questionIds: questionIds,
                optionOrder: optionOrder,
                status: status,
                startedAt: startedAt,
                completedAt: completedAt,
                contentVersion: contentVersion,
                resultJson: resultJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sessionId,
                required String kind,
                Value<String?> levelId = const Value.absent(),
                Value<String?> dateKey = const Value.absent(),
                required String questionIds,
                required String optionOrder,
                required String status,
                required int startedAt,
                Value<int?> completedAt = const Value.absent(),
                required int contentVersion,
                Value<String?> resultJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuizSessionsCompanion.insert(
                sessionId: sessionId,
                kind: kind,
                levelId: levelId,
                dateKey: dateKey,
                questionIds: questionIds,
                optionOrder: optionOrder,
                status: status,
                startedAt: startedAt,
                completedAt: completedAt,
                contentVersion: contentVersion,
                resultJson: resultJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$QuizSessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionAnswersRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (sessionAnswersRefs) db.sessionAnswers,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (sessionAnswersRefs)
                    await $_getPrefetchedData<
                      DbQuizSession,
                      $QuizSessionsTable,
                      DbSessionAnswer
                    >(
                      currentTable: table,
                      referencedTable: $$QuizSessionsTableReferences
                          ._sessionAnswersRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$QuizSessionsTableReferences(
                            db,
                            table,
                            p0,
                          ).sessionAnswersRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.sessionId == item.sessionId,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$QuizSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuizSessionsTable,
      DbQuizSession,
      $$QuizSessionsTableFilterComposer,
      $$QuizSessionsTableOrderingComposer,
      $$QuizSessionsTableAnnotationComposer,
      $$QuizSessionsTableCreateCompanionBuilder,
      $$QuizSessionsTableUpdateCompanionBuilder,
      (DbQuizSession, $$QuizSessionsTableReferences),
      DbQuizSession,
      PrefetchHooks Function({bool sessionAnswersRefs})
    >;
typedef $$SessionAnswersTableCreateCompanionBuilder =
    SessionAnswersCompanion Function({
      required String sessionId,
      required String questionId,
      required String selectedOptionId,
      required bool isCorrect,
      Value<int> livesLost,
      Value<bool> outOfLives,
      required int answeredAt,
      Value<int> rowid,
    });
typedef $$SessionAnswersTableUpdateCompanionBuilder =
    SessionAnswersCompanion Function({
      Value<String> sessionId,
      Value<String> questionId,
      Value<String> selectedOptionId,
      Value<bool> isCorrect,
      Value<int> livesLost,
      Value<bool> outOfLives,
      Value<int> answeredAt,
      Value<int> rowid,
    });

final class $$SessionAnswersTableReferences
    extends
        BaseReferences<_$AppDatabase, $SessionAnswersTable, DbSessionAnswer> {
  $$SessionAnswersTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $QuizSessionsTable _sessionIdTable(_$AppDatabase db) =>
      db.quizSessions.createAlias(
        $_aliasNameGenerator(
          db.sessionAnswers.sessionId,
          db.quizSessions.sessionId,
        ),
      );

  $$QuizSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$QuizSessionsTableTableManager(
      $_db,
      $_db.quizSessions,
    ).filter((f) => f.sessionId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SessionAnswersTableFilterComposer
    extends Composer<_$AppDatabase, $SessionAnswersTable> {
  $$SessionAnswersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get selectedOptionId => $composableBuilder(
    column: $table.selectedOptionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get livesLost => $composableBuilder(
    column: $table.livesLost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get outOfLives => $composableBuilder(
    column: $table.outOfLives,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => ColumnFilters(column),
  );

  $$QuizSessionsTableFilterComposer get sessionId {
    final $$QuizSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.quizSessions,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuizSessionsTableFilterComposer(
            $db: $db,
            $table: $db.quizSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionAnswersTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionAnswersTable> {
  $$SessionAnswersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get selectedOptionId => $composableBuilder(
    column: $table.selectedOptionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get livesLost => $composableBuilder(
    column: $table.livesLost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get outOfLives => $composableBuilder(
    column: $table.outOfLives,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$QuizSessionsTableOrderingComposer get sessionId {
    final $$QuizSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.quizSessions,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuizSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.quizSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionAnswersTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionAnswersTable> {
  $$SessionAnswersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get selectedOptionId => $composableBuilder(
    column: $table.selectedOptionId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCorrect =>
      $composableBuilder(column: $table.isCorrect, builder: (column) => column);

  GeneratedColumn<int> get livesLost =>
      $composableBuilder(column: $table.livesLost, builder: (column) => column);

  GeneratedColumn<bool> get outOfLives => $composableBuilder(
    column: $table.outOfLives,
    builder: (column) => column,
  );

  GeneratedColumn<int> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => column,
  );

  $$QuizSessionsTableAnnotationComposer get sessionId {
    final $$QuizSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.quizSessions,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuizSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.quizSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionAnswersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionAnswersTable,
          DbSessionAnswer,
          $$SessionAnswersTableFilterComposer,
          $$SessionAnswersTableOrderingComposer,
          $$SessionAnswersTableAnnotationComposer,
          $$SessionAnswersTableCreateCompanionBuilder,
          $$SessionAnswersTableUpdateCompanionBuilder,
          (DbSessionAnswer, $$SessionAnswersTableReferences),
          DbSessionAnswer,
          PrefetchHooks Function({bool sessionId})
        > {
  $$SessionAnswersTableTableManager(
    _$AppDatabase db,
    $SessionAnswersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionAnswersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionAnswersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionAnswersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sessionId = const Value.absent(),
                Value<String> questionId = const Value.absent(),
                Value<String> selectedOptionId = const Value.absent(),
                Value<bool> isCorrect = const Value.absent(),
                Value<int> livesLost = const Value.absent(),
                Value<bool> outOfLives = const Value.absent(),
                Value<int> answeredAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionAnswersCompanion(
                sessionId: sessionId,
                questionId: questionId,
                selectedOptionId: selectedOptionId,
                isCorrect: isCorrect,
                livesLost: livesLost,
                outOfLives: outOfLives,
                answeredAt: answeredAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sessionId,
                required String questionId,
                required String selectedOptionId,
                required bool isCorrect,
                Value<int> livesLost = const Value.absent(),
                Value<bool> outOfLives = const Value.absent(),
                required int answeredAt,
                Value<int> rowid = const Value.absent(),
              }) => SessionAnswersCompanion.insert(
                sessionId: sessionId,
                questionId: questionId,
                selectedOptionId: selectedOptionId,
                isCorrect: isCorrect,
                livesLost: livesLost,
                outOfLives: outOfLives,
                answeredAt: answeredAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SessionAnswersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sessionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.sessionId,
                                referencedTable: $$SessionAnswersTableReferences
                                    ._sessionIdTable(db),
                                referencedColumn:
                                    $$SessionAnswersTableReferences
                                        ._sessionIdTable(db)
                                        .sessionId,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SessionAnswersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionAnswersTable,
      DbSessionAnswer,
      $$SessionAnswersTableFilterComposer,
      $$SessionAnswersTableOrderingComposer,
      $$SessionAnswersTableAnnotationComposer,
      $$SessionAnswersTableCreateCompanionBuilder,
      $$SessionAnswersTableUpdateCompanionBuilder,
      (DbSessionAnswer, $$SessionAnswersTableReferences),
      DbSessionAnswer,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$LivesTimerTableCreateCompanionBuilder =
    LivesTimerCompanion Function({
      required String id,
      required int currentLives,
      Value<int?> regenAnchorAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$LivesTimerTableUpdateCompanionBuilder =
    LivesTimerCompanion Function({
      Value<String> id,
      Value<int> currentLives,
      Value<int?> regenAnchorAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$LivesTimerTableFilterComposer
    extends Composer<_$AppDatabase, $LivesTimerTable> {
  $$LivesTimerTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentLives => $composableBuilder(
    column: $table.currentLives,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get regenAnchorAt => $composableBuilder(
    column: $table.regenAnchorAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LivesTimerTableOrderingComposer
    extends Composer<_$AppDatabase, $LivesTimerTable> {
  $$LivesTimerTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentLives => $composableBuilder(
    column: $table.currentLives,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get regenAnchorAt => $composableBuilder(
    column: $table.regenAnchorAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LivesTimerTableAnnotationComposer
    extends Composer<_$AppDatabase, $LivesTimerTable> {
  $$LivesTimerTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get currentLives => $composableBuilder(
    column: $table.currentLives,
    builder: (column) => column,
  );

  GeneratedColumn<int> get regenAnchorAt => $composableBuilder(
    column: $table.regenAnchorAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LivesTimerTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LivesTimerTable,
          DbLivesTimer,
          $$LivesTimerTableFilterComposer,
          $$LivesTimerTableOrderingComposer,
          $$LivesTimerTableAnnotationComposer,
          $$LivesTimerTableCreateCompanionBuilder,
          $$LivesTimerTableUpdateCompanionBuilder,
          (
            DbLivesTimer,
            BaseReferences<_$AppDatabase, $LivesTimerTable, DbLivesTimer>,
          ),
          DbLivesTimer,
          PrefetchHooks Function()
        > {
  $$LivesTimerTableTableManager(_$AppDatabase db, $LivesTimerTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LivesTimerTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LivesTimerTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LivesTimerTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> currentLives = const Value.absent(),
                Value<int?> regenAnchorAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LivesTimerCompanion(
                id: id,
                currentLives: currentLives,
                regenAnchorAt: regenAnchorAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int currentLives,
                Value<int?> regenAnchorAt = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => LivesTimerCompanion.insert(
                id: id,
                currentLives: currentLives,
                regenAnchorAt: regenAnchorAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LivesTimerTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LivesTimerTable,
      DbLivesTimer,
      $$LivesTimerTableFilterComposer,
      $$LivesTimerTableOrderingComposer,
      $$LivesTimerTableAnnotationComposer,
      $$LivesTimerTableCreateCompanionBuilder,
      $$LivesTimerTableUpdateCompanionBuilder,
      (
        DbLivesTimer,
        BaseReferences<_$AppDatabase, $LivesTimerTable, DbLivesTimer>,
      ),
      DbLivesTimer,
      PrefetchHooks Function()
    >;
typedef $$StreakRecordTableCreateCompanionBuilder =
    StreakRecordCompanion Function({
      required String id,
      Value<int> currentStreak,
      Value<int> longestStreak,
      Value<String?> lastCompletedDate,
      Value<String?> runStartDate,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$StreakRecordTableUpdateCompanionBuilder =
    StreakRecordCompanion Function({
      Value<String> id,
      Value<int> currentStreak,
      Value<int> longestStreak,
      Value<String?> lastCompletedDate,
      Value<String?> runStartDate,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$StreakRecordTableFilterComposer
    extends Composer<_$AppDatabase, $StreakRecordTable> {
  $$StreakRecordTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentStreak => $composableBuilder(
    column: $table.currentStreak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get longestStreak => $composableBuilder(
    column: $table.longestStreak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastCompletedDate => $composableBuilder(
    column: $table.lastCompletedDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get runStartDate => $composableBuilder(
    column: $table.runStartDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StreakRecordTableOrderingComposer
    extends Composer<_$AppDatabase, $StreakRecordTable> {
  $$StreakRecordTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentStreak => $composableBuilder(
    column: $table.currentStreak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get longestStreak => $composableBuilder(
    column: $table.longestStreak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastCompletedDate => $composableBuilder(
    column: $table.lastCompletedDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get runStartDate => $composableBuilder(
    column: $table.runStartDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StreakRecordTableAnnotationComposer
    extends Composer<_$AppDatabase, $StreakRecordTable> {
  $$StreakRecordTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get currentStreak => $composableBuilder(
    column: $table.currentStreak,
    builder: (column) => column,
  );

  GeneratedColumn<int> get longestStreak => $composableBuilder(
    column: $table.longestStreak,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastCompletedDate => $composableBuilder(
    column: $table.lastCompletedDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get runStartDate => $composableBuilder(
    column: $table.runStartDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$StreakRecordTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StreakRecordTable,
          DbStreakRecord,
          $$StreakRecordTableFilterComposer,
          $$StreakRecordTableOrderingComposer,
          $$StreakRecordTableAnnotationComposer,
          $$StreakRecordTableCreateCompanionBuilder,
          $$StreakRecordTableUpdateCompanionBuilder,
          (
            DbStreakRecord,
            BaseReferences<_$AppDatabase, $StreakRecordTable, DbStreakRecord>,
          ),
          DbStreakRecord,
          PrefetchHooks Function()
        > {
  $$StreakRecordTableTableManager(_$AppDatabase db, $StreakRecordTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StreakRecordTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StreakRecordTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StreakRecordTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> currentStreak = const Value.absent(),
                Value<int> longestStreak = const Value.absent(),
                Value<String?> lastCompletedDate = const Value.absent(),
                Value<String?> runStartDate = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StreakRecordCompanion(
                id: id,
                currentStreak: currentStreak,
                longestStreak: longestStreak,
                lastCompletedDate: lastCompletedDate,
                runStartDate: runStartDate,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int> currentStreak = const Value.absent(),
                Value<int> longestStreak = const Value.absent(),
                Value<String?> lastCompletedDate = const Value.absent(),
                Value<String?> runStartDate = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => StreakRecordCompanion.insert(
                id: id,
                currentStreak: currentStreak,
                longestStreak: longestStreak,
                lastCompletedDate: lastCompletedDate,
                runStartDate: runStartDate,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StreakRecordTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StreakRecordTable,
      DbStreakRecord,
      $$StreakRecordTableFilterComposer,
      $$StreakRecordTableOrderingComposer,
      $$StreakRecordTableAnnotationComposer,
      $$StreakRecordTableCreateCompanionBuilder,
      $$StreakRecordTableUpdateCompanionBuilder,
      (
        DbStreakRecord,
        BaseReferences<_$AppDatabase, $StreakRecordTable, DbStreakRecord>,
      ),
      DbStreakRecord,
      PrefetchHooks Function()
    >;
typedef $$AchievementProgressTableCreateCompanionBuilder =
    AchievementProgressCompanion Function({
      required String achievementId,
      Value<bool> claimed,
      Value<int?> claimedAt,
      Value<int> rowid,
    });
typedef $$AchievementProgressTableUpdateCompanionBuilder =
    AchievementProgressCompanion Function({
      Value<String> achievementId,
      Value<bool> claimed,
      Value<int?> claimedAt,
      Value<int> rowid,
    });

class $$AchievementProgressTableFilterComposer
    extends Composer<_$AppDatabase, $AchievementProgressTable> {
  $$AchievementProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get achievementId => $composableBuilder(
    column: $table.achievementId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get claimed => $composableBuilder(
    column: $table.claimed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get claimedAt => $composableBuilder(
    column: $table.claimedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AchievementProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $AchievementProgressTable> {
  $$AchievementProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get achievementId => $composableBuilder(
    column: $table.achievementId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get claimed => $composableBuilder(
    column: $table.claimed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get claimedAt => $composableBuilder(
    column: $table.claimedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AchievementProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $AchievementProgressTable> {
  $$AchievementProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get achievementId => $composableBuilder(
    column: $table.achievementId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get claimed =>
      $composableBuilder(column: $table.claimed, builder: (column) => column);

  GeneratedColumn<int> get claimedAt =>
      $composableBuilder(column: $table.claimedAt, builder: (column) => column);
}

class $$AchievementProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AchievementProgressTable,
          DbAchievementProgress,
          $$AchievementProgressTableFilterComposer,
          $$AchievementProgressTableOrderingComposer,
          $$AchievementProgressTableAnnotationComposer,
          $$AchievementProgressTableCreateCompanionBuilder,
          $$AchievementProgressTableUpdateCompanionBuilder,
          (
            DbAchievementProgress,
            BaseReferences<
              _$AppDatabase,
              $AchievementProgressTable,
              DbAchievementProgress
            >,
          ),
          DbAchievementProgress,
          PrefetchHooks Function()
        > {
  $$AchievementProgressTableTableManager(
    _$AppDatabase db,
    $AchievementProgressTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AchievementProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AchievementProgressTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AchievementProgressTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> achievementId = const Value.absent(),
                Value<bool> claimed = const Value.absent(),
                Value<int?> claimedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AchievementProgressCompanion(
                achievementId: achievementId,
                claimed: claimed,
                claimedAt: claimedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String achievementId,
                Value<bool> claimed = const Value.absent(),
                Value<int?> claimedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AchievementProgressCompanion.insert(
                achievementId: achievementId,
                claimed: claimed,
                claimedAt: claimedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AchievementProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AchievementProgressTable,
      DbAchievementProgress,
      $$AchievementProgressTableFilterComposer,
      $$AchievementProgressTableOrderingComposer,
      $$AchievementProgressTableAnnotationComposer,
      $$AchievementProgressTableCreateCompanionBuilder,
      $$AchievementProgressTableUpdateCompanionBuilder,
      (
        DbAchievementProgress,
        BaseReferences<
          _$AppDatabase,
          $AchievementProgressTable,
          DbAchievementProgress
        >,
      ),
      DbAchievementProgress,
      PrefetchHooks Function()
    >;
typedef $$DailyChallengeRecordTableTableCreateCompanionBuilder =
    DailyChallengeRecordTableCompanion Function({
      required String dateKey,
      Value<String?> sessionId,
      required int seed,
      required int totalQuestions,
      Value<int> score,
      Value<bool> isCompleted,
      Value<bool> rewardClaimed,
      Value<int?> completedAt,
      Value<int> rowid,
    });
typedef $$DailyChallengeRecordTableTableUpdateCompanionBuilder =
    DailyChallengeRecordTableCompanion Function({
      Value<String> dateKey,
      Value<String?> sessionId,
      Value<int> seed,
      Value<int> totalQuestions,
      Value<int> score,
      Value<bool> isCompleted,
      Value<bool> rewardClaimed,
      Value<int?> completedAt,
      Value<int> rowid,
    });

class $$DailyChallengeRecordTableTableFilterComposer
    extends Composer<_$AppDatabase, $DailyChallengeRecordTableTable> {
  $$DailyChallengeRecordTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seed => $composableBuilder(
    column: $table.seed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalQuestions => $composableBuilder(
    column: $table.totalQuestions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get rewardClaimed => $composableBuilder(
    column: $table.rewardClaimed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyChallengeRecordTableTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyChallengeRecordTableTable> {
  $$DailyChallengeRecordTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seed => $composableBuilder(
    column: $table.seed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalQuestions => $composableBuilder(
    column: $table.totalQuestions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get rewardClaimed => $composableBuilder(
    column: $table.rewardClaimed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyChallengeRecordTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyChallengeRecordTableTable> {
  $$DailyChallengeRecordTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<int> get seed =>
      $composableBuilder(column: $table.seed, builder: (column) => column);

  GeneratedColumn<int> get totalQuestions => $composableBuilder(
    column: $table.totalQuestions,
    builder: (column) => column,
  );

  GeneratedColumn<int> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get rewardClaimed => $composableBuilder(
    column: $table.rewardClaimed,
    builder: (column) => column,
  );

  GeneratedColumn<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );
}

class $$DailyChallengeRecordTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyChallengeRecordTableTable,
          DbDailyChallengeRecord,
          $$DailyChallengeRecordTableTableFilterComposer,
          $$DailyChallengeRecordTableTableOrderingComposer,
          $$DailyChallengeRecordTableTableAnnotationComposer,
          $$DailyChallengeRecordTableTableCreateCompanionBuilder,
          $$DailyChallengeRecordTableTableUpdateCompanionBuilder,
          (
            DbDailyChallengeRecord,
            BaseReferences<
              _$AppDatabase,
              $DailyChallengeRecordTableTable,
              DbDailyChallengeRecord
            >,
          ),
          DbDailyChallengeRecord,
          PrefetchHooks Function()
        > {
  $$DailyChallengeRecordTableTableTableManager(
    _$AppDatabase db,
    $DailyChallengeRecordTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyChallengeRecordTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$DailyChallengeRecordTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DailyChallengeRecordTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> dateKey = const Value.absent(),
                Value<String?> sessionId = const Value.absent(),
                Value<int> seed = const Value.absent(),
                Value<int> totalQuestions = const Value.absent(),
                Value<int> score = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<bool> rewardClaimed = const Value.absent(),
                Value<int?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyChallengeRecordTableCompanion(
                dateKey: dateKey,
                sessionId: sessionId,
                seed: seed,
                totalQuestions: totalQuestions,
                score: score,
                isCompleted: isCompleted,
                rewardClaimed: rewardClaimed,
                completedAt: completedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String dateKey,
                Value<String?> sessionId = const Value.absent(),
                required int seed,
                required int totalQuestions,
                Value<int> score = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<bool> rewardClaimed = const Value.absent(),
                Value<int?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyChallengeRecordTableCompanion.insert(
                dateKey: dateKey,
                sessionId: sessionId,
                seed: seed,
                totalQuestions: totalQuestions,
                score: score,
                isCompleted: isCompleted,
                rewardClaimed: rewardClaimed,
                completedAt: completedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyChallengeRecordTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyChallengeRecordTableTable,
      DbDailyChallengeRecord,
      $$DailyChallengeRecordTableTableFilterComposer,
      $$DailyChallengeRecordTableTableOrderingComposer,
      $$DailyChallengeRecordTableTableAnnotationComposer,
      $$DailyChallengeRecordTableTableCreateCompanionBuilder,
      $$DailyChallengeRecordTableTableUpdateCompanionBuilder,
      (
        DbDailyChallengeRecord,
        BaseReferences<
          _$AppDatabase,
          $DailyChallengeRecordTableTable,
          DbDailyChallengeRecord
        >,
      ),
      DbDailyChallengeRecord,
      PrefetchHooks Function()
    >;
typedef $$AppMetaTableCreateCompanionBuilder =
    AppMetaCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppMetaTableUpdateCompanionBuilder =
    AppMetaCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppMetaTableFilterComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppMetaTableOrderingComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppMetaTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppMetaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppMetaTable,
          DbAppMeta,
          $$AppMetaTableFilterComposer,
          $$AppMetaTableOrderingComposer,
          $$AppMetaTableAnnotationComposer,
          $$AppMetaTableCreateCompanionBuilder,
          $$AppMetaTableUpdateCompanionBuilder,
          (DbAppMeta, BaseReferences<_$AppDatabase, $AppMetaTable, DbAppMeta>),
          DbAppMeta,
          PrefetchHooks Function()
        > {
  $$AppMetaTableTableManager(_$AppDatabase db, $AppMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppMetaCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) =>
                  AppMetaCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppMetaTable,
      DbAppMeta,
      $$AppMetaTableFilterComposer,
      $$AppMetaTableOrderingComposer,
      $$AppMetaTableAnnotationComposer,
      $$AppMetaTableCreateCompanionBuilder,
      $$AppMetaTableUpdateCompanionBuilder,
      (DbAppMeta, BaseReferences<_$AppDatabase, $AppMetaTable, DbAppMeta>),
      DbAppMeta,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PlayerProgressTableTableManager get playerProgress =>
      $$PlayerProgressTableTableManager(_db, _db.playerProgress);
  $$LevelProgressTableTableManager get levelProgress =>
      $$LevelProgressTableTableManager(_db, _db.levelProgress);
  $$RewardLedgerTableTableManager get rewardLedger =>
      $$RewardLedgerTableTableManager(_db, _db.rewardLedger);
  $$QuizSessionsTableTableManager get quizSessions =>
      $$QuizSessionsTableTableManager(_db, _db.quizSessions);
  $$SessionAnswersTableTableManager get sessionAnswers =>
      $$SessionAnswersTableTableManager(_db, _db.sessionAnswers);
  $$LivesTimerTableTableManager get livesTimer =>
      $$LivesTimerTableTableManager(_db, _db.livesTimer);
  $$StreakRecordTableTableManager get streakRecord =>
      $$StreakRecordTableTableManager(_db, _db.streakRecord);
  $$AchievementProgressTableTableManager get achievementProgress =>
      $$AchievementProgressTableTableManager(_db, _db.achievementProgress);
  $$DailyChallengeRecordTableTableTableManager get dailyChallengeRecordTable =>
      $$DailyChallengeRecordTableTableTableManager(
        _db,
        _db.dailyChallengeRecordTable,
      );
  $$AppMetaTableTableManager get appMeta =>
      $$AppMetaTableTableManager(_db, _db.appMeta);
}
