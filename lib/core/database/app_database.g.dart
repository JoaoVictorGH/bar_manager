// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CategoriasTable extends Categorias
    with TableInfo<$CategoriasTable, Categoria> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _descricaoMeta = const VerificationMeta(
    'descricao',
  );
  @override
  late final GeneratedColumn<String> descricao = GeneratedColumn<String>(
    'descricao',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _precoPadraoMeta = const VerificationMeta(
    'precoPadrao',
  );
  @override
  late final GeneratedColumn<double> precoPadrao = GeneratedColumn<double>(
    'preco_padrao',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _ativoMeta = const VerificationMeta('ativo');
  @override
  late final GeneratedColumn<bool> ativo = GeneratedColumn<bool>(
    'ativo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ativo" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nome,
    descricao,
    precoPadrao,
    ativo,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categorias';
  @override
  VerificationContext validateIntegrity(
    Insertable<Categoria> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('descricao')) {
      context.handle(
        _descricaoMeta,
        descricao.isAcceptableOrUnknown(data['descricao']!, _descricaoMeta),
      );
    }
    if (data.containsKey('preco_padrao')) {
      context.handle(
        _precoPadraoMeta,
        precoPadrao.isAcceptableOrUnknown(
          data['preco_padrao']!,
          _precoPadraoMeta,
        ),
      );
    }
    if (data.containsKey('ativo')) {
      context.handle(
        _ativoMeta,
        ativo.isAcceptableOrUnknown(data['ativo']!, _ativoMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Categoria map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Categoria(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      nome:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}nome'],
          )!,
      descricao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}descricao'],
      ),
      precoPadrao:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}preco_padrao'],
          )!,
      ativo:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}ativo'],
          )!,
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $CategoriasTable createAlias(String alias) {
    return $CategoriasTable(attachedDatabase, alias);
  }
}

class Categoria extends DataClass implements Insertable<Categoria> {
  final int id;
  final String nome;
  final String? descricao;
  final double precoPadrao;
  final bool ativo;
  final DateTime createdAt;
  final DateTime? updatedAt;
  const Categoria({
    required this.id,
    required this.nome,
    this.descricao,
    required this.precoPadrao,
    required this.ativo,
    required this.createdAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nome'] = Variable<String>(nome);
    if (!nullToAbsent || descricao != null) {
      map['descricao'] = Variable<String>(descricao);
    }
    map['preco_padrao'] = Variable<double>(precoPadrao);
    map['ativo'] = Variable<bool>(ativo);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  CategoriasCompanion toCompanion(bool nullToAbsent) {
    return CategoriasCompanion(
      id: Value(id),
      nome: Value(nome),
      descricao:
          descricao == null && nullToAbsent
              ? const Value.absent()
              : Value(descricao),
      precoPadrao: Value(precoPadrao),
      ativo: Value(ativo),
      createdAt: Value(createdAt),
      updatedAt:
          updatedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(updatedAt),
    );
  }

  factory Categoria.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Categoria(
      id: serializer.fromJson<int>(json['id']),
      nome: serializer.fromJson<String>(json['nome']),
      descricao: serializer.fromJson<String?>(json['descricao']),
      precoPadrao: serializer.fromJson<double>(json['precoPadrao']),
      ativo: serializer.fromJson<bool>(json['ativo']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nome': serializer.toJson<String>(nome),
      'descricao': serializer.toJson<String?>(descricao),
      'precoPadrao': serializer.toJson<double>(precoPadrao),
      'ativo': serializer.toJson<bool>(ativo),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  Categoria copyWith({
    int? id,
    String? nome,
    Value<String?> descricao = const Value.absent(),
    double? precoPadrao,
    bool? ativo,
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => Categoria(
    id: id ?? this.id,
    nome: nome ?? this.nome,
    descricao: descricao.present ? descricao.value : this.descricao,
    precoPadrao: precoPadrao ?? this.precoPadrao,
    ativo: ativo ?? this.ativo,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  Categoria copyWithCompanion(CategoriasCompanion data) {
    return Categoria(
      id: data.id.present ? data.id.value : this.id,
      nome: data.nome.present ? data.nome.value : this.nome,
      descricao: data.descricao.present ? data.descricao.value : this.descricao,
      precoPadrao:
          data.precoPadrao.present ? data.precoPadrao.value : this.precoPadrao,
      ativo: data.ativo.present ? data.ativo.value : this.ativo,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Categoria(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('descricao: $descricao, ')
          ..write('precoPadrao: $precoPadrao, ')
          ..write('ativo: $ativo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nome,
    descricao,
    precoPadrao,
    ativo,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Categoria &&
          other.id == this.id &&
          other.nome == this.nome &&
          other.descricao == this.descricao &&
          other.precoPadrao == this.precoPadrao &&
          other.ativo == this.ativo &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CategoriasCompanion extends UpdateCompanion<Categoria> {
  final Value<int> id;
  final Value<String> nome;
  final Value<String?> descricao;
  final Value<double> precoPadrao;
  final Value<bool> ativo;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  const CategoriasCompanion({
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.descricao = const Value.absent(),
    this.precoPadrao = const Value.absent(),
    this.ativo = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  CategoriasCompanion.insert({
    this.id = const Value.absent(),
    required String nome,
    this.descricao = const Value.absent(),
    this.precoPadrao = const Value.absent(),
    this.ativo = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : nome = Value(nome);
  static Insertable<Categoria> custom({
    Expression<int>? id,
    Expression<String>? nome,
    Expression<String>? descricao,
    Expression<double>? precoPadrao,
    Expression<bool>? ativo,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (descricao != null) 'descricao': descricao,
      if (precoPadrao != null) 'preco_padrao': precoPadrao,
      if (ativo != null) 'ativo': ativo,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  CategoriasCompanion copyWith({
    Value<int>? id,
    Value<String>? nome,
    Value<String?>? descricao,
    Value<double>? precoPadrao,
    Value<bool>? ativo,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
  }) {
    return CategoriasCompanion(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      descricao: descricao ?? this.descricao,
      precoPadrao: precoPadrao ?? this.precoPadrao,
      ativo: ativo ?? this.ativo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (descricao.present) {
      map['descricao'] = Variable<String>(descricao.value);
    }
    if (precoPadrao.present) {
      map['preco_padrao'] = Variable<double>(precoPadrao.value);
    }
    if (ativo.present) {
      map['ativo'] = Variable<bool>(ativo.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriasCompanion(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('descricao: $descricao, ')
          ..write('precoPadrao: $precoPadrao, ')
          ..write('ativo: $ativo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ProdutosTable extends Produtos with TableInfo<$ProdutosTable, Produto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProdutosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descricaoMeta = const VerificationMeta(
    'descricao',
  );
  @override
  late final GeneratedColumn<String> descricao = GeneratedColumn<String>(
    'descricao',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoriaIdMeta = const VerificationMeta(
    'categoriaId',
  );
  @override
  late final GeneratedColumn<int> categoriaId = GeneratedColumn<int>(
    'categoria_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categorias (id)',
    ),
  );
  static const VerificationMeta _precoMeta = const VerificationMeta('preco');
  @override
  late final GeneratedColumn<double> preco = GeneratedColumn<double>(
    'preco',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _precoCustoMeta = const VerificationMeta(
    'precoCusto',
  );
  @override
  late final GeneratedColumn<double> precoCusto = GeneratedColumn<double>(
    'preco_custo',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _markupPercentualMeta = const VerificationMeta(
    'markupPercentual',
  );
  @override
  late final GeneratedColumn<double> markupPercentual = GeneratedColumn<double>(
    'markup_percentual',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(100),
  );
  static const VerificationMeta _rendimentoLoteMeta = const VerificationMeta(
    'rendimentoLote',
  );
  @override
  late final GeneratedColumn<double> rendimentoLote = GeneratedColumn<double>(
    'rendimento_lote',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ativoMeta = const VerificationMeta('ativo');
  @override
  late final GeneratedColumn<bool> ativo = GeneratedColumn<bool>(
    'ativo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ativo" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _controlaEstoqueMeta = const VerificationMeta(
    'controlaEstoque',
  );
  @override
  late final GeneratedColumn<bool> controlaEstoque = GeneratedColumn<bool>(
    'controla_estoque',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("controla_estoque" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _observacoesMeta = const VerificationMeta(
    'observacoes',
  );
  @override
  late final GeneratedColumn<String> observacoes = GeneratedColumn<String>(
    'observacoes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nome,
    descricao,
    categoriaId,
    preco,
    precoCusto,
    markupPercentual,
    rendimentoLote,
    tipo,
    ativo,
    controlaEstoque,
    observacoes,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'produtos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Produto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('descricao')) {
      context.handle(
        _descricaoMeta,
        descricao.isAcceptableOrUnknown(data['descricao']!, _descricaoMeta),
      );
    }
    if (data.containsKey('categoria_id')) {
      context.handle(
        _categoriaIdMeta,
        categoriaId.isAcceptableOrUnknown(
          data['categoria_id']!,
          _categoriaIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoriaIdMeta);
    }
    if (data.containsKey('preco')) {
      context.handle(
        _precoMeta,
        preco.isAcceptableOrUnknown(data['preco']!, _precoMeta),
      );
    } else if (isInserting) {
      context.missing(_precoMeta);
    }
    if (data.containsKey('preco_custo')) {
      context.handle(
        _precoCustoMeta,
        precoCusto.isAcceptableOrUnknown(data['preco_custo']!, _precoCustoMeta),
      );
    }
    if (data.containsKey('markup_percentual')) {
      context.handle(
        _markupPercentualMeta,
        markupPercentual.isAcceptableOrUnknown(
          data['markup_percentual']!,
          _markupPercentualMeta,
        ),
      );
    }
    if (data.containsKey('rendimento_lote')) {
      context.handle(
        _rendimentoLoteMeta,
        rendimentoLote.isAcceptableOrUnknown(
          data['rendimento_lote']!,
          _rendimentoLoteMeta,
        ),
      );
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('ativo')) {
      context.handle(
        _ativoMeta,
        ativo.isAcceptableOrUnknown(data['ativo']!, _ativoMeta),
      );
    }
    if (data.containsKey('controla_estoque')) {
      context.handle(
        _controlaEstoqueMeta,
        controlaEstoque.isAcceptableOrUnknown(
          data['controla_estoque']!,
          _controlaEstoqueMeta,
        ),
      );
    }
    if (data.containsKey('observacoes')) {
      context.handle(
        _observacoesMeta,
        observacoes.isAcceptableOrUnknown(
          data['observacoes']!,
          _observacoesMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Produto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Produto(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      nome:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}nome'],
          )!,
      descricao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}descricao'],
      ),
      categoriaId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}categoria_id'],
          )!,
      preco:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}preco'],
          )!,
      precoCusto:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}preco_custo'],
          )!,
      markupPercentual:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}markup_percentual'],
          )!,
      rendimentoLote:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}rendimento_lote'],
          )!,
      tipo:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}tipo'],
          )!,
      ativo:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}ativo'],
          )!,
      controlaEstoque:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}controla_estoque'],
          )!,
      observacoes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observacoes'],
      ),
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $ProdutosTable createAlias(String alias) {
    return $ProdutosTable(attachedDatabase, alias);
  }
}

class Produto extends DataClass implements Insertable<Produto> {
  final int id;
  final String nome;
  final String? descricao;
  final int categoriaId;
  final double preco;
  final double precoCusto;
  final double markupPercentual;
  final double rendimentoLote;
  final String tipo;
  final bool ativo;
  final bool controlaEstoque;
  final String? observacoes;
  final DateTime createdAt;
  final DateTime? updatedAt;
  const Produto({
    required this.id,
    required this.nome,
    this.descricao,
    required this.categoriaId,
    required this.preco,
    required this.precoCusto,
    required this.markupPercentual,
    required this.rendimentoLote,
    required this.tipo,
    required this.ativo,
    required this.controlaEstoque,
    this.observacoes,
    required this.createdAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nome'] = Variable<String>(nome);
    if (!nullToAbsent || descricao != null) {
      map['descricao'] = Variable<String>(descricao);
    }
    map['categoria_id'] = Variable<int>(categoriaId);
    map['preco'] = Variable<double>(preco);
    map['preco_custo'] = Variable<double>(precoCusto);
    map['markup_percentual'] = Variable<double>(markupPercentual);
    map['rendimento_lote'] = Variable<double>(rendimentoLote);
    map['tipo'] = Variable<String>(tipo);
    map['ativo'] = Variable<bool>(ativo);
    map['controla_estoque'] = Variable<bool>(controlaEstoque);
    if (!nullToAbsent || observacoes != null) {
      map['observacoes'] = Variable<String>(observacoes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  ProdutosCompanion toCompanion(bool nullToAbsent) {
    return ProdutosCompanion(
      id: Value(id),
      nome: Value(nome),
      descricao:
          descricao == null && nullToAbsent
              ? const Value.absent()
              : Value(descricao),
      categoriaId: Value(categoriaId),
      preco: Value(preco),
      precoCusto: Value(precoCusto),
      markupPercentual: Value(markupPercentual),
      rendimentoLote: Value(rendimentoLote),
      tipo: Value(tipo),
      ativo: Value(ativo),
      controlaEstoque: Value(controlaEstoque),
      observacoes:
          observacoes == null && nullToAbsent
              ? const Value.absent()
              : Value(observacoes),
      createdAt: Value(createdAt),
      updatedAt:
          updatedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(updatedAt),
    );
  }

  factory Produto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Produto(
      id: serializer.fromJson<int>(json['id']),
      nome: serializer.fromJson<String>(json['nome']),
      descricao: serializer.fromJson<String?>(json['descricao']),
      categoriaId: serializer.fromJson<int>(json['categoriaId']),
      preco: serializer.fromJson<double>(json['preco']),
      precoCusto: serializer.fromJson<double>(json['precoCusto']),
      markupPercentual: serializer.fromJson<double>(json['markupPercentual']),
      rendimentoLote: serializer.fromJson<double>(json['rendimentoLote']),
      tipo: serializer.fromJson<String>(json['tipo']),
      ativo: serializer.fromJson<bool>(json['ativo']),
      controlaEstoque: serializer.fromJson<bool>(json['controlaEstoque']),
      observacoes: serializer.fromJson<String?>(json['observacoes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nome': serializer.toJson<String>(nome),
      'descricao': serializer.toJson<String?>(descricao),
      'categoriaId': serializer.toJson<int>(categoriaId),
      'preco': serializer.toJson<double>(preco),
      'precoCusto': serializer.toJson<double>(precoCusto),
      'markupPercentual': serializer.toJson<double>(markupPercentual),
      'rendimentoLote': serializer.toJson<double>(rendimentoLote),
      'tipo': serializer.toJson<String>(tipo),
      'ativo': serializer.toJson<bool>(ativo),
      'controlaEstoque': serializer.toJson<bool>(controlaEstoque),
      'observacoes': serializer.toJson<String?>(observacoes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  Produto copyWith({
    int? id,
    String? nome,
    Value<String?> descricao = const Value.absent(),
    int? categoriaId,
    double? preco,
    double? precoCusto,
    double? markupPercentual,
    double? rendimentoLote,
    String? tipo,
    bool? ativo,
    bool? controlaEstoque,
    Value<String?> observacoes = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => Produto(
    id: id ?? this.id,
    nome: nome ?? this.nome,
    descricao: descricao.present ? descricao.value : this.descricao,
    categoriaId: categoriaId ?? this.categoriaId,
    preco: preco ?? this.preco,
    precoCusto: precoCusto ?? this.precoCusto,
    markupPercentual: markupPercentual ?? this.markupPercentual,
    rendimentoLote: rendimentoLote ?? this.rendimentoLote,
    tipo: tipo ?? this.tipo,
    ativo: ativo ?? this.ativo,
    controlaEstoque: controlaEstoque ?? this.controlaEstoque,
    observacoes: observacoes.present ? observacoes.value : this.observacoes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  Produto copyWithCompanion(ProdutosCompanion data) {
    return Produto(
      id: data.id.present ? data.id.value : this.id,
      nome: data.nome.present ? data.nome.value : this.nome,
      descricao: data.descricao.present ? data.descricao.value : this.descricao,
      categoriaId:
          data.categoriaId.present ? data.categoriaId.value : this.categoriaId,
      preco: data.preco.present ? data.preco.value : this.preco,
      precoCusto:
          data.precoCusto.present ? data.precoCusto.value : this.precoCusto,
      markupPercentual:
          data.markupPercentual.present
              ? data.markupPercentual.value
              : this.markupPercentual,
      rendimentoLote:
          data.rendimentoLote.present
              ? data.rendimentoLote.value
              : this.rendimentoLote,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      ativo: data.ativo.present ? data.ativo.value : this.ativo,
      controlaEstoque:
          data.controlaEstoque.present
              ? data.controlaEstoque.value
              : this.controlaEstoque,
      observacoes:
          data.observacoes.present ? data.observacoes.value : this.observacoes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Produto(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('descricao: $descricao, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('preco: $preco, ')
          ..write('precoCusto: $precoCusto, ')
          ..write('markupPercentual: $markupPercentual, ')
          ..write('rendimentoLote: $rendimentoLote, ')
          ..write('tipo: $tipo, ')
          ..write('ativo: $ativo, ')
          ..write('controlaEstoque: $controlaEstoque, ')
          ..write('observacoes: $observacoes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nome,
    descricao,
    categoriaId,
    preco,
    precoCusto,
    markupPercentual,
    rendimentoLote,
    tipo,
    ativo,
    controlaEstoque,
    observacoes,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Produto &&
          other.id == this.id &&
          other.nome == this.nome &&
          other.descricao == this.descricao &&
          other.categoriaId == this.categoriaId &&
          other.preco == this.preco &&
          other.precoCusto == this.precoCusto &&
          other.markupPercentual == this.markupPercentual &&
          other.rendimentoLote == this.rendimentoLote &&
          other.tipo == this.tipo &&
          other.ativo == this.ativo &&
          other.controlaEstoque == this.controlaEstoque &&
          other.observacoes == this.observacoes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ProdutosCompanion extends UpdateCompanion<Produto> {
  final Value<int> id;
  final Value<String> nome;
  final Value<String?> descricao;
  final Value<int> categoriaId;
  final Value<double> preco;
  final Value<double> precoCusto;
  final Value<double> markupPercentual;
  final Value<double> rendimentoLote;
  final Value<String> tipo;
  final Value<bool> ativo;
  final Value<bool> controlaEstoque;
  final Value<String?> observacoes;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  const ProdutosCompanion({
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.descricao = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.preco = const Value.absent(),
    this.precoCusto = const Value.absent(),
    this.markupPercentual = const Value.absent(),
    this.rendimentoLote = const Value.absent(),
    this.tipo = const Value.absent(),
    this.ativo = const Value.absent(),
    this.controlaEstoque = const Value.absent(),
    this.observacoes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ProdutosCompanion.insert({
    this.id = const Value.absent(),
    required String nome,
    this.descricao = const Value.absent(),
    required int categoriaId,
    required double preco,
    this.precoCusto = const Value.absent(),
    this.markupPercentual = const Value.absent(),
    this.rendimentoLote = const Value.absent(),
    required String tipo,
    this.ativo = const Value.absent(),
    this.controlaEstoque = const Value.absent(),
    this.observacoes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : nome = Value(nome),
       categoriaId = Value(categoriaId),
       preco = Value(preco),
       tipo = Value(tipo);
  static Insertable<Produto> custom({
    Expression<int>? id,
    Expression<String>? nome,
    Expression<String>? descricao,
    Expression<int>? categoriaId,
    Expression<double>? preco,
    Expression<double>? precoCusto,
    Expression<double>? markupPercentual,
    Expression<double>? rendimentoLote,
    Expression<String>? tipo,
    Expression<bool>? ativo,
    Expression<bool>? controlaEstoque,
    Expression<String>? observacoes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (descricao != null) 'descricao': descricao,
      if (categoriaId != null) 'categoria_id': categoriaId,
      if (preco != null) 'preco': preco,
      if (precoCusto != null) 'preco_custo': precoCusto,
      if (markupPercentual != null) 'markup_percentual': markupPercentual,
      if (rendimentoLote != null) 'rendimento_lote': rendimentoLote,
      if (tipo != null) 'tipo': tipo,
      if (ativo != null) 'ativo': ativo,
      if (controlaEstoque != null) 'controla_estoque': controlaEstoque,
      if (observacoes != null) 'observacoes': observacoes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ProdutosCompanion copyWith({
    Value<int>? id,
    Value<String>? nome,
    Value<String?>? descricao,
    Value<int>? categoriaId,
    Value<double>? preco,
    Value<double>? precoCusto,
    Value<double>? markupPercentual,
    Value<double>? rendimentoLote,
    Value<String>? tipo,
    Value<bool>? ativo,
    Value<bool>? controlaEstoque,
    Value<String?>? observacoes,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
  }) {
    return ProdutosCompanion(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      descricao: descricao ?? this.descricao,
      categoriaId: categoriaId ?? this.categoriaId,
      preco: preco ?? this.preco,
      precoCusto: precoCusto ?? this.precoCusto,
      markupPercentual: markupPercentual ?? this.markupPercentual,
      rendimentoLote: rendimentoLote ?? this.rendimentoLote,
      tipo: tipo ?? this.tipo,
      ativo: ativo ?? this.ativo,
      controlaEstoque: controlaEstoque ?? this.controlaEstoque,
      observacoes: observacoes ?? this.observacoes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (descricao.present) {
      map['descricao'] = Variable<String>(descricao.value);
    }
    if (categoriaId.present) {
      map['categoria_id'] = Variable<int>(categoriaId.value);
    }
    if (preco.present) {
      map['preco'] = Variable<double>(preco.value);
    }
    if (precoCusto.present) {
      map['preco_custo'] = Variable<double>(precoCusto.value);
    }
    if (markupPercentual.present) {
      map['markup_percentual'] = Variable<double>(markupPercentual.value);
    }
    if (rendimentoLote.present) {
      map['rendimento_lote'] = Variable<double>(rendimentoLote.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (ativo.present) {
      map['ativo'] = Variable<bool>(ativo.value);
    }
    if (controlaEstoque.present) {
      map['controla_estoque'] = Variable<bool>(controlaEstoque.value);
    }
    if (observacoes.present) {
      map['observacoes'] = Variable<String>(observacoes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProdutosCompanion(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('descricao: $descricao, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('preco: $preco, ')
          ..write('precoCusto: $precoCusto, ')
          ..write('markupPercentual: $markupPercentual, ')
          ..write('rendimentoLote: $rendimentoLote, ')
          ..write('tipo: $tipo, ')
          ..write('ativo: $ativo, ')
          ..write('controlaEstoque: $controlaEstoque, ')
          ..write('observacoes: $observacoes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $CardapiosTable extends Cardapios
    with TableInfo<$CardapiosTable, Cardapio> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardapiosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<String> data = GeneratedColumn<String>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ativoMeta = const VerificationMeta('ativo');
  @override
  late final GeneratedColumn<bool> ativo = GeneratedColumn<bool>(
    'ativo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ativo" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _arquivadoMeta = const VerificationMeta(
    'arquivado',
  );
  @override
  late final GeneratedColumn<bool> arquivado = GeneratedColumn<bool>(
    'arquivado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("arquivado" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nome,
    data,
    ativo,
    arquivado,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cardapios';
  @override
  VerificationContext validateIntegrity(
    Insertable<Cardapio> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    if (data.containsKey('ativo')) {
      context.handle(
        _ativoMeta,
        ativo.isAcceptableOrUnknown(data['ativo']!, _ativoMeta),
      );
    }
    if (data.containsKey('arquivado')) {
      context.handle(
        _arquivadoMeta,
        arquivado.isAcceptableOrUnknown(data['arquivado']!, _arquivadoMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Cardapio map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Cardapio(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      nome:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}nome'],
          )!,
      data:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}data'],
          )!,
      ativo:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}ativo'],
          )!,
      arquivado:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}arquivado'],
          )!,
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $CardapiosTable createAlias(String alias) {
    return $CardapiosTable(attachedDatabase, alias);
  }
}

class Cardapio extends DataClass implements Insertable<Cardapio> {
  final int id;
  final String nome;
  final String data;
  final bool ativo;
  final bool arquivado;
  final DateTime createdAt;
  final DateTime? updatedAt;
  const Cardapio({
    required this.id,
    required this.nome,
    required this.data,
    required this.ativo,
    required this.arquivado,
    required this.createdAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nome'] = Variable<String>(nome);
    map['data'] = Variable<String>(data);
    map['ativo'] = Variable<bool>(ativo);
    map['arquivado'] = Variable<bool>(arquivado);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  CardapiosCompanion toCompanion(bool nullToAbsent) {
    return CardapiosCompanion(
      id: Value(id),
      nome: Value(nome),
      data: Value(data),
      ativo: Value(ativo),
      arquivado: Value(arquivado),
      createdAt: Value(createdAt),
      updatedAt:
          updatedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(updatedAt),
    );
  }

  factory Cardapio.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Cardapio(
      id: serializer.fromJson<int>(json['id']),
      nome: serializer.fromJson<String>(json['nome']),
      data: serializer.fromJson<String>(json['data']),
      ativo: serializer.fromJson<bool>(json['ativo']),
      arquivado: serializer.fromJson<bool>(json['arquivado']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nome': serializer.toJson<String>(nome),
      'data': serializer.toJson<String>(data),
      'ativo': serializer.toJson<bool>(ativo),
      'arquivado': serializer.toJson<bool>(arquivado),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  Cardapio copyWith({
    int? id,
    String? nome,
    String? data,
    bool? ativo,
    bool? arquivado,
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => Cardapio(
    id: id ?? this.id,
    nome: nome ?? this.nome,
    data: data ?? this.data,
    ativo: ativo ?? this.ativo,
    arquivado: arquivado ?? this.arquivado,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  Cardapio copyWithCompanion(CardapiosCompanion data) {
    return Cardapio(
      id: data.id.present ? data.id.value : this.id,
      nome: data.nome.present ? data.nome.value : this.nome,
      data: data.data.present ? data.data.value : this.data,
      ativo: data.ativo.present ? data.ativo.value : this.ativo,
      arquivado: data.arquivado.present ? data.arquivado.value : this.arquivado,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Cardapio(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('data: $data, ')
          ..write('ativo: $ativo, ')
          ..write('arquivado: $arquivado, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, nome, data, ativo, arquivado, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Cardapio &&
          other.id == this.id &&
          other.nome == this.nome &&
          other.data == this.data &&
          other.ativo == this.ativo &&
          other.arquivado == this.arquivado &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CardapiosCompanion extends UpdateCompanion<Cardapio> {
  final Value<int> id;
  final Value<String> nome;
  final Value<String> data;
  final Value<bool> ativo;
  final Value<bool> arquivado;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  const CardapiosCompanion({
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.data = const Value.absent(),
    this.ativo = const Value.absent(),
    this.arquivado = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  CardapiosCompanion.insert({
    this.id = const Value.absent(),
    required String nome,
    required String data,
    this.ativo = const Value.absent(),
    this.arquivado = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : nome = Value(nome),
       data = Value(data);
  static Insertable<Cardapio> custom({
    Expression<int>? id,
    Expression<String>? nome,
    Expression<String>? data,
    Expression<bool>? ativo,
    Expression<bool>? arquivado,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (data != null) 'data': data,
      if (ativo != null) 'ativo': ativo,
      if (arquivado != null) 'arquivado': arquivado,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  CardapiosCompanion copyWith({
    Value<int>? id,
    Value<String>? nome,
    Value<String>? data,
    Value<bool>? ativo,
    Value<bool>? arquivado,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
  }) {
    return CardapiosCompanion(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      data: data ?? this.data,
      ativo: ativo ?? this.ativo,
      arquivado: arquivado ?? this.arquivado,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(data.value);
    }
    if (ativo.present) {
      map['ativo'] = Variable<bool>(ativo.value);
    }
    if (arquivado.present) {
      map['arquivado'] = Variable<bool>(arquivado.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardapiosCompanion(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('data: $data, ')
          ..write('ativo: $ativo, ')
          ..write('arquivado: $arquivado, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ItensCardapioTable extends ItensCardapio
    with TableInfo<$ItensCardapioTable, ItensCardapioData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItensCardapioTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _cardapioIdMeta = const VerificationMeta(
    'cardapioId',
  );
  @override
  late final GeneratedColumn<int> cardapioId = GeneratedColumn<int>(
    'cardapio_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cardapios (id)',
    ),
  );
  static const VerificationMeta _produtoIdMeta = const VerificationMeta(
    'produtoId',
  );
  @override
  late final GeneratedColumn<int> produtoId = GeneratedColumn<int>(
    'produto_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES produtos (id)',
    ),
  );
  static const VerificationMeta _quantidadeDisponivelMeta =
      const VerificationMeta('quantidadeDisponivel');
  @override
  late final GeneratedColumn<double> quantidadeDisponivel =
      GeneratedColumn<double>(
        'quantidade_disponivel',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _precoMeta = const VerificationMeta('preco');
  @override
  late final GeneratedColumn<double> preco = GeneratedColumn<double>(
    'preco',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    cardapioId,
    produtoId,
    quantidadeDisponivel,
    preco,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'itens_cardapio';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItensCardapioData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('cardapio_id')) {
      context.handle(
        _cardapioIdMeta,
        cardapioId.isAcceptableOrUnknown(data['cardapio_id']!, _cardapioIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardapioIdMeta);
    }
    if (data.containsKey('produto_id')) {
      context.handle(
        _produtoIdMeta,
        produtoId.isAcceptableOrUnknown(data['produto_id']!, _produtoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_produtoIdMeta);
    }
    if (data.containsKey('quantidade_disponivel')) {
      context.handle(
        _quantidadeDisponivelMeta,
        quantidadeDisponivel.isAcceptableOrUnknown(
          data['quantidade_disponivel']!,
          _quantidadeDisponivelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantidadeDisponivelMeta);
    }
    if (data.containsKey('preco')) {
      context.handle(
        _precoMeta,
        preco.isAcceptableOrUnknown(data['preco']!, _precoMeta),
      );
    } else if (isInserting) {
      context.missing(_precoMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ItensCardapioData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItensCardapioData(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      cardapioId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}cardapio_id'],
          )!,
      produtoId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}produto_id'],
          )!,
      quantidadeDisponivel:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}quantidade_disponivel'],
          )!,
      preco:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}preco'],
          )!,
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $ItensCardapioTable createAlias(String alias) {
    return $ItensCardapioTable(attachedDatabase, alias);
  }
}

class ItensCardapioData extends DataClass
    implements Insertable<ItensCardapioData> {
  final int id;
  final int cardapioId;
  final int produtoId;
  final double quantidadeDisponivel;
  final double preco;
  final DateTime createdAt;
  final DateTime? updatedAt;
  const ItensCardapioData({
    required this.id,
    required this.cardapioId,
    required this.produtoId,
    required this.quantidadeDisponivel,
    required this.preco,
    required this.createdAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['cardapio_id'] = Variable<int>(cardapioId);
    map['produto_id'] = Variable<int>(produtoId);
    map['quantidade_disponivel'] = Variable<double>(quantidadeDisponivel);
    map['preco'] = Variable<double>(preco);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  ItensCardapioCompanion toCompanion(bool nullToAbsent) {
    return ItensCardapioCompanion(
      id: Value(id),
      cardapioId: Value(cardapioId),
      produtoId: Value(produtoId),
      quantidadeDisponivel: Value(quantidadeDisponivel),
      preco: Value(preco),
      createdAt: Value(createdAt),
      updatedAt:
          updatedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(updatedAt),
    );
  }

  factory ItensCardapioData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItensCardapioData(
      id: serializer.fromJson<int>(json['id']),
      cardapioId: serializer.fromJson<int>(json['cardapioId']),
      produtoId: serializer.fromJson<int>(json['produtoId']),
      quantidadeDisponivel: serializer.fromJson<double>(
        json['quantidadeDisponivel'],
      ),
      preco: serializer.fromJson<double>(json['preco']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cardapioId': serializer.toJson<int>(cardapioId),
      'produtoId': serializer.toJson<int>(produtoId),
      'quantidadeDisponivel': serializer.toJson<double>(quantidadeDisponivel),
      'preco': serializer.toJson<double>(preco),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  ItensCardapioData copyWith({
    int? id,
    int? cardapioId,
    int? produtoId,
    double? quantidadeDisponivel,
    double? preco,
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => ItensCardapioData(
    id: id ?? this.id,
    cardapioId: cardapioId ?? this.cardapioId,
    produtoId: produtoId ?? this.produtoId,
    quantidadeDisponivel: quantidadeDisponivel ?? this.quantidadeDisponivel,
    preco: preco ?? this.preco,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  ItensCardapioData copyWithCompanion(ItensCardapioCompanion data) {
    return ItensCardapioData(
      id: data.id.present ? data.id.value : this.id,
      cardapioId:
          data.cardapioId.present ? data.cardapioId.value : this.cardapioId,
      produtoId: data.produtoId.present ? data.produtoId.value : this.produtoId,
      quantidadeDisponivel:
          data.quantidadeDisponivel.present
              ? data.quantidadeDisponivel.value
              : this.quantidadeDisponivel,
      preco: data.preco.present ? data.preco.value : this.preco,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItensCardapioData(')
          ..write('id: $id, ')
          ..write('cardapioId: $cardapioId, ')
          ..write('produtoId: $produtoId, ')
          ..write('quantidadeDisponivel: $quantidadeDisponivel, ')
          ..write('preco: $preco, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    cardapioId,
    produtoId,
    quantidadeDisponivel,
    preco,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItensCardapioData &&
          other.id == this.id &&
          other.cardapioId == this.cardapioId &&
          other.produtoId == this.produtoId &&
          other.quantidadeDisponivel == this.quantidadeDisponivel &&
          other.preco == this.preco &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ItensCardapioCompanion extends UpdateCompanion<ItensCardapioData> {
  final Value<int> id;
  final Value<int> cardapioId;
  final Value<int> produtoId;
  final Value<double> quantidadeDisponivel;
  final Value<double> preco;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  const ItensCardapioCompanion({
    this.id = const Value.absent(),
    this.cardapioId = const Value.absent(),
    this.produtoId = const Value.absent(),
    this.quantidadeDisponivel = const Value.absent(),
    this.preco = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ItensCardapioCompanion.insert({
    this.id = const Value.absent(),
    required int cardapioId,
    required int produtoId,
    required double quantidadeDisponivel,
    required double preco,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : cardapioId = Value(cardapioId),
       produtoId = Value(produtoId),
       quantidadeDisponivel = Value(quantidadeDisponivel),
       preco = Value(preco);
  static Insertable<ItensCardapioData> custom({
    Expression<int>? id,
    Expression<int>? cardapioId,
    Expression<int>? produtoId,
    Expression<double>? quantidadeDisponivel,
    Expression<double>? preco,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cardapioId != null) 'cardapio_id': cardapioId,
      if (produtoId != null) 'produto_id': produtoId,
      if (quantidadeDisponivel != null)
        'quantidade_disponivel': quantidadeDisponivel,
      if (preco != null) 'preco': preco,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ItensCardapioCompanion copyWith({
    Value<int>? id,
    Value<int>? cardapioId,
    Value<int>? produtoId,
    Value<double>? quantidadeDisponivel,
    Value<double>? preco,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
  }) {
    return ItensCardapioCompanion(
      id: id ?? this.id,
      cardapioId: cardapioId ?? this.cardapioId,
      produtoId: produtoId ?? this.produtoId,
      quantidadeDisponivel: quantidadeDisponivel ?? this.quantidadeDisponivel,
      preco: preco ?? this.preco,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (cardapioId.present) {
      map['cardapio_id'] = Variable<int>(cardapioId.value);
    }
    if (produtoId.present) {
      map['produto_id'] = Variable<int>(produtoId.value);
    }
    if (quantidadeDisponivel.present) {
      map['quantidade_disponivel'] = Variable<double>(
        quantidadeDisponivel.value,
      );
    }
    if (preco.present) {
      map['preco'] = Variable<double>(preco.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItensCardapioCompanion(')
          ..write('id: $id, ')
          ..write('cardapioId: $cardapioId, ')
          ..write('produtoId: $produtoId, ')
          ..write('quantidadeDisponivel: $quantidadeDisponivel, ')
          ..write('preco: $preco, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $CaixaTable extends Caixa with TableInfo<$CaixaTable, CaixaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CaixaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dataAberturaMeta = const VerificationMeta(
    'dataAbertura',
  );
  @override
  late final GeneratedColumn<String> dataAbertura = GeneratedColumn<String>(
    'data_abertura',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dataFechamentoMeta = const VerificationMeta(
    'dataFechamento',
  );
  @override
  late final GeneratedColumn<String> dataFechamento = GeneratedColumn<String>(
    'data_fechamento',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _saldoInicialMeta = const VerificationMeta(
    'saldoInicial',
  );
  @override
  late final GeneratedColumn<double> saldoInicial = GeneratedColumn<double>(
    'saldo_inicial',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _saldoFinalMeta = const VerificationMeta(
    'saldoFinal',
  );
  @override
  late final GeneratedColumn<double> saldoFinal = GeneratedColumn<double>(
    'saldo_final',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dinheiroEsperadoMeta = const VerificationMeta(
    'dinheiroEsperado',
  );
  @override
  late final GeneratedColumn<double> dinheiroEsperado = GeneratedColumn<double>(
    'dinheiro_esperado',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dinheiroContadoMeta = const VerificationMeta(
    'dinheiroContado',
  );
  @override
  late final GeneratedColumn<double> dinheiroContado = GeneratedColumn<double>(
    'dinheiro_contado',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _diferencaCaixaMeta = const VerificationMeta(
    'diferencaCaixa',
  );
  @override
  late final GeneratedColumn<double> diferencaCaixa = GeneratedColumn<double>(
    'diferenca_caixa',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _receitaEcMeta = const VerificationMeta(
    'receitaEc',
  );
  @override
  late final GeneratedColumn<double> receitaEc = GeneratedColumn<double>(
    'receita_ec',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _receitaMMeta = const VerificationMeta(
    'receitaM',
  );
  @override
  late final GeneratedColumn<double> receitaM = GeneratedColumn<double>(
    'receita_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _receitaTotalMeta = const VerificationMeta(
    'receitaTotal',
  );
  @override
  late final GeneratedColumn<double> receitaTotal = GeneratedColumn<double>(
    'receita_total',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pedidosFinalizadosMeta =
      const VerificationMeta('pedidosFinalizados');
  @override
  late final GeneratedColumn<int> pedidosFinalizados = GeneratedColumn<int>(
    'pedidos_finalizados',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pedidosCanceladosMeta = const VerificationMeta(
    'pedidosCancelados',
  );
  @override
  late final GeneratedColumn<int> pedidosCancelados = GeneratedColumn<int>(
    'pedidos_cancelados',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _observacoesMeta = const VerificationMeta(
    'observacoes',
  );
  @override
  late final GeneratedColumn<String> observacoes = GeneratedColumn<String>(
    'observacoes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dataAbertura,
    dataFechamento,
    saldoInicial,
    saldoFinal,
    dinheiroEsperado,
    dinheiroContado,
    diferencaCaixa,
    receitaEc,
    receitaM,
    receitaTotal,
    pedidosFinalizados,
    pedidosCancelados,
    status,
    observacoes,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'caixa';
  @override
  VerificationContext validateIntegrity(
    Insertable<CaixaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('data_abertura')) {
      context.handle(
        _dataAberturaMeta,
        dataAbertura.isAcceptableOrUnknown(
          data['data_abertura']!,
          _dataAberturaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dataAberturaMeta);
    }
    if (data.containsKey('data_fechamento')) {
      context.handle(
        _dataFechamentoMeta,
        dataFechamento.isAcceptableOrUnknown(
          data['data_fechamento']!,
          _dataFechamentoMeta,
        ),
      );
    }
    if (data.containsKey('saldo_inicial')) {
      context.handle(
        _saldoInicialMeta,
        saldoInicial.isAcceptableOrUnknown(
          data['saldo_inicial']!,
          _saldoInicialMeta,
        ),
      );
    }
    if (data.containsKey('saldo_final')) {
      context.handle(
        _saldoFinalMeta,
        saldoFinal.isAcceptableOrUnknown(data['saldo_final']!, _saldoFinalMeta),
      );
    }
    if (data.containsKey('dinheiro_esperado')) {
      context.handle(
        _dinheiroEsperadoMeta,
        dinheiroEsperado.isAcceptableOrUnknown(
          data['dinheiro_esperado']!,
          _dinheiroEsperadoMeta,
        ),
      );
    }
    if (data.containsKey('dinheiro_contado')) {
      context.handle(
        _dinheiroContadoMeta,
        dinheiroContado.isAcceptableOrUnknown(
          data['dinheiro_contado']!,
          _dinheiroContadoMeta,
        ),
      );
    }
    if (data.containsKey('diferenca_caixa')) {
      context.handle(
        _diferencaCaixaMeta,
        diferencaCaixa.isAcceptableOrUnknown(
          data['diferenca_caixa']!,
          _diferencaCaixaMeta,
        ),
      );
    }
    if (data.containsKey('receita_ec')) {
      context.handle(
        _receitaEcMeta,
        receitaEc.isAcceptableOrUnknown(data['receita_ec']!, _receitaEcMeta),
      );
    }
    if (data.containsKey('receita_m')) {
      context.handle(
        _receitaMMeta,
        receitaM.isAcceptableOrUnknown(data['receita_m']!, _receitaMMeta),
      );
    }
    if (data.containsKey('receita_total')) {
      context.handle(
        _receitaTotalMeta,
        receitaTotal.isAcceptableOrUnknown(
          data['receita_total']!,
          _receitaTotalMeta,
        ),
      );
    }
    if (data.containsKey('pedidos_finalizados')) {
      context.handle(
        _pedidosFinalizadosMeta,
        pedidosFinalizados.isAcceptableOrUnknown(
          data['pedidos_finalizados']!,
          _pedidosFinalizadosMeta,
        ),
      );
    }
    if (data.containsKey('pedidos_cancelados')) {
      context.handle(
        _pedidosCanceladosMeta,
        pedidosCancelados.isAcceptableOrUnknown(
          data['pedidos_cancelados']!,
          _pedidosCanceladosMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('observacoes')) {
      context.handle(
        _observacoesMeta,
        observacoes.isAcceptableOrUnknown(
          data['observacoes']!,
          _observacoesMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CaixaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CaixaData(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      dataAbertura:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}data_abertura'],
          )!,
      dataFechamento: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data_fechamento'],
      ),
      saldoInicial:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}saldo_inicial'],
          )!,
      saldoFinal:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}saldo_final'],
          )!,
      dinheiroEsperado:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}dinheiro_esperado'],
          )!,
      dinheiroContado:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}dinheiro_contado'],
          )!,
      diferencaCaixa:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}diferenca_caixa'],
          )!,
      receitaEc:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}receita_ec'],
          )!,
      receitaM:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}receita_m'],
          )!,
      receitaTotal:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}receita_total'],
          )!,
      pedidosFinalizados:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}pedidos_finalizados'],
          )!,
      pedidosCancelados:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}pedidos_cancelados'],
          )!,
      status:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}status'],
          )!,
      observacoes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observacoes'],
      ),
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $CaixaTable createAlias(String alias) {
    return $CaixaTable(attachedDatabase, alias);
  }
}

class CaixaData extends DataClass implements Insertable<CaixaData> {
  final int id;
  final String dataAbertura;
  final String? dataFechamento;
  final double saldoInicial;
  final double saldoFinal;
  final double dinheiroEsperado;
  final double dinheiroContado;
  final double diferencaCaixa;
  final double receitaEc;
  final double receitaM;
  final double receitaTotal;
  final int pedidosFinalizados;
  final int pedidosCancelados;
  final String status;
  final String? observacoes;
  final DateTime createdAt;
  final DateTime? updatedAt;
  const CaixaData({
    required this.id,
    required this.dataAbertura,
    this.dataFechamento,
    required this.saldoInicial,
    required this.saldoFinal,
    required this.dinheiroEsperado,
    required this.dinheiroContado,
    required this.diferencaCaixa,
    required this.receitaEc,
    required this.receitaM,
    required this.receitaTotal,
    required this.pedidosFinalizados,
    required this.pedidosCancelados,
    required this.status,
    this.observacoes,
    required this.createdAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['data_abertura'] = Variable<String>(dataAbertura);
    if (!nullToAbsent || dataFechamento != null) {
      map['data_fechamento'] = Variable<String>(dataFechamento);
    }
    map['saldo_inicial'] = Variable<double>(saldoInicial);
    map['saldo_final'] = Variable<double>(saldoFinal);
    map['dinheiro_esperado'] = Variable<double>(dinheiroEsperado);
    map['dinheiro_contado'] = Variable<double>(dinheiroContado);
    map['diferenca_caixa'] = Variable<double>(diferencaCaixa);
    map['receita_ec'] = Variable<double>(receitaEc);
    map['receita_m'] = Variable<double>(receitaM);
    map['receita_total'] = Variable<double>(receitaTotal);
    map['pedidos_finalizados'] = Variable<int>(pedidosFinalizados);
    map['pedidos_cancelados'] = Variable<int>(pedidosCancelados);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || observacoes != null) {
      map['observacoes'] = Variable<String>(observacoes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  CaixaCompanion toCompanion(bool nullToAbsent) {
    return CaixaCompanion(
      id: Value(id),
      dataAbertura: Value(dataAbertura),
      dataFechamento:
          dataFechamento == null && nullToAbsent
              ? const Value.absent()
              : Value(dataFechamento),
      saldoInicial: Value(saldoInicial),
      saldoFinal: Value(saldoFinal),
      dinheiroEsperado: Value(dinheiroEsperado),
      dinheiroContado: Value(dinheiroContado),
      diferencaCaixa: Value(diferencaCaixa),
      receitaEc: Value(receitaEc),
      receitaM: Value(receitaM),
      receitaTotal: Value(receitaTotal),
      pedidosFinalizados: Value(pedidosFinalizados),
      pedidosCancelados: Value(pedidosCancelados),
      status: Value(status),
      observacoes:
          observacoes == null && nullToAbsent
              ? const Value.absent()
              : Value(observacoes),
      createdAt: Value(createdAt),
      updatedAt:
          updatedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(updatedAt),
    );
  }

  factory CaixaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CaixaData(
      id: serializer.fromJson<int>(json['id']),
      dataAbertura: serializer.fromJson<String>(json['dataAbertura']),
      dataFechamento: serializer.fromJson<String?>(json['dataFechamento']),
      saldoInicial: serializer.fromJson<double>(json['saldoInicial']),
      saldoFinal: serializer.fromJson<double>(json['saldoFinal']),
      dinheiroEsperado: serializer.fromJson<double>(json['dinheiroEsperado']),
      dinheiroContado: serializer.fromJson<double>(json['dinheiroContado']),
      diferencaCaixa: serializer.fromJson<double>(json['diferencaCaixa']),
      receitaEc: serializer.fromJson<double>(json['receitaEc']),
      receitaM: serializer.fromJson<double>(json['receitaM']),
      receitaTotal: serializer.fromJson<double>(json['receitaTotal']),
      pedidosFinalizados: serializer.fromJson<int>(json['pedidosFinalizados']),
      pedidosCancelados: serializer.fromJson<int>(json['pedidosCancelados']),
      status: serializer.fromJson<String>(json['status']),
      observacoes: serializer.fromJson<String?>(json['observacoes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dataAbertura': serializer.toJson<String>(dataAbertura),
      'dataFechamento': serializer.toJson<String?>(dataFechamento),
      'saldoInicial': serializer.toJson<double>(saldoInicial),
      'saldoFinal': serializer.toJson<double>(saldoFinal),
      'dinheiroEsperado': serializer.toJson<double>(dinheiroEsperado),
      'dinheiroContado': serializer.toJson<double>(dinheiroContado),
      'diferencaCaixa': serializer.toJson<double>(diferencaCaixa),
      'receitaEc': serializer.toJson<double>(receitaEc),
      'receitaM': serializer.toJson<double>(receitaM),
      'receitaTotal': serializer.toJson<double>(receitaTotal),
      'pedidosFinalizados': serializer.toJson<int>(pedidosFinalizados),
      'pedidosCancelados': serializer.toJson<int>(pedidosCancelados),
      'status': serializer.toJson<String>(status),
      'observacoes': serializer.toJson<String?>(observacoes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  CaixaData copyWith({
    int? id,
    String? dataAbertura,
    Value<String?> dataFechamento = const Value.absent(),
    double? saldoInicial,
    double? saldoFinal,
    double? dinheiroEsperado,
    double? dinheiroContado,
    double? diferencaCaixa,
    double? receitaEc,
    double? receitaM,
    double? receitaTotal,
    int? pedidosFinalizados,
    int? pedidosCancelados,
    String? status,
    Value<String?> observacoes = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => CaixaData(
    id: id ?? this.id,
    dataAbertura: dataAbertura ?? this.dataAbertura,
    dataFechamento:
        dataFechamento.present ? dataFechamento.value : this.dataFechamento,
    saldoInicial: saldoInicial ?? this.saldoInicial,
    saldoFinal: saldoFinal ?? this.saldoFinal,
    dinheiroEsperado: dinheiroEsperado ?? this.dinheiroEsperado,
    dinheiroContado: dinheiroContado ?? this.dinheiroContado,
    diferencaCaixa: diferencaCaixa ?? this.diferencaCaixa,
    receitaEc: receitaEc ?? this.receitaEc,
    receitaM: receitaM ?? this.receitaM,
    receitaTotal: receitaTotal ?? this.receitaTotal,
    pedidosFinalizados: pedidosFinalizados ?? this.pedidosFinalizados,
    pedidosCancelados: pedidosCancelados ?? this.pedidosCancelados,
    status: status ?? this.status,
    observacoes: observacoes.present ? observacoes.value : this.observacoes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  CaixaData copyWithCompanion(CaixaCompanion data) {
    return CaixaData(
      id: data.id.present ? data.id.value : this.id,
      dataAbertura:
          data.dataAbertura.present
              ? data.dataAbertura.value
              : this.dataAbertura,
      dataFechamento:
          data.dataFechamento.present
              ? data.dataFechamento.value
              : this.dataFechamento,
      saldoInicial:
          data.saldoInicial.present
              ? data.saldoInicial.value
              : this.saldoInicial,
      saldoFinal:
          data.saldoFinal.present ? data.saldoFinal.value : this.saldoFinal,
      dinheiroEsperado:
          data.dinheiroEsperado.present
              ? data.dinheiroEsperado.value
              : this.dinheiroEsperado,
      dinheiroContado:
          data.dinheiroContado.present
              ? data.dinheiroContado.value
              : this.dinheiroContado,
      diferencaCaixa:
          data.diferencaCaixa.present
              ? data.diferencaCaixa.value
              : this.diferencaCaixa,
      receitaEc: data.receitaEc.present ? data.receitaEc.value : this.receitaEc,
      receitaM: data.receitaM.present ? data.receitaM.value : this.receitaM,
      receitaTotal:
          data.receitaTotal.present
              ? data.receitaTotal.value
              : this.receitaTotal,
      pedidosFinalizados:
          data.pedidosFinalizados.present
              ? data.pedidosFinalizados.value
              : this.pedidosFinalizados,
      pedidosCancelados:
          data.pedidosCancelados.present
              ? data.pedidosCancelados.value
              : this.pedidosCancelados,
      status: data.status.present ? data.status.value : this.status,
      observacoes:
          data.observacoes.present ? data.observacoes.value : this.observacoes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CaixaData(')
          ..write('id: $id, ')
          ..write('dataAbertura: $dataAbertura, ')
          ..write('dataFechamento: $dataFechamento, ')
          ..write('saldoInicial: $saldoInicial, ')
          ..write('saldoFinal: $saldoFinal, ')
          ..write('dinheiroEsperado: $dinheiroEsperado, ')
          ..write('dinheiroContado: $dinheiroContado, ')
          ..write('diferencaCaixa: $diferencaCaixa, ')
          ..write('receitaEc: $receitaEc, ')
          ..write('receitaM: $receitaM, ')
          ..write('receitaTotal: $receitaTotal, ')
          ..write('pedidosFinalizados: $pedidosFinalizados, ')
          ..write('pedidosCancelados: $pedidosCancelados, ')
          ..write('status: $status, ')
          ..write('observacoes: $observacoes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dataAbertura,
    dataFechamento,
    saldoInicial,
    saldoFinal,
    dinheiroEsperado,
    dinheiroContado,
    diferencaCaixa,
    receitaEc,
    receitaM,
    receitaTotal,
    pedidosFinalizados,
    pedidosCancelados,
    status,
    observacoes,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CaixaData &&
          other.id == this.id &&
          other.dataAbertura == this.dataAbertura &&
          other.dataFechamento == this.dataFechamento &&
          other.saldoInicial == this.saldoInicial &&
          other.saldoFinal == this.saldoFinal &&
          other.dinheiroEsperado == this.dinheiroEsperado &&
          other.dinheiroContado == this.dinheiroContado &&
          other.diferencaCaixa == this.diferencaCaixa &&
          other.receitaEc == this.receitaEc &&
          other.receitaM == this.receitaM &&
          other.receitaTotal == this.receitaTotal &&
          other.pedidosFinalizados == this.pedidosFinalizados &&
          other.pedidosCancelados == this.pedidosCancelados &&
          other.status == this.status &&
          other.observacoes == this.observacoes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CaixaCompanion extends UpdateCompanion<CaixaData> {
  final Value<int> id;
  final Value<String> dataAbertura;
  final Value<String?> dataFechamento;
  final Value<double> saldoInicial;
  final Value<double> saldoFinal;
  final Value<double> dinheiroEsperado;
  final Value<double> dinheiroContado;
  final Value<double> diferencaCaixa;
  final Value<double> receitaEc;
  final Value<double> receitaM;
  final Value<double> receitaTotal;
  final Value<int> pedidosFinalizados;
  final Value<int> pedidosCancelados;
  final Value<String> status;
  final Value<String?> observacoes;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  const CaixaCompanion({
    this.id = const Value.absent(),
    this.dataAbertura = const Value.absent(),
    this.dataFechamento = const Value.absent(),
    this.saldoInicial = const Value.absent(),
    this.saldoFinal = const Value.absent(),
    this.dinheiroEsperado = const Value.absent(),
    this.dinheiroContado = const Value.absent(),
    this.diferencaCaixa = const Value.absent(),
    this.receitaEc = const Value.absent(),
    this.receitaM = const Value.absent(),
    this.receitaTotal = const Value.absent(),
    this.pedidosFinalizados = const Value.absent(),
    this.pedidosCancelados = const Value.absent(),
    this.status = const Value.absent(),
    this.observacoes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  CaixaCompanion.insert({
    this.id = const Value.absent(),
    required String dataAbertura,
    this.dataFechamento = const Value.absent(),
    this.saldoInicial = const Value.absent(),
    this.saldoFinal = const Value.absent(),
    this.dinheiroEsperado = const Value.absent(),
    this.dinheiroContado = const Value.absent(),
    this.diferencaCaixa = const Value.absent(),
    this.receitaEc = const Value.absent(),
    this.receitaM = const Value.absent(),
    this.receitaTotal = const Value.absent(),
    this.pedidosFinalizados = const Value.absent(),
    this.pedidosCancelados = const Value.absent(),
    required String status,
    this.observacoes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : dataAbertura = Value(dataAbertura),
       status = Value(status);
  static Insertable<CaixaData> custom({
    Expression<int>? id,
    Expression<String>? dataAbertura,
    Expression<String>? dataFechamento,
    Expression<double>? saldoInicial,
    Expression<double>? saldoFinal,
    Expression<double>? dinheiroEsperado,
    Expression<double>? dinheiroContado,
    Expression<double>? diferencaCaixa,
    Expression<double>? receitaEc,
    Expression<double>? receitaM,
    Expression<double>? receitaTotal,
    Expression<int>? pedidosFinalizados,
    Expression<int>? pedidosCancelados,
    Expression<String>? status,
    Expression<String>? observacoes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dataAbertura != null) 'data_abertura': dataAbertura,
      if (dataFechamento != null) 'data_fechamento': dataFechamento,
      if (saldoInicial != null) 'saldo_inicial': saldoInicial,
      if (saldoFinal != null) 'saldo_final': saldoFinal,
      if (dinheiroEsperado != null) 'dinheiro_esperado': dinheiroEsperado,
      if (dinheiroContado != null) 'dinheiro_contado': dinheiroContado,
      if (diferencaCaixa != null) 'diferenca_caixa': diferencaCaixa,
      if (receitaEc != null) 'receita_ec': receitaEc,
      if (receitaM != null) 'receita_m': receitaM,
      if (receitaTotal != null) 'receita_total': receitaTotal,
      if (pedidosFinalizados != null) 'pedidos_finalizados': pedidosFinalizados,
      if (pedidosCancelados != null) 'pedidos_cancelados': pedidosCancelados,
      if (status != null) 'status': status,
      if (observacoes != null) 'observacoes': observacoes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  CaixaCompanion copyWith({
    Value<int>? id,
    Value<String>? dataAbertura,
    Value<String?>? dataFechamento,
    Value<double>? saldoInicial,
    Value<double>? saldoFinal,
    Value<double>? dinheiroEsperado,
    Value<double>? dinheiroContado,
    Value<double>? diferencaCaixa,
    Value<double>? receitaEc,
    Value<double>? receitaM,
    Value<double>? receitaTotal,
    Value<int>? pedidosFinalizados,
    Value<int>? pedidosCancelados,
    Value<String>? status,
    Value<String?>? observacoes,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
  }) {
    return CaixaCompanion(
      id: id ?? this.id,
      dataAbertura: dataAbertura ?? this.dataAbertura,
      dataFechamento: dataFechamento ?? this.dataFechamento,
      saldoInicial: saldoInicial ?? this.saldoInicial,
      saldoFinal: saldoFinal ?? this.saldoFinal,
      dinheiroEsperado: dinheiroEsperado ?? this.dinheiroEsperado,
      dinheiroContado: dinheiroContado ?? this.dinheiroContado,
      diferencaCaixa: diferencaCaixa ?? this.diferencaCaixa,
      receitaEc: receitaEc ?? this.receitaEc,
      receitaM: receitaM ?? this.receitaM,
      receitaTotal: receitaTotal ?? this.receitaTotal,
      pedidosFinalizados: pedidosFinalizados ?? this.pedidosFinalizados,
      pedidosCancelados: pedidosCancelados ?? this.pedidosCancelados,
      status: status ?? this.status,
      observacoes: observacoes ?? this.observacoes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dataAbertura.present) {
      map['data_abertura'] = Variable<String>(dataAbertura.value);
    }
    if (dataFechamento.present) {
      map['data_fechamento'] = Variable<String>(dataFechamento.value);
    }
    if (saldoInicial.present) {
      map['saldo_inicial'] = Variable<double>(saldoInicial.value);
    }
    if (saldoFinal.present) {
      map['saldo_final'] = Variable<double>(saldoFinal.value);
    }
    if (dinheiroEsperado.present) {
      map['dinheiro_esperado'] = Variable<double>(dinheiroEsperado.value);
    }
    if (dinheiroContado.present) {
      map['dinheiro_contado'] = Variable<double>(dinheiroContado.value);
    }
    if (diferencaCaixa.present) {
      map['diferenca_caixa'] = Variable<double>(diferencaCaixa.value);
    }
    if (receitaEc.present) {
      map['receita_ec'] = Variable<double>(receitaEc.value);
    }
    if (receitaM.present) {
      map['receita_m'] = Variable<double>(receitaM.value);
    }
    if (receitaTotal.present) {
      map['receita_total'] = Variable<double>(receitaTotal.value);
    }
    if (pedidosFinalizados.present) {
      map['pedidos_finalizados'] = Variable<int>(pedidosFinalizados.value);
    }
    if (pedidosCancelados.present) {
      map['pedidos_cancelados'] = Variable<int>(pedidosCancelados.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (observacoes.present) {
      map['observacoes'] = Variable<String>(observacoes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CaixaCompanion(')
          ..write('id: $id, ')
          ..write('dataAbertura: $dataAbertura, ')
          ..write('dataFechamento: $dataFechamento, ')
          ..write('saldoInicial: $saldoInicial, ')
          ..write('saldoFinal: $saldoFinal, ')
          ..write('dinheiroEsperado: $dinheiroEsperado, ')
          ..write('dinheiroContado: $dinheiroContado, ')
          ..write('diferencaCaixa: $diferencaCaixa, ')
          ..write('receitaEc: $receitaEc, ')
          ..write('receitaM: $receitaM, ')
          ..write('receitaTotal: $receitaTotal, ')
          ..write('pedidosFinalizados: $pedidosFinalizados, ')
          ..write('pedidosCancelados: $pedidosCancelados, ')
          ..write('status: $status, ')
          ..write('observacoes: $observacoes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $PedidosTable extends Pedidos with TableInfo<$PedidosTable, Pedido> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PedidosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _mesaMeta = const VerificationMeta('mesa');
  @override
  late final GeneratedColumn<String> mesa = GeneratedColumn<String>(
    'mesa',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _valorTotalMeta = const VerificationMeta(
    'valorTotal',
  );
  @override
  late final GeneratedColumn<double> valorTotal = GeneratedColumn<double>(
    'valor_total',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _descontoMeta = const VerificationMeta(
    'desconto',
  );
  @override
  late final GeneratedColumn<double> desconto = GeneratedColumn<double>(
    'desconto',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _observacoesMeta = const VerificationMeta(
    'observacoes',
  );
  @override
  late final GeneratedColumn<String> observacoes = GeneratedColumn<String>(
    'observacoes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dataAberturaMeta = const VerificationMeta(
    'dataAbertura',
  );
  @override
  late final GeneratedColumn<String> dataAbertura = GeneratedColumn<String>(
    'data_abertura',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dataFechamentoMeta = const VerificationMeta(
    'dataFechamento',
  );
  @override
  late final GeneratedColumn<String> dataFechamento = GeneratedColumn<String>(
    'data_fechamento',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tipoPagamentoMeta = const VerificationMeta(
    'tipoPagamento',
  );
  @override
  late final GeneratedColumn<String> tipoPagamento = GeneratedColumn<String>(
    'tipo_pagamento',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _receitaPixMeta = const VerificationMeta(
    'receitaPix',
  );
  @override
  late final GeneratedColumn<double> receitaPix = GeneratedColumn<double>(
    'receita_pix',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _receitaCartaoMeta = const VerificationMeta(
    'receitaCartao',
  );
  @override
  late final GeneratedColumn<double> receitaCartao = GeneratedColumn<double>(
    'receita_cartao',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _receitaDinheiroMeta = const VerificationMeta(
    'receitaDinheiro',
  );
  @override
  late final GeneratedColumn<double> receitaDinheiro = GeneratedColumn<double>(
    'receita_dinheiro',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _trocoMeta = const VerificationMeta('troco');
  @override
  late final GeneratedColumn<double> troco = GeneratedColumn<double>(
    'troco',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _caixaIdMeta = const VerificationMeta(
    'caixaId',
  );
  @override
  late final GeneratedColumn<int> caixaId = GeneratedColumn<int>(
    'caixa_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES caixa (id)',
    ),
  );
  static const VerificationMeta _pedidoOrigemIdMeta = const VerificationMeta(
    'pedidoOrigemId',
  );
  @override
  late final GeneratedColumn<int> pedidoOrigemId = GeneratedColumn<int>(
    'pedido_origem_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pedidos (id)',
    ),
  );
  static const VerificationMeta _arquivadoMeta = const VerificationMeta(
    'arquivado',
  );
  @override
  late final GeneratedColumn<bool> arquivado = GeneratedColumn<bool>(
    'arquivado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("arquivado" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    mesa,
    status,
    valorTotal,
    desconto,
    observacoes,
    dataAbertura,
    dataFechamento,
    tipoPagamento,
    receitaPix,
    receitaCartao,
    receitaDinheiro,
    troco,
    caixaId,
    pedidoOrigemId,
    arquivado,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pedidos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Pedido> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('mesa')) {
      context.handle(
        _mesaMeta,
        mesa.isAcceptableOrUnknown(data['mesa']!, _mesaMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('valor_total')) {
      context.handle(
        _valorTotalMeta,
        valorTotal.isAcceptableOrUnknown(data['valor_total']!, _valorTotalMeta),
      );
    }
    if (data.containsKey('desconto')) {
      context.handle(
        _descontoMeta,
        desconto.isAcceptableOrUnknown(data['desconto']!, _descontoMeta),
      );
    }
    if (data.containsKey('observacoes')) {
      context.handle(
        _observacoesMeta,
        observacoes.isAcceptableOrUnknown(
          data['observacoes']!,
          _observacoesMeta,
        ),
      );
    }
    if (data.containsKey('data_abertura')) {
      context.handle(
        _dataAberturaMeta,
        dataAbertura.isAcceptableOrUnknown(
          data['data_abertura']!,
          _dataAberturaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dataAberturaMeta);
    }
    if (data.containsKey('data_fechamento')) {
      context.handle(
        _dataFechamentoMeta,
        dataFechamento.isAcceptableOrUnknown(
          data['data_fechamento']!,
          _dataFechamentoMeta,
        ),
      );
    }
    if (data.containsKey('tipo_pagamento')) {
      context.handle(
        _tipoPagamentoMeta,
        tipoPagamento.isAcceptableOrUnknown(
          data['tipo_pagamento']!,
          _tipoPagamentoMeta,
        ),
      );
    }
    if (data.containsKey('receita_pix')) {
      context.handle(
        _receitaPixMeta,
        receitaPix.isAcceptableOrUnknown(data['receita_pix']!, _receitaPixMeta),
      );
    }
    if (data.containsKey('receita_cartao')) {
      context.handle(
        _receitaCartaoMeta,
        receitaCartao.isAcceptableOrUnknown(
          data['receita_cartao']!,
          _receitaCartaoMeta,
        ),
      );
    }
    if (data.containsKey('receita_dinheiro')) {
      context.handle(
        _receitaDinheiroMeta,
        receitaDinheiro.isAcceptableOrUnknown(
          data['receita_dinheiro']!,
          _receitaDinheiroMeta,
        ),
      );
    }
    if (data.containsKey('troco')) {
      context.handle(
        _trocoMeta,
        troco.isAcceptableOrUnknown(data['troco']!, _trocoMeta),
      );
    }
    if (data.containsKey('caixa_id')) {
      context.handle(
        _caixaIdMeta,
        caixaId.isAcceptableOrUnknown(data['caixa_id']!, _caixaIdMeta),
      );
    }
    if (data.containsKey('pedido_origem_id')) {
      context.handle(
        _pedidoOrigemIdMeta,
        pedidoOrigemId.isAcceptableOrUnknown(
          data['pedido_origem_id']!,
          _pedidoOrigemIdMeta,
        ),
      );
    }
    if (data.containsKey('arquivado')) {
      context.handle(
        _arquivadoMeta,
        arquivado.isAcceptableOrUnknown(data['arquivado']!, _arquivadoMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Pedido map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Pedido(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      mesa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mesa'],
      ),
      status:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}status'],
          )!,
      valorTotal:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}valor_total'],
          )!,
      desconto:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}desconto'],
          )!,
      observacoes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observacoes'],
      ),
      dataAbertura:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}data_abertura'],
          )!,
      dataFechamento: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data_fechamento'],
      ),
      tipoPagamento: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo_pagamento'],
      ),
      receitaPix:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}receita_pix'],
          )!,
      receitaCartao:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}receita_cartao'],
          )!,
      receitaDinheiro:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}receita_dinheiro'],
          )!,
      troco:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}troco'],
          )!,
      caixaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}caixa_id'],
      ),
      pedidoOrigemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pedido_origem_id'],
      ),
      arquivado:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}arquivado'],
          )!,
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $PedidosTable createAlias(String alias) {
    return $PedidosTable(attachedDatabase, alias);
  }
}

class Pedido extends DataClass implements Insertable<Pedido> {
  final int id;
  final String? mesa;
  final String status;
  final double valorTotal;
  final double desconto;
  final String? observacoes;
  final String dataAbertura;
  final String? dataFechamento;
  final String? tipoPagamento;
  final double receitaPix;
  final double receitaCartao;
  final double receitaDinheiro;
  final double troco;
  final int? caixaId;
  final int? pedidoOrigemId;
  final bool arquivado;
  final DateTime createdAt;
  final DateTime? updatedAt;
  const Pedido({
    required this.id,
    this.mesa,
    required this.status,
    required this.valorTotal,
    required this.desconto,
    this.observacoes,
    required this.dataAbertura,
    this.dataFechamento,
    this.tipoPagamento,
    required this.receitaPix,
    required this.receitaCartao,
    required this.receitaDinheiro,
    required this.troco,
    this.caixaId,
    this.pedidoOrigemId,
    required this.arquivado,
    required this.createdAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || mesa != null) {
      map['mesa'] = Variable<String>(mesa);
    }
    map['status'] = Variable<String>(status);
    map['valor_total'] = Variable<double>(valorTotal);
    map['desconto'] = Variable<double>(desconto);
    if (!nullToAbsent || observacoes != null) {
      map['observacoes'] = Variable<String>(observacoes);
    }
    map['data_abertura'] = Variable<String>(dataAbertura);
    if (!nullToAbsent || dataFechamento != null) {
      map['data_fechamento'] = Variable<String>(dataFechamento);
    }
    if (!nullToAbsent || tipoPagamento != null) {
      map['tipo_pagamento'] = Variable<String>(tipoPagamento);
    }
    map['receita_pix'] = Variable<double>(receitaPix);
    map['receita_cartao'] = Variable<double>(receitaCartao);
    map['receita_dinheiro'] = Variable<double>(receitaDinheiro);
    map['troco'] = Variable<double>(troco);
    if (!nullToAbsent || caixaId != null) {
      map['caixa_id'] = Variable<int>(caixaId);
    }
    if (!nullToAbsent || pedidoOrigemId != null) {
      map['pedido_origem_id'] = Variable<int>(pedidoOrigemId);
    }
    map['arquivado'] = Variable<bool>(arquivado);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  PedidosCompanion toCompanion(bool nullToAbsent) {
    return PedidosCompanion(
      id: Value(id),
      mesa: mesa == null && nullToAbsent ? const Value.absent() : Value(mesa),
      status: Value(status),
      valorTotal: Value(valorTotal),
      desconto: Value(desconto),
      observacoes:
          observacoes == null && nullToAbsent
              ? const Value.absent()
              : Value(observacoes),
      dataAbertura: Value(dataAbertura),
      dataFechamento:
          dataFechamento == null && nullToAbsent
              ? const Value.absent()
              : Value(dataFechamento),
      tipoPagamento:
          tipoPagamento == null && nullToAbsent
              ? const Value.absent()
              : Value(tipoPagamento),
      receitaPix: Value(receitaPix),
      receitaCartao: Value(receitaCartao),
      receitaDinheiro: Value(receitaDinheiro),
      troco: Value(troco),
      caixaId:
          caixaId == null && nullToAbsent
              ? const Value.absent()
              : Value(caixaId),
      pedidoOrigemId:
          pedidoOrigemId == null && nullToAbsent
              ? const Value.absent()
              : Value(pedidoOrigemId),
      arquivado: Value(arquivado),
      createdAt: Value(createdAt),
      updatedAt:
          updatedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(updatedAt),
    );
  }

  factory Pedido.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Pedido(
      id: serializer.fromJson<int>(json['id']),
      mesa: serializer.fromJson<String?>(json['mesa']),
      status: serializer.fromJson<String>(json['status']),
      valorTotal: serializer.fromJson<double>(json['valorTotal']),
      desconto: serializer.fromJson<double>(json['desconto']),
      observacoes: serializer.fromJson<String?>(json['observacoes']),
      dataAbertura: serializer.fromJson<String>(json['dataAbertura']),
      dataFechamento: serializer.fromJson<String?>(json['dataFechamento']),
      tipoPagamento: serializer.fromJson<String?>(json['tipoPagamento']),
      receitaPix: serializer.fromJson<double>(json['receitaPix']),
      receitaCartao: serializer.fromJson<double>(json['receitaCartao']),
      receitaDinheiro: serializer.fromJson<double>(json['receitaDinheiro']),
      troco: serializer.fromJson<double>(json['troco']),
      caixaId: serializer.fromJson<int?>(json['caixaId']),
      pedidoOrigemId: serializer.fromJson<int?>(json['pedidoOrigemId']),
      arquivado: serializer.fromJson<bool>(json['arquivado']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'mesa': serializer.toJson<String?>(mesa),
      'status': serializer.toJson<String>(status),
      'valorTotal': serializer.toJson<double>(valorTotal),
      'desconto': serializer.toJson<double>(desconto),
      'observacoes': serializer.toJson<String?>(observacoes),
      'dataAbertura': serializer.toJson<String>(dataAbertura),
      'dataFechamento': serializer.toJson<String?>(dataFechamento),
      'tipoPagamento': serializer.toJson<String?>(tipoPagamento),
      'receitaPix': serializer.toJson<double>(receitaPix),
      'receitaCartao': serializer.toJson<double>(receitaCartao),
      'receitaDinheiro': serializer.toJson<double>(receitaDinheiro),
      'troco': serializer.toJson<double>(troco),
      'caixaId': serializer.toJson<int?>(caixaId),
      'pedidoOrigemId': serializer.toJson<int?>(pedidoOrigemId),
      'arquivado': serializer.toJson<bool>(arquivado),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  Pedido copyWith({
    int? id,
    Value<String?> mesa = const Value.absent(),
    String? status,
    double? valorTotal,
    double? desconto,
    Value<String?> observacoes = const Value.absent(),
    String? dataAbertura,
    Value<String?> dataFechamento = const Value.absent(),
    Value<String?> tipoPagamento = const Value.absent(),
    double? receitaPix,
    double? receitaCartao,
    double? receitaDinheiro,
    double? troco,
    Value<int?> caixaId = const Value.absent(),
    Value<int?> pedidoOrigemId = const Value.absent(),
    bool? arquivado,
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => Pedido(
    id: id ?? this.id,
    mesa: mesa.present ? mesa.value : this.mesa,
    status: status ?? this.status,
    valorTotal: valorTotal ?? this.valorTotal,
    desconto: desconto ?? this.desconto,
    observacoes: observacoes.present ? observacoes.value : this.observacoes,
    dataAbertura: dataAbertura ?? this.dataAbertura,
    dataFechamento:
        dataFechamento.present ? dataFechamento.value : this.dataFechamento,
    tipoPagamento:
        tipoPagamento.present ? tipoPagamento.value : this.tipoPagamento,
    receitaPix: receitaPix ?? this.receitaPix,
    receitaCartao: receitaCartao ?? this.receitaCartao,
    receitaDinheiro: receitaDinheiro ?? this.receitaDinheiro,
    troco: troco ?? this.troco,
    caixaId: caixaId.present ? caixaId.value : this.caixaId,
    pedidoOrigemId:
        pedidoOrigemId.present ? pedidoOrigemId.value : this.pedidoOrigemId,
    arquivado: arquivado ?? this.arquivado,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  Pedido copyWithCompanion(PedidosCompanion data) {
    return Pedido(
      id: data.id.present ? data.id.value : this.id,
      mesa: data.mesa.present ? data.mesa.value : this.mesa,
      status: data.status.present ? data.status.value : this.status,
      valorTotal:
          data.valorTotal.present ? data.valorTotal.value : this.valorTotal,
      desconto: data.desconto.present ? data.desconto.value : this.desconto,
      observacoes:
          data.observacoes.present ? data.observacoes.value : this.observacoes,
      dataAbertura:
          data.dataAbertura.present
              ? data.dataAbertura.value
              : this.dataAbertura,
      dataFechamento:
          data.dataFechamento.present
              ? data.dataFechamento.value
              : this.dataFechamento,
      tipoPagamento:
          data.tipoPagamento.present
              ? data.tipoPagamento.value
              : this.tipoPagamento,
      receitaPix:
          data.receitaPix.present ? data.receitaPix.value : this.receitaPix,
      receitaCartao:
          data.receitaCartao.present
              ? data.receitaCartao.value
              : this.receitaCartao,
      receitaDinheiro:
          data.receitaDinheiro.present
              ? data.receitaDinheiro.value
              : this.receitaDinheiro,
      troco: data.troco.present ? data.troco.value : this.troco,
      caixaId: data.caixaId.present ? data.caixaId.value : this.caixaId,
      pedidoOrigemId:
          data.pedidoOrigemId.present
              ? data.pedidoOrigemId.value
              : this.pedidoOrigemId,
      arquivado: data.arquivado.present ? data.arquivado.value : this.arquivado,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Pedido(')
          ..write('id: $id, ')
          ..write('mesa: $mesa, ')
          ..write('status: $status, ')
          ..write('valorTotal: $valorTotal, ')
          ..write('desconto: $desconto, ')
          ..write('observacoes: $observacoes, ')
          ..write('dataAbertura: $dataAbertura, ')
          ..write('dataFechamento: $dataFechamento, ')
          ..write('tipoPagamento: $tipoPagamento, ')
          ..write('receitaPix: $receitaPix, ')
          ..write('receitaCartao: $receitaCartao, ')
          ..write('receitaDinheiro: $receitaDinheiro, ')
          ..write('troco: $troco, ')
          ..write('caixaId: $caixaId, ')
          ..write('pedidoOrigemId: $pedidoOrigemId, ')
          ..write('arquivado: $arquivado, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    mesa,
    status,
    valorTotal,
    desconto,
    observacoes,
    dataAbertura,
    dataFechamento,
    tipoPagamento,
    receitaPix,
    receitaCartao,
    receitaDinheiro,
    troco,
    caixaId,
    pedidoOrigemId,
    arquivado,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Pedido &&
          other.id == this.id &&
          other.mesa == this.mesa &&
          other.status == this.status &&
          other.valorTotal == this.valorTotal &&
          other.desconto == this.desconto &&
          other.observacoes == this.observacoes &&
          other.dataAbertura == this.dataAbertura &&
          other.dataFechamento == this.dataFechamento &&
          other.tipoPagamento == this.tipoPagamento &&
          other.receitaPix == this.receitaPix &&
          other.receitaCartao == this.receitaCartao &&
          other.receitaDinheiro == this.receitaDinheiro &&
          other.troco == this.troco &&
          other.caixaId == this.caixaId &&
          other.pedidoOrigemId == this.pedidoOrigemId &&
          other.arquivado == this.arquivado &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PedidosCompanion extends UpdateCompanion<Pedido> {
  final Value<int> id;
  final Value<String?> mesa;
  final Value<String> status;
  final Value<double> valorTotal;
  final Value<double> desconto;
  final Value<String?> observacoes;
  final Value<String> dataAbertura;
  final Value<String?> dataFechamento;
  final Value<String?> tipoPagamento;
  final Value<double> receitaPix;
  final Value<double> receitaCartao;
  final Value<double> receitaDinheiro;
  final Value<double> troco;
  final Value<int?> caixaId;
  final Value<int?> pedidoOrigemId;
  final Value<bool> arquivado;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  const PedidosCompanion({
    this.id = const Value.absent(),
    this.mesa = const Value.absent(),
    this.status = const Value.absent(),
    this.valorTotal = const Value.absent(),
    this.desconto = const Value.absent(),
    this.observacoes = const Value.absent(),
    this.dataAbertura = const Value.absent(),
    this.dataFechamento = const Value.absent(),
    this.tipoPagamento = const Value.absent(),
    this.receitaPix = const Value.absent(),
    this.receitaCartao = const Value.absent(),
    this.receitaDinheiro = const Value.absent(),
    this.troco = const Value.absent(),
    this.caixaId = const Value.absent(),
    this.pedidoOrigemId = const Value.absent(),
    this.arquivado = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  PedidosCompanion.insert({
    this.id = const Value.absent(),
    this.mesa = const Value.absent(),
    required String status,
    this.valorTotal = const Value.absent(),
    this.desconto = const Value.absent(),
    this.observacoes = const Value.absent(),
    required String dataAbertura,
    this.dataFechamento = const Value.absent(),
    this.tipoPagamento = const Value.absent(),
    this.receitaPix = const Value.absent(),
    this.receitaCartao = const Value.absent(),
    this.receitaDinheiro = const Value.absent(),
    this.troco = const Value.absent(),
    this.caixaId = const Value.absent(),
    this.pedidoOrigemId = const Value.absent(),
    this.arquivado = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : status = Value(status),
       dataAbertura = Value(dataAbertura);
  static Insertable<Pedido> custom({
    Expression<int>? id,
    Expression<String>? mesa,
    Expression<String>? status,
    Expression<double>? valorTotal,
    Expression<double>? desconto,
    Expression<String>? observacoes,
    Expression<String>? dataAbertura,
    Expression<String>? dataFechamento,
    Expression<String>? tipoPagamento,
    Expression<double>? receitaPix,
    Expression<double>? receitaCartao,
    Expression<double>? receitaDinheiro,
    Expression<double>? troco,
    Expression<int>? caixaId,
    Expression<int>? pedidoOrigemId,
    Expression<bool>? arquivado,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mesa != null) 'mesa': mesa,
      if (status != null) 'status': status,
      if (valorTotal != null) 'valor_total': valorTotal,
      if (desconto != null) 'desconto': desconto,
      if (observacoes != null) 'observacoes': observacoes,
      if (dataAbertura != null) 'data_abertura': dataAbertura,
      if (dataFechamento != null) 'data_fechamento': dataFechamento,
      if (tipoPagamento != null) 'tipo_pagamento': tipoPagamento,
      if (receitaPix != null) 'receita_pix': receitaPix,
      if (receitaCartao != null) 'receita_cartao': receitaCartao,
      if (receitaDinheiro != null) 'receita_dinheiro': receitaDinheiro,
      if (troco != null) 'troco': troco,
      if (caixaId != null) 'caixa_id': caixaId,
      if (pedidoOrigemId != null) 'pedido_origem_id': pedidoOrigemId,
      if (arquivado != null) 'arquivado': arquivado,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  PedidosCompanion copyWith({
    Value<int>? id,
    Value<String?>? mesa,
    Value<String>? status,
    Value<double>? valorTotal,
    Value<double>? desconto,
    Value<String?>? observacoes,
    Value<String>? dataAbertura,
    Value<String?>? dataFechamento,
    Value<String?>? tipoPagamento,
    Value<double>? receitaPix,
    Value<double>? receitaCartao,
    Value<double>? receitaDinheiro,
    Value<double>? troco,
    Value<int?>? caixaId,
    Value<int?>? pedidoOrigemId,
    Value<bool>? arquivado,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
  }) {
    return PedidosCompanion(
      id: id ?? this.id,
      mesa: mesa ?? this.mesa,
      status: status ?? this.status,
      valorTotal: valorTotal ?? this.valorTotal,
      desconto: desconto ?? this.desconto,
      observacoes: observacoes ?? this.observacoes,
      dataAbertura: dataAbertura ?? this.dataAbertura,
      dataFechamento: dataFechamento ?? this.dataFechamento,
      tipoPagamento: tipoPagamento ?? this.tipoPagamento,
      receitaPix: receitaPix ?? this.receitaPix,
      receitaCartao: receitaCartao ?? this.receitaCartao,
      receitaDinheiro: receitaDinheiro ?? this.receitaDinheiro,
      troco: troco ?? this.troco,
      caixaId: caixaId ?? this.caixaId,
      pedidoOrigemId: pedidoOrigemId ?? this.pedidoOrigemId,
      arquivado: arquivado ?? this.arquivado,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (mesa.present) {
      map['mesa'] = Variable<String>(mesa.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (valorTotal.present) {
      map['valor_total'] = Variable<double>(valorTotal.value);
    }
    if (desconto.present) {
      map['desconto'] = Variable<double>(desconto.value);
    }
    if (observacoes.present) {
      map['observacoes'] = Variable<String>(observacoes.value);
    }
    if (dataAbertura.present) {
      map['data_abertura'] = Variable<String>(dataAbertura.value);
    }
    if (dataFechamento.present) {
      map['data_fechamento'] = Variable<String>(dataFechamento.value);
    }
    if (tipoPagamento.present) {
      map['tipo_pagamento'] = Variable<String>(tipoPagamento.value);
    }
    if (receitaPix.present) {
      map['receita_pix'] = Variable<double>(receitaPix.value);
    }
    if (receitaCartao.present) {
      map['receita_cartao'] = Variable<double>(receitaCartao.value);
    }
    if (receitaDinheiro.present) {
      map['receita_dinheiro'] = Variable<double>(receitaDinheiro.value);
    }
    if (troco.present) {
      map['troco'] = Variable<double>(troco.value);
    }
    if (caixaId.present) {
      map['caixa_id'] = Variable<int>(caixaId.value);
    }
    if (pedidoOrigemId.present) {
      map['pedido_origem_id'] = Variable<int>(pedidoOrigemId.value);
    }
    if (arquivado.present) {
      map['arquivado'] = Variable<bool>(arquivado.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PedidosCompanion(')
          ..write('id: $id, ')
          ..write('mesa: $mesa, ')
          ..write('status: $status, ')
          ..write('valorTotal: $valorTotal, ')
          ..write('desconto: $desconto, ')
          ..write('observacoes: $observacoes, ')
          ..write('dataAbertura: $dataAbertura, ')
          ..write('dataFechamento: $dataFechamento, ')
          ..write('tipoPagamento: $tipoPagamento, ')
          ..write('receitaPix: $receitaPix, ')
          ..write('receitaCartao: $receitaCartao, ')
          ..write('receitaDinheiro: $receitaDinheiro, ')
          ..write('troco: $troco, ')
          ..write('caixaId: $caixaId, ')
          ..write('pedidoOrigemId: $pedidoOrigemId, ')
          ..write('arquivado: $arquivado, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ItensPedidoTable extends ItensPedido
    with TableInfo<$ItensPedidoTable, ItensPedidoData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItensPedidoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _pedidoIdMeta = const VerificationMeta(
    'pedidoId',
  );
  @override
  late final GeneratedColumn<int> pedidoId = GeneratedColumn<int>(
    'pedido_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pedidos (id)',
    ),
  );
  static const VerificationMeta _produtoIdMeta = const VerificationMeta(
    'produtoId',
  );
  @override
  late final GeneratedColumn<int> produtoId = GeneratedColumn<int>(
    'produto_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES produtos (id)',
    ),
  );
  static const VerificationMeta _quantidadeMeta = const VerificationMeta(
    'quantidade',
  );
  @override
  late final GeneratedColumn<double> quantidade = GeneratedColumn<double>(
    'quantidade',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _precoUnitarioMeta = const VerificationMeta(
    'precoUnitario',
  );
  @override
  late final GeneratedColumn<double> precoUnitario = GeneratedColumn<double>(
    'preco_unitario',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subtotalMeta = const VerificationMeta(
    'subtotal',
  );
  @override
  late final GeneratedColumn<double> subtotal = GeneratedColumn<double>(
    'subtotal',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _observacaoMeta = const VerificationMeta(
    'observacao',
  );
  @override
  late final GeneratedColumn<String> observacao = GeneratedColumn<String>(
    'observacao',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _produtoNomeSnapshotMeta =
      const VerificationMeta('produtoNomeSnapshot');
  @override
  late final GeneratedColumn<String> produtoNomeSnapshot =
      GeneratedColumn<String>(
        'produto_nome_snapshot',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _categoriaNomeSnapshotMeta =
      const VerificationMeta('categoriaNomeSnapshot');
  @override
  late final GeneratedColumn<String> categoriaNomeSnapshot =
      GeneratedColumn<String>(
        'categoria_nome_snapshot',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _produtoTipoSnapshotMeta =
      const VerificationMeta('produtoTipoSnapshot');
  @override
  late final GeneratedColumn<String> produtoTipoSnapshot =
      GeneratedColumn<String>(
        'produto_tipo_snapshot',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _custoUnitarioSnapshotMeta =
      const VerificationMeta('custoUnitarioSnapshot');
  @override
  late final GeneratedColumn<double> custoUnitarioSnapshot =
      GeneratedColumn<double>(
        'custo_unitario_snapshot',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _markupSnapshotMeta = const VerificationMeta(
    'markupSnapshot',
  );
  @override
  late final GeneratedColumn<double> markupSnapshot = GeneratedColumn<double>(
    'markup_snapshot',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    pedidoId,
    produtoId,
    quantidade,
    precoUnitario,
    subtotal,
    observacao,
    produtoNomeSnapshot,
    categoriaNomeSnapshot,
    produtoTipoSnapshot,
    custoUnitarioSnapshot,
    markupSnapshot,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'itens_pedido';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItensPedidoData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pedido_id')) {
      context.handle(
        _pedidoIdMeta,
        pedidoId.isAcceptableOrUnknown(data['pedido_id']!, _pedidoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pedidoIdMeta);
    }
    if (data.containsKey('produto_id')) {
      context.handle(
        _produtoIdMeta,
        produtoId.isAcceptableOrUnknown(data['produto_id']!, _produtoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_produtoIdMeta);
    }
    if (data.containsKey('quantidade')) {
      context.handle(
        _quantidadeMeta,
        quantidade.isAcceptableOrUnknown(data['quantidade']!, _quantidadeMeta),
      );
    } else if (isInserting) {
      context.missing(_quantidadeMeta);
    }
    if (data.containsKey('preco_unitario')) {
      context.handle(
        _precoUnitarioMeta,
        precoUnitario.isAcceptableOrUnknown(
          data['preco_unitario']!,
          _precoUnitarioMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_precoUnitarioMeta);
    }
    if (data.containsKey('subtotal')) {
      context.handle(
        _subtotalMeta,
        subtotal.isAcceptableOrUnknown(data['subtotal']!, _subtotalMeta),
      );
    } else if (isInserting) {
      context.missing(_subtotalMeta);
    }
    if (data.containsKey('observacao')) {
      context.handle(
        _observacaoMeta,
        observacao.isAcceptableOrUnknown(data['observacao']!, _observacaoMeta),
      );
    }
    if (data.containsKey('produto_nome_snapshot')) {
      context.handle(
        _produtoNomeSnapshotMeta,
        produtoNomeSnapshot.isAcceptableOrUnknown(
          data['produto_nome_snapshot']!,
          _produtoNomeSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('categoria_nome_snapshot')) {
      context.handle(
        _categoriaNomeSnapshotMeta,
        categoriaNomeSnapshot.isAcceptableOrUnknown(
          data['categoria_nome_snapshot']!,
          _categoriaNomeSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('produto_tipo_snapshot')) {
      context.handle(
        _produtoTipoSnapshotMeta,
        produtoTipoSnapshot.isAcceptableOrUnknown(
          data['produto_tipo_snapshot']!,
          _produtoTipoSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('custo_unitario_snapshot')) {
      context.handle(
        _custoUnitarioSnapshotMeta,
        custoUnitarioSnapshot.isAcceptableOrUnknown(
          data['custo_unitario_snapshot']!,
          _custoUnitarioSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('markup_snapshot')) {
      context.handle(
        _markupSnapshotMeta,
        markupSnapshot.isAcceptableOrUnknown(
          data['markup_snapshot']!,
          _markupSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ItensPedidoData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItensPedidoData(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      pedidoId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}pedido_id'],
          )!,
      produtoId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}produto_id'],
          )!,
      quantidade:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}quantidade'],
          )!,
      precoUnitario:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}preco_unitario'],
          )!,
      subtotal:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}subtotal'],
          )!,
      observacao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observacao'],
      ),
      produtoNomeSnapshot:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}produto_nome_snapshot'],
          )!,
      categoriaNomeSnapshot:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}categoria_nome_snapshot'],
          )!,
      produtoTipoSnapshot:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}produto_tipo_snapshot'],
          )!,
      custoUnitarioSnapshot:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}custo_unitario_snapshot'],
          )!,
      markupSnapshot:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}markup_snapshot'],
          )!,
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
    );
  }

  @override
  $ItensPedidoTable createAlias(String alias) {
    return $ItensPedidoTable(attachedDatabase, alias);
  }
}

class ItensPedidoData extends DataClass implements Insertable<ItensPedidoData> {
  final int id;
  final int pedidoId;
  final int produtoId;
  final double quantidade;
  final double precoUnitario;
  final double subtotal;
  final String? observacao;
  final String produtoNomeSnapshot;
  final String categoriaNomeSnapshot;
  final String produtoTipoSnapshot;
  final double custoUnitarioSnapshot;
  final double markupSnapshot;
  final DateTime createdAt;
  const ItensPedidoData({
    required this.id,
    required this.pedidoId,
    required this.produtoId,
    required this.quantidade,
    required this.precoUnitario,
    required this.subtotal,
    this.observacao,
    required this.produtoNomeSnapshot,
    required this.categoriaNomeSnapshot,
    required this.produtoTipoSnapshot,
    required this.custoUnitarioSnapshot,
    required this.markupSnapshot,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pedido_id'] = Variable<int>(pedidoId);
    map['produto_id'] = Variable<int>(produtoId);
    map['quantidade'] = Variable<double>(quantidade);
    map['preco_unitario'] = Variable<double>(precoUnitario);
    map['subtotal'] = Variable<double>(subtotal);
    if (!nullToAbsent || observacao != null) {
      map['observacao'] = Variable<String>(observacao);
    }
    map['produto_nome_snapshot'] = Variable<String>(produtoNomeSnapshot);
    map['categoria_nome_snapshot'] = Variable<String>(categoriaNomeSnapshot);
    map['produto_tipo_snapshot'] = Variable<String>(produtoTipoSnapshot);
    map['custo_unitario_snapshot'] = Variable<double>(custoUnitarioSnapshot);
    map['markup_snapshot'] = Variable<double>(markupSnapshot);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ItensPedidoCompanion toCompanion(bool nullToAbsent) {
    return ItensPedidoCompanion(
      id: Value(id),
      pedidoId: Value(pedidoId),
      produtoId: Value(produtoId),
      quantidade: Value(quantidade),
      precoUnitario: Value(precoUnitario),
      subtotal: Value(subtotal),
      observacao:
          observacao == null && nullToAbsent
              ? const Value.absent()
              : Value(observacao),
      produtoNomeSnapshot: Value(produtoNomeSnapshot),
      categoriaNomeSnapshot: Value(categoriaNomeSnapshot),
      produtoTipoSnapshot: Value(produtoTipoSnapshot),
      custoUnitarioSnapshot: Value(custoUnitarioSnapshot),
      markupSnapshot: Value(markupSnapshot),
      createdAt: Value(createdAt),
    );
  }

  factory ItensPedidoData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItensPedidoData(
      id: serializer.fromJson<int>(json['id']),
      pedidoId: serializer.fromJson<int>(json['pedidoId']),
      produtoId: serializer.fromJson<int>(json['produtoId']),
      quantidade: serializer.fromJson<double>(json['quantidade']),
      precoUnitario: serializer.fromJson<double>(json['precoUnitario']),
      subtotal: serializer.fromJson<double>(json['subtotal']),
      observacao: serializer.fromJson<String?>(json['observacao']),
      produtoNomeSnapshot: serializer.fromJson<String>(
        json['produtoNomeSnapshot'],
      ),
      categoriaNomeSnapshot: serializer.fromJson<String>(
        json['categoriaNomeSnapshot'],
      ),
      produtoTipoSnapshot: serializer.fromJson<String>(
        json['produtoTipoSnapshot'],
      ),
      custoUnitarioSnapshot: serializer.fromJson<double>(
        json['custoUnitarioSnapshot'],
      ),
      markupSnapshot: serializer.fromJson<double>(json['markupSnapshot']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'pedidoId': serializer.toJson<int>(pedidoId),
      'produtoId': serializer.toJson<int>(produtoId),
      'quantidade': serializer.toJson<double>(quantidade),
      'precoUnitario': serializer.toJson<double>(precoUnitario),
      'subtotal': serializer.toJson<double>(subtotal),
      'observacao': serializer.toJson<String?>(observacao),
      'produtoNomeSnapshot': serializer.toJson<String>(produtoNomeSnapshot),
      'categoriaNomeSnapshot': serializer.toJson<String>(categoriaNomeSnapshot),
      'produtoTipoSnapshot': serializer.toJson<String>(produtoTipoSnapshot),
      'custoUnitarioSnapshot': serializer.toJson<double>(custoUnitarioSnapshot),
      'markupSnapshot': serializer.toJson<double>(markupSnapshot),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ItensPedidoData copyWith({
    int? id,
    int? pedidoId,
    int? produtoId,
    double? quantidade,
    double? precoUnitario,
    double? subtotal,
    Value<String?> observacao = const Value.absent(),
    String? produtoNomeSnapshot,
    String? categoriaNomeSnapshot,
    String? produtoTipoSnapshot,
    double? custoUnitarioSnapshot,
    double? markupSnapshot,
    DateTime? createdAt,
  }) => ItensPedidoData(
    id: id ?? this.id,
    pedidoId: pedidoId ?? this.pedidoId,
    produtoId: produtoId ?? this.produtoId,
    quantidade: quantidade ?? this.quantidade,
    precoUnitario: precoUnitario ?? this.precoUnitario,
    subtotal: subtotal ?? this.subtotal,
    observacao: observacao.present ? observacao.value : this.observacao,
    produtoNomeSnapshot: produtoNomeSnapshot ?? this.produtoNomeSnapshot,
    categoriaNomeSnapshot: categoriaNomeSnapshot ?? this.categoriaNomeSnapshot,
    produtoTipoSnapshot: produtoTipoSnapshot ?? this.produtoTipoSnapshot,
    custoUnitarioSnapshot: custoUnitarioSnapshot ?? this.custoUnitarioSnapshot,
    markupSnapshot: markupSnapshot ?? this.markupSnapshot,
    createdAt: createdAt ?? this.createdAt,
  );
  ItensPedidoData copyWithCompanion(ItensPedidoCompanion data) {
    return ItensPedidoData(
      id: data.id.present ? data.id.value : this.id,
      pedidoId: data.pedidoId.present ? data.pedidoId.value : this.pedidoId,
      produtoId: data.produtoId.present ? data.produtoId.value : this.produtoId,
      quantidade:
          data.quantidade.present ? data.quantidade.value : this.quantidade,
      precoUnitario:
          data.precoUnitario.present
              ? data.precoUnitario.value
              : this.precoUnitario,
      subtotal: data.subtotal.present ? data.subtotal.value : this.subtotal,
      observacao:
          data.observacao.present ? data.observacao.value : this.observacao,
      produtoNomeSnapshot:
          data.produtoNomeSnapshot.present
              ? data.produtoNomeSnapshot.value
              : this.produtoNomeSnapshot,
      categoriaNomeSnapshot:
          data.categoriaNomeSnapshot.present
              ? data.categoriaNomeSnapshot.value
              : this.categoriaNomeSnapshot,
      produtoTipoSnapshot:
          data.produtoTipoSnapshot.present
              ? data.produtoTipoSnapshot.value
              : this.produtoTipoSnapshot,
      custoUnitarioSnapshot:
          data.custoUnitarioSnapshot.present
              ? data.custoUnitarioSnapshot.value
              : this.custoUnitarioSnapshot,
      markupSnapshot:
          data.markupSnapshot.present
              ? data.markupSnapshot.value
              : this.markupSnapshot,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItensPedidoData(')
          ..write('id: $id, ')
          ..write('pedidoId: $pedidoId, ')
          ..write('produtoId: $produtoId, ')
          ..write('quantidade: $quantidade, ')
          ..write('precoUnitario: $precoUnitario, ')
          ..write('subtotal: $subtotal, ')
          ..write('observacao: $observacao, ')
          ..write('produtoNomeSnapshot: $produtoNomeSnapshot, ')
          ..write('categoriaNomeSnapshot: $categoriaNomeSnapshot, ')
          ..write('produtoTipoSnapshot: $produtoTipoSnapshot, ')
          ..write('custoUnitarioSnapshot: $custoUnitarioSnapshot, ')
          ..write('markupSnapshot: $markupSnapshot, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    pedidoId,
    produtoId,
    quantidade,
    precoUnitario,
    subtotal,
    observacao,
    produtoNomeSnapshot,
    categoriaNomeSnapshot,
    produtoTipoSnapshot,
    custoUnitarioSnapshot,
    markupSnapshot,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItensPedidoData &&
          other.id == this.id &&
          other.pedidoId == this.pedidoId &&
          other.produtoId == this.produtoId &&
          other.quantidade == this.quantidade &&
          other.precoUnitario == this.precoUnitario &&
          other.subtotal == this.subtotal &&
          other.observacao == this.observacao &&
          other.produtoNomeSnapshot == this.produtoNomeSnapshot &&
          other.categoriaNomeSnapshot == this.categoriaNomeSnapshot &&
          other.produtoTipoSnapshot == this.produtoTipoSnapshot &&
          other.custoUnitarioSnapshot == this.custoUnitarioSnapshot &&
          other.markupSnapshot == this.markupSnapshot &&
          other.createdAt == this.createdAt);
}

class ItensPedidoCompanion extends UpdateCompanion<ItensPedidoData> {
  final Value<int> id;
  final Value<int> pedidoId;
  final Value<int> produtoId;
  final Value<double> quantidade;
  final Value<double> precoUnitario;
  final Value<double> subtotal;
  final Value<String?> observacao;
  final Value<String> produtoNomeSnapshot;
  final Value<String> categoriaNomeSnapshot;
  final Value<String> produtoTipoSnapshot;
  final Value<double> custoUnitarioSnapshot;
  final Value<double> markupSnapshot;
  final Value<DateTime> createdAt;
  const ItensPedidoCompanion({
    this.id = const Value.absent(),
    this.pedidoId = const Value.absent(),
    this.produtoId = const Value.absent(),
    this.quantidade = const Value.absent(),
    this.precoUnitario = const Value.absent(),
    this.subtotal = const Value.absent(),
    this.observacao = const Value.absent(),
    this.produtoNomeSnapshot = const Value.absent(),
    this.categoriaNomeSnapshot = const Value.absent(),
    this.produtoTipoSnapshot = const Value.absent(),
    this.custoUnitarioSnapshot = const Value.absent(),
    this.markupSnapshot = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ItensPedidoCompanion.insert({
    this.id = const Value.absent(),
    required int pedidoId,
    required int produtoId,
    required double quantidade,
    required double precoUnitario,
    required double subtotal,
    this.observacao = const Value.absent(),
    this.produtoNomeSnapshot = const Value.absent(),
    this.categoriaNomeSnapshot = const Value.absent(),
    this.produtoTipoSnapshot = const Value.absent(),
    this.custoUnitarioSnapshot = const Value.absent(),
    this.markupSnapshot = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : pedidoId = Value(pedidoId),
       produtoId = Value(produtoId),
       quantidade = Value(quantidade),
       precoUnitario = Value(precoUnitario),
       subtotal = Value(subtotal);
  static Insertable<ItensPedidoData> custom({
    Expression<int>? id,
    Expression<int>? pedidoId,
    Expression<int>? produtoId,
    Expression<double>? quantidade,
    Expression<double>? precoUnitario,
    Expression<double>? subtotal,
    Expression<String>? observacao,
    Expression<String>? produtoNomeSnapshot,
    Expression<String>? categoriaNomeSnapshot,
    Expression<String>? produtoTipoSnapshot,
    Expression<double>? custoUnitarioSnapshot,
    Expression<double>? markupSnapshot,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (pedidoId != null) 'pedido_id': pedidoId,
      if (produtoId != null) 'produto_id': produtoId,
      if (quantidade != null) 'quantidade': quantidade,
      if (precoUnitario != null) 'preco_unitario': precoUnitario,
      if (subtotal != null) 'subtotal': subtotal,
      if (observacao != null) 'observacao': observacao,
      if (produtoNomeSnapshot != null)
        'produto_nome_snapshot': produtoNomeSnapshot,
      if (categoriaNomeSnapshot != null)
        'categoria_nome_snapshot': categoriaNomeSnapshot,
      if (produtoTipoSnapshot != null)
        'produto_tipo_snapshot': produtoTipoSnapshot,
      if (custoUnitarioSnapshot != null)
        'custo_unitario_snapshot': custoUnitarioSnapshot,
      if (markupSnapshot != null) 'markup_snapshot': markupSnapshot,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ItensPedidoCompanion copyWith({
    Value<int>? id,
    Value<int>? pedidoId,
    Value<int>? produtoId,
    Value<double>? quantidade,
    Value<double>? precoUnitario,
    Value<double>? subtotal,
    Value<String?>? observacao,
    Value<String>? produtoNomeSnapshot,
    Value<String>? categoriaNomeSnapshot,
    Value<String>? produtoTipoSnapshot,
    Value<double>? custoUnitarioSnapshot,
    Value<double>? markupSnapshot,
    Value<DateTime>? createdAt,
  }) {
    return ItensPedidoCompanion(
      id: id ?? this.id,
      pedidoId: pedidoId ?? this.pedidoId,
      produtoId: produtoId ?? this.produtoId,
      quantidade: quantidade ?? this.quantidade,
      precoUnitario: precoUnitario ?? this.precoUnitario,
      subtotal: subtotal ?? this.subtotal,
      observacao: observacao ?? this.observacao,
      produtoNomeSnapshot: produtoNomeSnapshot ?? this.produtoNomeSnapshot,
      categoriaNomeSnapshot:
          categoriaNomeSnapshot ?? this.categoriaNomeSnapshot,
      produtoTipoSnapshot: produtoTipoSnapshot ?? this.produtoTipoSnapshot,
      custoUnitarioSnapshot:
          custoUnitarioSnapshot ?? this.custoUnitarioSnapshot,
      markupSnapshot: markupSnapshot ?? this.markupSnapshot,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (pedidoId.present) {
      map['pedido_id'] = Variable<int>(pedidoId.value);
    }
    if (produtoId.present) {
      map['produto_id'] = Variable<int>(produtoId.value);
    }
    if (quantidade.present) {
      map['quantidade'] = Variable<double>(quantidade.value);
    }
    if (precoUnitario.present) {
      map['preco_unitario'] = Variable<double>(precoUnitario.value);
    }
    if (subtotal.present) {
      map['subtotal'] = Variable<double>(subtotal.value);
    }
    if (observacao.present) {
      map['observacao'] = Variable<String>(observacao.value);
    }
    if (produtoNomeSnapshot.present) {
      map['produto_nome_snapshot'] = Variable<String>(
        produtoNomeSnapshot.value,
      );
    }
    if (categoriaNomeSnapshot.present) {
      map['categoria_nome_snapshot'] = Variable<String>(
        categoriaNomeSnapshot.value,
      );
    }
    if (produtoTipoSnapshot.present) {
      map['produto_tipo_snapshot'] = Variable<String>(
        produtoTipoSnapshot.value,
      );
    }
    if (custoUnitarioSnapshot.present) {
      map['custo_unitario_snapshot'] = Variable<double>(
        custoUnitarioSnapshot.value,
      );
    }
    if (markupSnapshot.present) {
      map['markup_snapshot'] = Variable<double>(markupSnapshot.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItensPedidoCompanion(')
          ..write('id: $id, ')
          ..write('pedidoId: $pedidoId, ')
          ..write('produtoId: $produtoId, ')
          ..write('quantidade: $quantidade, ')
          ..write('precoUnitario: $precoUnitario, ')
          ..write('subtotal: $subtotal, ')
          ..write('observacao: $observacao, ')
          ..write('produtoNomeSnapshot: $produtoNomeSnapshot, ')
          ..write('categoriaNomeSnapshot: $categoriaNomeSnapshot, ')
          ..write('produtoTipoSnapshot: $produtoTipoSnapshot, ')
          ..write('custoUnitarioSnapshot: $custoUnitarioSnapshot, ')
          ..write('markupSnapshot: $markupSnapshot, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $EstoqueTable extends Estoque with TableInfo<$EstoqueTable, EstoqueData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EstoqueTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _produtoIdMeta = const VerificationMeta(
    'produtoId',
  );
  @override
  late final GeneratedColumn<int> produtoId = GeneratedColumn<int>(
    'produto_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES produtos (id)',
    ),
  );
  static const VerificationMeta _quantidadeAtualMeta = const VerificationMeta(
    'quantidadeAtual',
  );
  @override
  late final GeneratedColumn<double> quantidadeAtual = GeneratedColumn<double>(
    'quantidade_atual',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _quantidadeMinimaMeta = const VerificationMeta(
    'quantidadeMinima',
  );
  @override
  late final GeneratedColumn<double> quantidadeMinima = GeneratedColumn<double>(
    'quantidade_minima',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    produtoId,
    quantidadeAtual,
    quantidadeMinima,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'estoque';
  @override
  VerificationContext validateIntegrity(
    Insertable<EstoqueData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('produto_id')) {
      context.handle(
        _produtoIdMeta,
        produtoId.isAcceptableOrUnknown(data['produto_id']!, _produtoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_produtoIdMeta);
    }
    if (data.containsKey('quantidade_atual')) {
      context.handle(
        _quantidadeAtualMeta,
        quantidadeAtual.isAcceptableOrUnknown(
          data['quantidade_atual']!,
          _quantidadeAtualMeta,
        ),
      );
    }
    if (data.containsKey('quantidade_minima')) {
      context.handle(
        _quantidadeMinimaMeta,
        quantidadeMinima.isAcceptableOrUnknown(
          data['quantidade_minima']!,
          _quantidadeMinimaMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EstoqueData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EstoqueData(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      produtoId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}produto_id'],
          )!,
      quantidadeAtual:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}quantidade_atual'],
          )!,
      quantidadeMinima:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}quantidade_minima'],
          )!,
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $EstoqueTable createAlias(String alias) {
    return $EstoqueTable(attachedDatabase, alias);
  }
}

class EstoqueData extends DataClass implements Insertable<EstoqueData> {
  final int id;
  final int produtoId;
  final double quantidadeAtual;
  final double quantidadeMinima;
  final DateTime createdAt;
  final DateTime? updatedAt;
  const EstoqueData({
    required this.id,
    required this.produtoId,
    required this.quantidadeAtual,
    required this.quantidadeMinima,
    required this.createdAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['produto_id'] = Variable<int>(produtoId);
    map['quantidade_atual'] = Variable<double>(quantidadeAtual);
    map['quantidade_minima'] = Variable<double>(quantidadeMinima);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  EstoqueCompanion toCompanion(bool nullToAbsent) {
    return EstoqueCompanion(
      id: Value(id),
      produtoId: Value(produtoId),
      quantidadeAtual: Value(quantidadeAtual),
      quantidadeMinima: Value(quantidadeMinima),
      createdAt: Value(createdAt),
      updatedAt:
          updatedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(updatedAt),
    );
  }

  factory EstoqueData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EstoqueData(
      id: serializer.fromJson<int>(json['id']),
      produtoId: serializer.fromJson<int>(json['produtoId']),
      quantidadeAtual: serializer.fromJson<double>(json['quantidadeAtual']),
      quantidadeMinima: serializer.fromJson<double>(json['quantidadeMinima']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'produtoId': serializer.toJson<int>(produtoId),
      'quantidadeAtual': serializer.toJson<double>(quantidadeAtual),
      'quantidadeMinima': serializer.toJson<double>(quantidadeMinima),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  EstoqueData copyWith({
    int? id,
    int? produtoId,
    double? quantidadeAtual,
    double? quantidadeMinima,
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => EstoqueData(
    id: id ?? this.id,
    produtoId: produtoId ?? this.produtoId,
    quantidadeAtual: quantidadeAtual ?? this.quantidadeAtual,
    quantidadeMinima: quantidadeMinima ?? this.quantidadeMinima,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  EstoqueData copyWithCompanion(EstoqueCompanion data) {
    return EstoqueData(
      id: data.id.present ? data.id.value : this.id,
      produtoId: data.produtoId.present ? data.produtoId.value : this.produtoId,
      quantidadeAtual:
          data.quantidadeAtual.present
              ? data.quantidadeAtual.value
              : this.quantidadeAtual,
      quantidadeMinima:
          data.quantidadeMinima.present
              ? data.quantidadeMinima.value
              : this.quantidadeMinima,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EstoqueData(')
          ..write('id: $id, ')
          ..write('produtoId: $produtoId, ')
          ..write('quantidadeAtual: $quantidadeAtual, ')
          ..write('quantidadeMinima: $quantidadeMinima, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    produtoId,
    quantidadeAtual,
    quantidadeMinima,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EstoqueData &&
          other.id == this.id &&
          other.produtoId == this.produtoId &&
          other.quantidadeAtual == this.quantidadeAtual &&
          other.quantidadeMinima == this.quantidadeMinima &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class EstoqueCompanion extends UpdateCompanion<EstoqueData> {
  final Value<int> id;
  final Value<int> produtoId;
  final Value<double> quantidadeAtual;
  final Value<double> quantidadeMinima;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  const EstoqueCompanion({
    this.id = const Value.absent(),
    this.produtoId = const Value.absent(),
    this.quantidadeAtual = const Value.absent(),
    this.quantidadeMinima = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  EstoqueCompanion.insert({
    this.id = const Value.absent(),
    required int produtoId,
    this.quantidadeAtual = const Value.absent(),
    this.quantidadeMinima = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : produtoId = Value(produtoId);
  static Insertable<EstoqueData> custom({
    Expression<int>? id,
    Expression<int>? produtoId,
    Expression<double>? quantidadeAtual,
    Expression<double>? quantidadeMinima,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (produtoId != null) 'produto_id': produtoId,
      if (quantidadeAtual != null) 'quantidade_atual': quantidadeAtual,
      if (quantidadeMinima != null) 'quantidade_minima': quantidadeMinima,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  EstoqueCompanion copyWith({
    Value<int>? id,
    Value<int>? produtoId,
    Value<double>? quantidadeAtual,
    Value<double>? quantidadeMinima,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
  }) {
    return EstoqueCompanion(
      id: id ?? this.id,
      produtoId: produtoId ?? this.produtoId,
      quantidadeAtual: quantidadeAtual ?? this.quantidadeAtual,
      quantidadeMinima: quantidadeMinima ?? this.quantidadeMinima,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (produtoId.present) {
      map['produto_id'] = Variable<int>(produtoId.value);
    }
    if (quantidadeAtual.present) {
      map['quantidade_atual'] = Variable<double>(quantidadeAtual.value);
    }
    if (quantidadeMinima.present) {
      map['quantidade_minima'] = Variable<double>(quantidadeMinima.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EstoqueCompanion(')
          ..write('id: $id, ')
          ..write('produtoId: $produtoId, ')
          ..write('quantidadeAtual: $quantidadeAtual, ')
          ..write('quantidadeMinima: $quantidadeMinima, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $MovimentacoesEstoqueTable extends MovimentacoesEstoque
    with TableInfo<$MovimentacoesEstoqueTable, MovimentacoesEstoqueData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MovimentacoesEstoqueTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _produtoIdMeta = const VerificationMeta(
    'produtoId',
  );
  @override
  late final GeneratedColumn<int> produtoId = GeneratedColumn<int>(
    'produto_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES produtos (id)',
    ),
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantidadeMeta = const VerificationMeta(
    'quantidade',
  );
  @override
  late final GeneratedColumn<double> quantidade = GeneratedColumn<double>(
    'quantidade',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _saldoAnteriorMeta = const VerificationMeta(
    'saldoAnterior',
  );
  @override
  late final GeneratedColumn<double> saldoAnterior = GeneratedColumn<double>(
    'saldo_anterior',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _saldoPosteriorMeta = const VerificationMeta(
    'saldoPosterior',
  );
  @override
  late final GeneratedColumn<double> saldoPosterior = GeneratedColumn<double>(
    'saldo_posterior',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _observacaoMeta = const VerificationMeta(
    'observacao',
  );
  @override
  late final GeneratedColumn<String> observacao = GeneratedColumn<String>(
    'observacao',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pedidoIdMeta = const VerificationMeta(
    'pedidoId',
  );
  @override
  late final GeneratedColumn<int> pedidoId = GeneratedColumn<int>(
    'pedido_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pedidos (id)',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    produtoId,
    tipo,
    quantidade,
    saldoAnterior,
    saldoPosterior,
    observacao,
    pedidoId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'movimentacoes_estoque';
  @override
  VerificationContext validateIntegrity(
    Insertable<MovimentacoesEstoqueData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('produto_id')) {
      context.handle(
        _produtoIdMeta,
        produtoId.isAcceptableOrUnknown(data['produto_id']!, _produtoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_produtoIdMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('quantidade')) {
      context.handle(
        _quantidadeMeta,
        quantidade.isAcceptableOrUnknown(data['quantidade']!, _quantidadeMeta),
      );
    } else if (isInserting) {
      context.missing(_quantidadeMeta);
    }
    if (data.containsKey('saldo_anterior')) {
      context.handle(
        _saldoAnteriorMeta,
        saldoAnterior.isAcceptableOrUnknown(
          data['saldo_anterior']!,
          _saldoAnteriorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_saldoAnteriorMeta);
    }
    if (data.containsKey('saldo_posterior')) {
      context.handle(
        _saldoPosteriorMeta,
        saldoPosterior.isAcceptableOrUnknown(
          data['saldo_posterior']!,
          _saldoPosteriorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_saldoPosteriorMeta);
    }
    if (data.containsKey('observacao')) {
      context.handle(
        _observacaoMeta,
        observacao.isAcceptableOrUnknown(data['observacao']!, _observacaoMeta),
      );
    }
    if (data.containsKey('pedido_id')) {
      context.handle(
        _pedidoIdMeta,
        pedidoId.isAcceptableOrUnknown(data['pedido_id']!, _pedidoIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MovimentacoesEstoqueData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MovimentacoesEstoqueData(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      produtoId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}produto_id'],
          )!,
      tipo:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}tipo'],
          )!,
      quantidade:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}quantidade'],
          )!,
      saldoAnterior:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}saldo_anterior'],
          )!,
      saldoPosterior:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}saldo_posterior'],
          )!,
      observacao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observacao'],
      ),
      pedidoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pedido_id'],
      ),
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
    );
  }

  @override
  $MovimentacoesEstoqueTable createAlias(String alias) {
    return $MovimentacoesEstoqueTable(attachedDatabase, alias);
  }
}

class MovimentacoesEstoqueData extends DataClass
    implements Insertable<MovimentacoesEstoqueData> {
  final int id;
  final int produtoId;
  final String tipo;
  final double quantidade;
  final double saldoAnterior;
  final double saldoPosterior;
  final String? observacao;
  final int? pedidoId;
  final DateTime createdAt;
  const MovimentacoesEstoqueData({
    required this.id,
    required this.produtoId,
    required this.tipo,
    required this.quantidade,
    required this.saldoAnterior,
    required this.saldoPosterior,
    this.observacao,
    this.pedidoId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['produto_id'] = Variable<int>(produtoId);
    map['tipo'] = Variable<String>(tipo);
    map['quantidade'] = Variable<double>(quantidade);
    map['saldo_anterior'] = Variable<double>(saldoAnterior);
    map['saldo_posterior'] = Variable<double>(saldoPosterior);
    if (!nullToAbsent || observacao != null) {
      map['observacao'] = Variable<String>(observacao);
    }
    if (!nullToAbsent || pedidoId != null) {
      map['pedido_id'] = Variable<int>(pedidoId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MovimentacoesEstoqueCompanion toCompanion(bool nullToAbsent) {
    return MovimentacoesEstoqueCompanion(
      id: Value(id),
      produtoId: Value(produtoId),
      tipo: Value(tipo),
      quantidade: Value(quantidade),
      saldoAnterior: Value(saldoAnterior),
      saldoPosterior: Value(saldoPosterior),
      observacao:
          observacao == null && nullToAbsent
              ? const Value.absent()
              : Value(observacao),
      pedidoId:
          pedidoId == null && nullToAbsent
              ? const Value.absent()
              : Value(pedidoId),
      createdAt: Value(createdAt),
    );
  }

  factory MovimentacoesEstoqueData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MovimentacoesEstoqueData(
      id: serializer.fromJson<int>(json['id']),
      produtoId: serializer.fromJson<int>(json['produtoId']),
      tipo: serializer.fromJson<String>(json['tipo']),
      quantidade: serializer.fromJson<double>(json['quantidade']),
      saldoAnterior: serializer.fromJson<double>(json['saldoAnterior']),
      saldoPosterior: serializer.fromJson<double>(json['saldoPosterior']),
      observacao: serializer.fromJson<String?>(json['observacao']),
      pedidoId: serializer.fromJson<int?>(json['pedidoId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'produtoId': serializer.toJson<int>(produtoId),
      'tipo': serializer.toJson<String>(tipo),
      'quantidade': serializer.toJson<double>(quantidade),
      'saldoAnterior': serializer.toJson<double>(saldoAnterior),
      'saldoPosterior': serializer.toJson<double>(saldoPosterior),
      'observacao': serializer.toJson<String?>(observacao),
      'pedidoId': serializer.toJson<int?>(pedidoId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  MovimentacoesEstoqueData copyWith({
    int? id,
    int? produtoId,
    String? tipo,
    double? quantidade,
    double? saldoAnterior,
    double? saldoPosterior,
    Value<String?> observacao = const Value.absent(),
    Value<int?> pedidoId = const Value.absent(),
    DateTime? createdAt,
  }) => MovimentacoesEstoqueData(
    id: id ?? this.id,
    produtoId: produtoId ?? this.produtoId,
    tipo: tipo ?? this.tipo,
    quantidade: quantidade ?? this.quantidade,
    saldoAnterior: saldoAnterior ?? this.saldoAnterior,
    saldoPosterior: saldoPosterior ?? this.saldoPosterior,
    observacao: observacao.present ? observacao.value : this.observacao,
    pedidoId: pedidoId.present ? pedidoId.value : this.pedidoId,
    createdAt: createdAt ?? this.createdAt,
  );
  MovimentacoesEstoqueData copyWithCompanion(
    MovimentacoesEstoqueCompanion data,
  ) {
    return MovimentacoesEstoqueData(
      id: data.id.present ? data.id.value : this.id,
      produtoId: data.produtoId.present ? data.produtoId.value : this.produtoId,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      quantidade:
          data.quantidade.present ? data.quantidade.value : this.quantidade,
      saldoAnterior:
          data.saldoAnterior.present
              ? data.saldoAnterior.value
              : this.saldoAnterior,
      saldoPosterior:
          data.saldoPosterior.present
              ? data.saldoPosterior.value
              : this.saldoPosterior,
      observacao:
          data.observacao.present ? data.observacao.value : this.observacao,
      pedidoId: data.pedidoId.present ? data.pedidoId.value : this.pedidoId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MovimentacoesEstoqueData(')
          ..write('id: $id, ')
          ..write('produtoId: $produtoId, ')
          ..write('tipo: $tipo, ')
          ..write('quantidade: $quantidade, ')
          ..write('saldoAnterior: $saldoAnterior, ')
          ..write('saldoPosterior: $saldoPosterior, ')
          ..write('observacao: $observacao, ')
          ..write('pedidoId: $pedidoId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    produtoId,
    tipo,
    quantidade,
    saldoAnterior,
    saldoPosterior,
    observacao,
    pedidoId,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MovimentacoesEstoqueData &&
          other.id == this.id &&
          other.produtoId == this.produtoId &&
          other.tipo == this.tipo &&
          other.quantidade == this.quantidade &&
          other.saldoAnterior == this.saldoAnterior &&
          other.saldoPosterior == this.saldoPosterior &&
          other.observacao == this.observacao &&
          other.pedidoId == this.pedidoId &&
          other.createdAt == this.createdAt);
}

class MovimentacoesEstoqueCompanion
    extends UpdateCompanion<MovimentacoesEstoqueData> {
  final Value<int> id;
  final Value<int> produtoId;
  final Value<String> tipo;
  final Value<double> quantidade;
  final Value<double> saldoAnterior;
  final Value<double> saldoPosterior;
  final Value<String?> observacao;
  final Value<int?> pedidoId;
  final Value<DateTime> createdAt;
  const MovimentacoesEstoqueCompanion({
    this.id = const Value.absent(),
    this.produtoId = const Value.absent(),
    this.tipo = const Value.absent(),
    this.quantidade = const Value.absent(),
    this.saldoAnterior = const Value.absent(),
    this.saldoPosterior = const Value.absent(),
    this.observacao = const Value.absent(),
    this.pedidoId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  MovimentacoesEstoqueCompanion.insert({
    this.id = const Value.absent(),
    required int produtoId,
    required String tipo,
    required double quantidade,
    required double saldoAnterior,
    required double saldoPosterior,
    this.observacao = const Value.absent(),
    this.pedidoId = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : produtoId = Value(produtoId),
       tipo = Value(tipo),
       quantidade = Value(quantidade),
       saldoAnterior = Value(saldoAnterior),
       saldoPosterior = Value(saldoPosterior);
  static Insertable<MovimentacoesEstoqueData> custom({
    Expression<int>? id,
    Expression<int>? produtoId,
    Expression<String>? tipo,
    Expression<double>? quantidade,
    Expression<double>? saldoAnterior,
    Expression<double>? saldoPosterior,
    Expression<String>? observacao,
    Expression<int>? pedidoId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (produtoId != null) 'produto_id': produtoId,
      if (tipo != null) 'tipo': tipo,
      if (quantidade != null) 'quantidade': quantidade,
      if (saldoAnterior != null) 'saldo_anterior': saldoAnterior,
      if (saldoPosterior != null) 'saldo_posterior': saldoPosterior,
      if (observacao != null) 'observacao': observacao,
      if (pedidoId != null) 'pedido_id': pedidoId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  MovimentacoesEstoqueCompanion copyWith({
    Value<int>? id,
    Value<int>? produtoId,
    Value<String>? tipo,
    Value<double>? quantidade,
    Value<double>? saldoAnterior,
    Value<double>? saldoPosterior,
    Value<String?>? observacao,
    Value<int?>? pedidoId,
    Value<DateTime>? createdAt,
  }) {
    return MovimentacoesEstoqueCompanion(
      id: id ?? this.id,
      produtoId: produtoId ?? this.produtoId,
      tipo: tipo ?? this.tipo,
      quantidade: quantidade ?? this.quantidade,
      saldoAnterior: saldoAnterior ?? this.saldoAnterior,
      saldoPosterior: saldoPosterior ?? this.saldoPosterior,
      observacao: observacao ?? this.observacao,
      pedidoId: pedidoId ?? this.pedidoId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (produtoId.present) {
      map['produto_id'] = Variable<int>(produtoId.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (quantidade.present) {
      map['quantidade'] = Variable<double>(quantidade.value);
    }
    if (saldoAnterior.present) {
      map['saldo_anterior'] = Variable<double>(saldoAnterior.value);
    }
    if (saldoPosterior.present) {
      map['saldo_posterior'] = Variable<double>(saldoPosterior.value);
    }
    if (observacao.present) {
      map['observacao'] = Variable<String>(observacao.value);
    }
    if (pedidoId.present) {
      map['pedido_id'] = Variable<int>(pedidoId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MovimentacoesEstoqueCompanion(')
          ..write('id: $id, ')
          ..write('produtoId: $produtoId, ')
          ..write('tipo: $tipo, ')
          ..write('quantidade: $quantidade, ')
          ..write('saldoAnterior: $saldoAnterior, ')
          ..write('saldoPosterior: $saldoPosterior, ')
          ..write('observacao: $observacao, ')
          ..write('pedidoId: $pedidoId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $LotesEstoqueTable extends LotesEstoque
    with TableInfo<$LotesEstoqueTable, LotesEstoqueData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LotesEstoqueTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _produtoIdMeta = const VerificationMeta(
    'produtoId',
  );
  @override
  late final GeneratedColumn<int> produtoId = GeneratedColumn<int>(
    'produto_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES produtos (id)',
    ),
  );
  static const VerificationMeta _origemMeta = const VerificationMeta('origem');
  @override
  late final GeneratedColumn<String> origem = GeneratedColumn<String>(
    'origem',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantidadeInicialMeta = const VerificationMeta(
    'quantidadeInicial',
  );
  @override
  late final GeneratedColumn<double> quantidadeInicial =
      GeneratedColumn<double>(
        'quantidade_inicial',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _quantidadeDisponivelMeta =
      const VerificationMeta('quantidadeDisponivel');
  @override
  late final GeneratedColumn<double> quantidadeDisponivel =
      GeneratedColumn<double>(
        'quantidade_disponivel',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _custoUnitarioMeta = const VerificationMeta(
    'custoUnitario',
  );
  @override
  late final GeneratedColumn<double> custoUnitario = GeneratedColumn<double>(
    'custo_unitario',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _valorTotalMeta = const VerificationMeta(
    'valorTotal',
  );
  @override
  late final GeneratedColumn<double> valorTotal = GeneratedColumn<double>(
    'valor_total',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _observacaoMeta = const VerificationMeta(
    'observacao',
  );
  @override
  late final GeneratedColumn<String> observacao = GeneratedColumn<String>(
    'observacao',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dataEntradaMeta = const VerificationMeta(
    'dataEntrada',
  );
  @override
  late final GeneratedColumn<DateTime> dataEntrada = GeneratedColumn<DateTime>(
    'data_entrada',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    produtoId,
    origem,
    quantidadeInicial,
    quantidadeDisponivel,
    custoUnitario,
    valorTotal,
    observacao,
    dataEntrada,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lotes_estoque';
  @override
  VerificationContext validateIntegrity(
    Insertable<LotesEstoqueData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('produto_id')) {
      context.handle(
        _produtoIdMeta,
        produtoId.isAcceptableOrUnknown(data['produto_id']!, _produtoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_produtoIdMeta);
    }
    if (data.containsKey('origem')) {
      context.handle(
        _origemMeta,
        origem.isAcceptableOrUnknown(data['origem']!, _origemMeta),
      );
    } else if (isInserting) {
      context.missing(_origemMeta);
    }
    if (data.containsKey('quantidade_inicial')) {
      context.handle(
        _quantidadeInicialMeta,
        quantidadeInicial.isAcceptableOrUnknown(
          data['quantidade_inicial']!,
          _quantidadeInicialMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantidadeInicialMeta);
    }
    if (data.containsKey('quantidade_disponivel')) {
      context.handle(
        _quantidadeDisponivelMeta,
        quantidadeDisponivel.isAcceptableOrUnknown(
          data['quantidade_disponivel']!,
          _quantidadeDisponivelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantidadeDisponivelMeta);
    }
    if (data.containsKey('custo_unitario')) {
      context.handle(
        _custoUnitarioMeta,
        custoUnitario.isAcceptableOrUnknown(
          data['custo_unitario']!,
          _custoUnitarioMeta,
        ),
      );
    }
    if (data.containsKey('valor_total')) {
      context.handle(
        _valorTotalMeta,
        valorTotal.isAcceptableOrUnknown(data['valor_total']!, _valorTotalMeta),
      );
    }
    if (data.containsKey('observacao')) {
      context.handle(
        _observacaoMeta,
        observacao.isAcceptableOrUnknown(data['observacao']!, _observacaoMeta),
      );
    }
    if (data.containsKey('data_entrada')) {
      context.handle(
        _dataEntradaMeta,
        dataEntrada.isAcceptableOrUnknown(
          data['data_entrada']!,
          _dataEntradaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dataEntradaMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LotesEstoqueData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LotesEstoqueData(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      produtoId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}produto_id'],
          )!,
      origem:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}origem'],
          )!,
      quantidadeInicial:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}quantidade_inicial'],
          )!,
      quantidadeDisponivel:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}quantidade_disponivel'],
          )!,
      custoUnitario:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}custo_unitario'],
          )!,
      valorTotal:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}valor_total'],
          )!,
      observacao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observacao'],
      ),
      dataEntrada:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}data_entrada'],
          )!,
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $LotesEstoqueTable createAlias(String alias) {
    return $LotesEstoqueTable(attachedDatabase, alias);
  }
}

class LotesEstoqueData extends DataClass
    implements Insertable<LotesEstoqueData> {
  final int id;
  final int produtoId;
  final String origem;
  final double quantidadeInicial;
  final double quantidadeDisponivel;
  final double custoUnitario;
  final double valorTotal;
  final String? observacao;
  final DateTime dataEntrada;
  final DateTime createdAt;
  final DateTime? updatedAt;
  const LotesEstoqueData({
    required this.id,
    required this.produtoId,
    required this.origem,
    required this.quantidadeInicial,
    required this.quantidadeDisponivel,
    required this.custoUnitario,
    required this.valorTotal,
    this.observacao,
    required this.dataEntrada,
    required this.createdAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['produto_id'] = Variable<int>(produtoId);
    map['origem'] = Variable<String>(origem);
    map['quantidade_inicial'] = Variable<double>(quantidadeInicial);
    map['quantidade_disponivel'] = Variable<double>(quantidadeDisponivel);
    map['custo_unitario'] = Variable<double>(custoUnitario);
    map['valor_total'] = Variable<double>(valorTotal);
    if (!nullToAbsent || observacao != null) {
      map['observacao'] = Variable<String>(observacao);
    }
    map['data_entrada'] = Variable<DateTime>(dataEntrada);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  LotesEstoqueCompanion toCompanion(bool nullToAbsent) {
    return LotesEstoqueCompanion(
      id: Value(id),
      produtoId: Value(produtoId),
      origem: Value(origem),
      quantidadeInicial: Value(quantidadeInicial),
      quantidadeDisponivel: Value(quantidadeDisponivel),
      custoUnitario: Value(custoUnitario),
      valorTotal: Value(valorTotal),
      observacao:
          observacao == null && nullToAbsent
              ? const Value.absent()
              : Value(observacao),
      dataEntrada: Value(dataEntrada),
      createdAt: Value(createdAt),
      updatedAt:
          updatedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(updatedAt),
    );
  }

  factory LotesEstoqueData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LotesEstoqueData(
      id: serializer.fromJson<int>(json['id']),
      produtoId: serializer.fromJson<int>(json['produtoId']),
      origem: serializer.fromJson<String>(json['origem']),
      quantidadeInicial: serializer.fromJson<double>(json['quantidadeInicial']),
      quantidadeDisponivel: serializer.fromJson<double>(
        json['quantidadeDisponivel'],
      ),
      custoUnitario: serializer.fromJson<double>(json['custoUnitario']),
      valorTotal: serializer.fromJson<double>(json['valorTotal']),
      observacao: serializer.fromJson<String?>(json['observacao']),
      dataEntrada: serializer.fromJson<DateTime>(json['dataEntrada']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'produtoId': serializer.toJson<int>(produtoId),
      'origem': serializer.toJson<String>(origem),
      'quantidadeInicial': serializer.toJson<double>(quantidadeInicial),
      'quantidadeDisponivel': serializer.toJson<double>(quantidadeDisponivel),
      'custoUnitario': serializer.toJson<double>(custoUnitario),
      'valorTotal': serializer.toJson<double>(valorTotal),
      'observacao': serializer.toJson<String?>(observacao),
      'dataEntrada': serializer.toJson<DateTime>(dataEntrada),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  LotesEstoqueData copyWith({
    int? id,
    int? produtoId,
    String? origem,
    double? quantidadeInicial,
    double? quantidadeDisponivel,
    double? custoUnitario,
    double? valorTotal,
    Value<String?> observacao = const Value.absent(),
    DateTime? dataEntrada,
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => LotesEstoqueData(
    id: id ?? this.id,
    produtoId: produtoId ?? this.produtoId,
    origem: origem ?? this.origem,
    quantidadeInicial: quantidadeInicial ?? this.quantidadeInicial,
    quantidadeDisponivel: quantidadeDisponivel ?? this.quantidadeDisponivel,
    custoUnitario: custoUnitario ?? this.custoUnitario,
    valorTotal: valorTotal ?? this.valorTotal,
    observacao: observacao.present ? observacao.value : this.observacao,
    dataEntrada: dataEntrada ?? this.dataEntrada,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  LotesEstoqueData copyWithCompanion(LotesEstoqueCompanion data) {
    return LotesEstoqueData(
      id: data.id.present ? data.id.value : this.id,
      produtoId: data.produtoId.present ? data.produtoId.value : this.produtoId,
      origem: data.origem.present ? data.origem.value : this.origem,
      quantidadeInicial:
          data.quantidadeInicial.present
              ? data.quantidadeInicial.value
              : this.quantidadeInicial,
      quantidadeDisponivel:
          data.quantidadeDisponivel.present
              ? data.quantidadeDisponivel.value
              : this.quantidadeDisponivel,
      custoUnitario:
          data.custoUnitario.present
              ? data.custoUnitario.value
              : this.custoUnitario,
      valorTotal:
          data.valorTotal.present ? data.valorTotal.value : this.valorTotal,
      observacao:
          data.observacao.present ? data.observacao.value : this.observacao,
      dataEntrada:
          data.dataEntrada.present ? data.dataEntrada.value : this.dataEntrada,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LotesEstoqueData(')
          ..write('id: $id, ')
          ..write('produtoId: $produtoId, ')
          ..write('origem: $origem, ')
          ..write('quantidadeInicial: $quantidadeInicial, ')
          ..write('quantidadeDisponivel: $quantidadeDisponivel, ')
          ..write('custoUnitario: $custoUnitario, ')
          ..write('valorTotal: $valorTotal, ')
          ..write('observacao: $observacao, ')
          ..write('dataEntrada: $dataEntrada, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    produtoId,
    origem,
    quantidadeInicial,
    quantidadeDisponivel,
    custoUnitario,
    valorTotal,
    observacao,
    dataEntrada,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LotesEstoqueData &&
          other.id == this.id &&
          other.produtoId == this.produtoId &&
          other.origem == this.origem &&
          other.quantidadeInicial == this.quantidadeInicial &&
          other.quantidadeDisponivel == this.quantidadeDisponivel &&
          other.custoUnitario == this.custoUnitario &&
          other.valorTotal == this.valorTotal &&
          other.observacao == this.observacao &&
          other.dataEntrada == this.dataEntrada &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class LotesEstoqueCompanion extends UpdateCompanion<LotesEstoqueData> {
  final Value<int> id;
  final Value<int> produtoId;
  final Value<String> origem;
  final Value<double> quantidadeInicial;
  final Value<double> quantidadeDisponivel;
  final Value<double> custoUnitario;
  final Value<double> valorTotal;
  final Value<String?> observacao;
  final Value<DateTime> dataEntrada;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  const LotesEstoqueCompanion({
    this.id = const Value.absent(),
    this.produtoId = const Value.absent(),
    this.origem = const Value.absent(),
    this.quantidadeInicial = const Value.absent(),
    this.quantidadeDisponivel = const Value.absent(),
    this.custoUnitario = const Value.absent(),
    this.valorTotal = const Value.absent(),
    this.observacao = const Value.absent(),
    this.dataEntrada = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  LotesEstoqueCompanion.insert({
    this.id = const Value.absent(),
    required int produtoId,
    required String origem,
    required double quantidadeInicial,
    required double quantidadeDisponivel,
    this.custoUnitario = const Value.absent(),
    this.valorTotal = const Value.absent(),
    this.observacao = const Value.absent(),
    required DateTime dataEntrada,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : produtoId = Value(produtoId),
       origem = Value(origem),
       quantidadeInicial = Value(quantidadeInicial),
       quantidadeDisponivel = Value(quantidadeDisponivel),
       dataEntrada = Value(dataEntrada);
  static Insertable<LotesEstoqueData> custom({
    Expression<int>? id,
    Expression<int>? produtoId,
    Expression<String>? origem,
    Expression<double>? quantidadeInicial,
    Expression<double>? quantidadeDisponivel,
    Expression<double>? custoUnitario,
    Expression<double>? valorTotal,
    Expression<String>? observacao,
    Expression<DateTime>? dataEntrada,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (produtoId != null) 'produto_id': produtoId,
      if (origem != null) 'origem': origem,
      if (quantidadeInicial != null) 'quantidade_inicial': quantidadeInicial,
      if (quantidadeDisponivel != null)
        'quantidade_disponivel': quantidadeDisponivel,
      if (custoUnitario != null) 'custo_unitario': custoUnitario,
      if (valorTotal != null) 'valor_total': valorTotal,
      if (observacao != null) 'observacao': observacao,
      if (dataEntrada != null) 'data_entrada': dataEntrada,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  LotesEstoqueCompanion copyWith({
    Value<int>? id,
    Value<int>? produtoId,
    Value<String>? origem,
    Value<double>? quantidadeInicial,
    Value<double>? quantidadeDisponivel,
    Value<double>? custoUnitario,
    Value<double>? valorTotal,
    Value<String?>? observacao,
    Value<DateTime>? dataEntrada,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
  }) {
    return LotesEstoqueCompanion(
      id: id ?? this.id,
      produtoId: produtoId ?? this.produtoId,
      origem: origem ?? this.origem,
      quantidadeInicial: quantidadeInicial ?? this.quantidadeInicial,
      quantidadeDisponivel: quantidadeDisponivel ?? this.quantidadeDisponivel,
      custoUnitario: custoUnitario ?? this.custoUnitario,
      valorTotal: valorTotal ?? this.valorTotal,
      observacao: observacao ?? this.observacao,
      dataEntrada: dataEntrada ?? this.dataEntrada,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (produtoId.present) {
      map['produto_id'] = Variable<int>(produtoId.value);
    }
    if (origem.present) {
      map['origem'] = Variable<String>(origem.value);
    }
    if (quantidadeInicial.present) {
      map['quantidade_inicial'] = Variable<double>(quantidadeInicial.value);
    }
    if (quantidadeDisponivel.present) {
      map['quantidade_disponivel'] = Variable<double>(
        quantidadeDisponivel.value,
      );
    }
    if (custoUnitario.present) {
      map['custo_unitario'] = Variable<double>(custoUnitario.value);
    }
    if (valorTotal.present) {
      map['valor_total'] = Variable<double>(valorTotal.value);
    }
    if (observacao.present) {
      map['observacao'] = Variable<String>(observacao.value);
    }
    if (dataEntrada.present) {
      map['data_entrada'] = Variable<DateTime>(dataEntrada.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LotesEstoqueCompanion(')
          ..write('id: $id, ')
          ..write('produtoId: $produtoId, ')
          ..write('origem: $origem, ')
          ..write('quantidadeInicial: $quantidadeInicial, ')
          ..write('quantidadeDisponivel: $quantidadeDisponivel, ')
          ..write('custoUnitario: $custoUnitario, ')
          ..write('valorTotal: $valorTotal, ')
          ..write('observacao: $observacao, ')
          ..write('dataEntrada: $dataEntrada, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $AlocacoesLotePedidoTable extends AlocacoesLotePedido
    with TableInfo<$AlocacoesLotePedidoTable, AlocacoesLotePedidoData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlocacoesLotePedidoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _itemPedidoIdMeta = const VerificationMeta(
    'itemPedidoId',
  );
  @override
  late final GeneratedColumn<int> itemPedidoId = GeneratedColumn<int>(
    'item_pedido_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pedidoIdMeta = const VerificationMeta(
    'pedidoId',
  );
  @override
  late final GeneratedColumn<int> pedidoId = GeneratedColumn<int>(
    'pedido_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pedidos (id)',
    ),
  );
  static const VerificationMeta _produtoIdMeta = const VerificationMeta(
    'produtoId',
  );
  @override
  late final GeneratedColumn<int> produtoId = GeneratedColumn<int>(
    'produto_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES produtos (id)',
    ),
  );
  static const VerificationMeta _loteIdMeta = const VerificationMeta('loteId');
  @override
  late final GeneratedColumn<int> loteId = GeneratedColumn<int>(
    'lote_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES lotes_estoque (id)',
    ),
  );
  static const VerificationMeta _quantidadeConsumidaMeta =
      const VerificationMeta('quantidadeConsumida');
  @override
  late final GeneratedColumn<double> quantidadeConsumida =
      GeneratedColumn<double>(
        'quantidade_consumida',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _quantidadeDevolvidaMeta =
      const VerificationMeta('quantidadeDevolvida');
  @override
  late final GeneratedColumn<double> quantidadeDevolvida =
      GeneratedColumn<double>(
        'quantidade_devolvida',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _custoUnitarioSnapshotMeta =
      const VerificationMeta('custoUnitarioSnapshot');
  @override
  late final GeneratedColumn<double> custoUnitarioSnapshot =
      GeneratedColumn<double>(
        'custo_unitario_snapshot',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    itemPedidoId,
    pedidoId,
    produtoId,
    loteId,
    quantidadeConsumida,
    quantidadeDevolvida,
    custoUnitarioSnapshot,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alocacoes_lote_pedido';
  @override
  VerificationContext validateIntegrity(
    Insertable<AlocacoesLotePedidoData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('item_pedido_id')) {
      context.handle(
        _itemPedidoIdMeta,
        itemPedidoId.isAcceptableOrUnknown(
          data['item_pedido_id']!,
          _itemPedidoIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_itemPedidoIdMeta);
    }
    if (data.containsKey('pedido_id')) {
      context.handle(
        _pedidoIdMeta,
        pedidoId.isAcceptableOrUnknown(data['pedido_id']!, _pedidoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pedidoIdMeta);
    }
    if (data.containsKey('produto_id')) {
      context.handle(
        _produtoIdMeta,
        produtoId.isAcceptableOrUnknown(data['produto_id']!, _produtoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_produtoIdMeta);
    }
    if (data.containsKey('lote_id')) {
      context.handle(
        _loteIdMeta,
        loteId.isAcceptableOrUnknown(data['lote_id']!, _loteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_loteIdMeta);
    }
    if (data.containsKey('quantidade_consumida')) {
      context.handle(
        _quantidadeConsumidaMeta,
        quantidadeConsumida.isAcceptableOrUnknown(
          data['quantidade_consumida']!,
          _quantidadeConsumidaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantidadeConsumidaMeta);
    }
    if (data.containsKey('quantidade_devolvida')) {
      context.handle(
        _quantidadeDevolvidaMeta,
        quantidadeDevolvida.isAcceptableOrUnknown(
          data['quantidade_devolvida']!,
          _quantidadeDevolvidaMeta,
        ),
      );
    }
    if (data.containsKey('custo_unitario_snapshot')) {
      context.handle(
        _custoUnitarioSnapshotMeta,
        custoUnitarioSnapshot.isAcceptableOrUnknown(
          data['custo_unitario_snapshot']!,
          _custoUnitarioSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_custoUnitarioSnapshotMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AlocacoesLotePedidoData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlocacoesLotePedidoData(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      itemPedidoId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}item_pedido_id'],
          )!,
      pedidoId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}pedido_id'],
          )!,
      produtoId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}produto_id'],
          )!,
      loteId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}lote_id'],
          )!,
      quantidadeConsumida:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}quantidade_consumida'],
          )!,
      quantidadeDevolvida:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}quantidade_devolvida'],
          )!,
      custoUnitarioSnapshot:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}custo_unitario_snapshot'],
          )!,
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $AlocacoesLotePedidoTable createAlias(String alias) {
    return $AlocacoesLotePedidoTable(attachedDatabase, alias);
  }
}

class AlocacoesLotePedidoData extends DataClass
    implements Insertable<AlocacoesLotePedidoData> {
  final int id;
  final int itemPedidoId;
  final int pedidoId;
  final int produtoId;
  final int loteId;
  final double quantidadeConsumida;
  final double quantidadeDevolvida;
  final double custoUnitarioSnapshot;
  final DateTime createdAt;
  final DateTime? updatedAt;
  const AlocacoesLotePedidoData({
    required this.id,
    required this.itemPedidoId,
    required this.pedidoId,
    required this.produtoId,
    required this.loteId,
    required this.quantidadeConsumida,
    required this.quantidadeDevolvida,
    required this.custoUnitarioSnapshot,
    required this.createdAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['item_pedido_id'] = Variable<int>(itemPedidoId);
    map['pedido_id'] = Variable<int>(pedidoId);
    map['produto_id'] = Variable<int>(produtoId);
    map['lote_id'] = Variable<int>(loteId);
    map['quantidade_consumida'] = Variable<double>(quantidadeConsumida);
    map['quantidade_devolvida'] = Variable<double>(quantidadeDevolvida);
    map['custo_unitario_snapshot'] = Variable<double>(custoUnitarioSnapshot);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  AlocacoesLotePedidoCompanion toCompanion(bool nullToAbsent) {
    return AlocacoesLotePedidoCompanion(
      id: Value(id),
      itemPedidoId: Value(itemPedidoId),
      pedidoId: Value(pedidoId),
      produtoId: Value(produtoId),
      loteId: Value(loteId),
      quantidadeConsumida: Value(quantidadeConsumida),
      quantidadeDevolvida: Value(quantidadeDevolvida),
      custoUnitarioSnapshot: Value(custoUnitarioSnapshot),
      createdAt: Value(createdAt),
      updatedAt:
          updatedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(updatedAt),
    );
  }

  factory AlocacoesLotePedidoData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlocacoesLotePedidoData(
      id: serializer.fromJson<int>(json['id']),
      itemPedidoId: serializer.fromJson<int>(json['itemPedidoId']),
      pedidoId: serializer.fromJson<int>(json['pedidoId']),
      produtoId: serializer.fromJson<int>(json['produtoId']),
      loteId: serializer.fromJson<int>(json['loteId']),
      quantidadeConsumida: serializer.fromJson<double>(
        json['quantidadeConsumida'],
      ),
      quantidadeDevolvida: serializer.fromJson<double>(
        json['quantidadeDevolvida'],
      ),
      custoUnitarioSnapshot: serializer.fromJson<double>(
        json['custoUnitarioSnapshot'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'itemPedidoId': serializer.toJson<int>(itemPedidoId),
      'pedidoId': serializer.toJson<int>(pedidoId),
      'produtoId': serializer.toJson<int>(produtoId),
      'loteId': serializer.toJson<int>(loteId),
      'quantidadeConsumida': serializer.toJson<double>(quantidadeConsumida),
      'quantidadeDevolvida': serializer.toJson<double>(quantidadeDevolvida),
      'custoUnitarioSnapshot': serializer.toJson<double>(custoUnitarioSnapshot),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  AlocacoesLotePedidoData copyWith({
    int? id,
    int? itemPedidoId,
    int? pedidoId,
    int? produtoId,
    int? loteId,
    double? quantidadeConsumida,
    double? quantidadeDevolvida,
    double? custoUnitarioSnapshot,
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => AlocacoesLotePedidoData(
    id: id ?? this.id,
    itemPedidoId: itemPedidoId ?? this.itemPedidoId,
    pedidoId: pedidoId ?? this.pedidoId,
    produtoId: produtoId ?? this.produtoId,
    loteId: loteId ?? this.loteId,
    quantidadeConsumida: quantidadeConsumida ?? this.quantidadeConsumida,
    quantidadeDevolvida: quantidadeDevolvida ?? this.quantidadeDevolvida,
    custoUnitarioSnapshot: custoUnitarioSnapshot ?? this.custoUnitarioSnapshot,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  AlocacoesLotePedidoData copyWithCompanion(AlocacoesLotePedidoCompanion data) {
    return AlocacoesLotePedidoData(
      id: data.id.present ? data.id.value : this.id,
      itemPedidoId:
          data.itemPedidoId.present
              ? data.itemPedidoId.value
              : this.itemPedidoId,
      pedidoId: data.pedidoId.present ? data.pedidoId.value : this.pedidoId,
      produtoId: data.produtoId.present ? data.produtoId.value : this.produtoId,
      loteId: data.loteId.present ? data.loteId.value : this.loteId,
      quantidadeConsumida:
          data.quantidadeConsumida.present
              ? data.quantidadeConsumida.value
              : this.quantidadeConsumida,
      quantidadeDevolvida:
          data.quantidadeDevolvida.present
              ? data.quantidadeDevolvida.value
              : this.quantidadeDevolvida,
      custoUnitarioSnapshot:
          data.custoUnitarioSnapshot.present
              ? data.custoUnitarioSnapshot.value
              : this.custoUnitarioSnapshot,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlocacoesLotePedidoData(')
          ..write('id: $id, ')
          ..write('itemPedidoId: $itemPedidoId, ')
          ..write('pedidoId: $pedidoId, ')
          ..write('produtoId: $produtoId, ')
          ..write('loteId: $loteId, ')
          ..write('quantidadeConsumida: $quantidadeConsumida, ')
          ..write('quantidadeDevolvida: $quantidadeDevolvida, ')
          ..write('custoUnitarioSnapshot: $custoUnitarioSnapshot, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    itemPedidoId,
    pedidoId,
    produtoId,
    loteId,
    quantidadeConsumida,
    quantidadeDevolvida,
    custoUnitarioSnapshot,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlocacoesLotePedidoData &&
          other.id == this.id &&
          other.itemPedidoId == this.itemPedidoId &&
          other.pedidoId == this.pedidoId &&
          other.produtoId == this.produtoId &&
          other.loteId == this.loteId &&
          other.quantidadeConsumida == this.quantidadeConsumida &&
          other.quantidadeDevolvida == this.quantidadeDevolvida &&
          other.custoUnitarioSnapshot == this.custoUnitarioSnapshot &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AlocacoesLotePedidoCompanion
    extends UpdateCompanion<AlocacoesLotePedidoData> {
  final Value<int> id;
  final Value<int> itemPedidoId;
  final Value<int> pedidoId;
  final Value<int> produtoId;
  final Value<int> loteId;
  final Value<double> quantidadeConsumida;
  final Value<double> quantidadeDevolvida;
  final Value<double> custoUnitarioSnapshot;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  const AlocacoesLotePedidoCompanion({
    this.id = const Value.absent(),
    this.itemPedidoId = const Value.absent(),
    this.pedidoId = const Value.absent(),
    this.produtoId = const Value.absent(),
    this.loteId = const Value.absent(),
    this.quantidadeConsumida = const Value.absent(),
    this.quantidadeDevolvida = const Value.absent(),
    this.custoUnitarioSnapshot = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  AlocacoesLotePedidoCompanion.insert({
    this.id = const Value.absent(),
    required int itemPedidoId,
    required int pedidoId,
    required int produtoId,
    required int loteId,
    required double quantidadeConsumida,
    this.quantidadeDevolvida = const Value.absent(),
    required double custoUnitarioSnapshot,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : itemPedidoId = Value(itemPedidoId),
       pedidoId = Value(pedidoId),
       produtoId = Value(produtoId),
       loteId = Value(loteId),
       quantidadeConsumida = Value(quantidadeConsumida),
       custoUnitarioSnapshot = Value(custoUnitarioSnapshot);
  static Insertable<AlocacoesLotePedidoData> custom({
    Expression<int>? id,
    Expression<int>? itemPedidoId,
    Expression<int>? pedidoId,
    Expression<int>? produtoId,
    Expression<int>? loteId,
    Expression<double>? quantidadeConsumida,
    Expression<double>? quantidadeDevolvida,
    Expression<double>? custoUnitarioSnapshot,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemPedidoId != null) 'item_pedido_id': itemPedidoId,
      if (pedidoId != null) 'pedido_id': pedidoId,
      if (produtoId != null) 'produto_id': produtoId,
      if (loteId != null) 'lote_id': loteId,
      if (quantidadeConsumida != null)
        'quantidade_consumida': quantidadeConsumida,
      if (quantidadeDevolvida != null)
        'quantidade_devolvida': quantidadeDevolvida,
      if (custoUnitarioSnapshot != null)
        'custo_unitario_snapshot': custoUnitarioSnapshot,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  AlocacoesLotePedidoCompanion copyWith({
    Value<int>? id,
    Value<int>? itemPedidoId,
    Value<int>? pedidoId,
    Value<int>? produtoId,
    Value<int>? loteId,
    Value<double>? quantidadeConsumida,
    Value<double>? quantidadeDevolvida,
    Value<double>? custoUnitarioSnapshot,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
  }) {
    return AlocacoesLotePedidoCompanion(
      id: id ?? this.id,
      itemPedidoId: itemPedidoId ?? this.itemPedidoId,
      pedidoId: pedidoId ?? this.pedidoId,
      produtoId: produtoId ?? this.produtoId,
      loteId: loteId ?? this.loteId,
      quantidadeConsumida: quantidadeConsumida ?? this.quantidadeConsumida,
      quantidadeDevolvida: quantidadeDevolvida ?? this.quantidadeDevolvida,
      custoUnitarioSnapshot:
          custoUnitarioSnapshot ?? this.custoUnitarioSnapshot,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (itemPedidoId.present) {
      map['item_pedido_id'] = Variable<int>(itemPedidoId.value);
    }
    if (pedidoId.present) {
      map['pedido_id'] = Variable<int>(pedidoId.value);
    }
    if (produtoId.present) {
      map['produto_id'] = Variable<int>(produtoId.value);
    }
    if (loteId.present) {
      map['lote_id'] = Variable<int>(loteId.value);
    }
    if (quantidadeConsumida.present) {
      map['quantidade_consumida'] = Variable<double>(quantidadeConsumida.value);
    }
    if (quantidadeDevolvida.present) {
      map['quantidade_devolvida'] = Variable<double>(quantidadeDevolvida.value);
    }
    if (custoUnitarioSnapshot.present) {
      map['custo_unitario_snapshot'] = Variable<double>(
        custoUnitarioSnapshot.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlocacoesLotePedidoCompanion(')
          ..write('id: $id, ')
          ..write('itemPedidoId: $itemPedidoId, ')
          ..write('pedidoId: $pedidoId, ')
          ..write('produtoId: $produtoId, ')
          ..write('loteId: $loteId, ')
          ..write('quantidadeConsumida: $quantidadeConsumida, ')
          ..write('quantidadeDevolvida: $quantidadeDevolvida, ')
          ..write('custoUnitarioSnapshot: $custoUnitarioSnapshot, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $FechamentosCaixaTable extends FechamentosCaixa
    with TableInfo<$FechamentosCaixaTable, FechamentosCaixaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FechamentosCaixaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _caixaIdMeta = const VerificationMeta(
    'caixaId',
  );
  @override
  late final GeneratedColumn<int> caixaId = GeneratedColumn<int>(
    'caixa_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES caixa (id)',
    ),
  );
  static const VerificationMeta _dataFechamentoMeta = const VerificationMeta(
    'dataFechamento',
  );
  @override
  late final GeneratedColumn<String> dataFechamento = GeneratedColumn<String>(
    'data_fechamento',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _saldoInicialMeta = const VerificationMeta(
    'saldoInicial',
  );
  @override
  late final GeneratedColumn<double> saldoInicial = GeneratedColumn<double>(
    'saldo_inicial',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _saldoFinalMeta = const VerificationMeta(
    'saldoFinal',
  );
  @override
  late final GeneratedColumn<double> saldoFinal = GeneratedColumn<double>(
    'saldo_final',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receitaEcMeta = const VerificationMeta(
    'receitaEc',
  );
  @override
  late final GeneratedColumn<double> receitaEc = GeneratedColumn<double>(
    'receita_ec',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receitaMMeta = const VerificationMeta(
    'receitaM',
  );
  @override
  late final GeneratedColumn<double> receitaM = GeneratedColumn<double>(
    'receita_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receitaTotalMeta = const VerificationMeta(
    'receitaTotal',
  );
  @override
  late final GeneratedColumn<double> receitaTotal = GeneratedColumn<double>(
    'receita_total',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalPedidosMeta = const VerificationMeta(
    'totalPedidos',
  );
  @override
  late final GeneratedColumn<int> totalPedidos = GeneratedColumn<int>(
    'total_pedidos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resumoMeta = const VerificationMeta('resumo');
  @override
  late final GeneratedColumn<String> resumo = GeneratedColumn<String>(
    'resumo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    caixaId,
    dataFechamento,
    saldoInicial,
    saldoFinal,
    receitaEc,
    receitaM,
    receitaTotal,
    totalPedidos,
    resumo,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fechamentos_caixa';
  @override
  VerificationContext validateIntegrity(
    Insertable<FechamentosCaixaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('caixa_id')) {
      context.handle(
        _caixaIdMeta,
        caixaId.isAcceptableOrUnknown(data['caixa_id']!, _caixaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_caixaIdMeta);
    }
    if (data.containsKey('data_fechamento')) {
      context.handle(
        _dataFechamentoMeta,
        dataFechamento.isAcceptableOrUnknown(
          data['data_fechamento']!,
          _dataFechamentoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dataFechamentoMeta);
    }
    if (data.containsKey('saldo_inicial')) {
      context.handle(
        _saldoInicialMeta,
        saldoInicial.isAcceptableOrUnknown(
          data['saldo_inicial']!,
          _saldoInicialMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_saldoInicialMeta);
    }
    if (data.containsKey('saldo_final')) {
      context.handle(
        _saldoFinalMeta,
        saldoFinal.isAcceptableOrUnknown(data['saldo_final']!, _saldoFinalMeta),
      );
    } else if (isInserting) {
      context.missing(_saldoFinalMeta);
    }
    if (data.containsKey('receita_ec')) {
      context.handle(
        _receitaEcMeta,
        receitaEc.isAcceptableOrUnknown(data['receita_ec']!, _receitaEcMeta),
      );
    } else if (isInserting) {
      context.missing(_receitaEcMeta);
    }
    if (data.containsKey('receita_m')) {
      context.handle(
        _receitaMMeta,
        receitaM.isAcceptableOrUnknown(data['receita_m']!, _receitaMMeta),
      );
    } else if (isInserting) {
      context.missing(_receitaMMeta);
    }
    if (data.containsKey('receita_total')) {
      context.handle(
        _receitaTotalMeta,
        receitaTotal.isAcceptableOrUnknown(
          data['receita_total']!,
          _receitaTotalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_receitaTotalMeta);
    }
    if (data.containsKey('total_pedidos')) {
      context.handle(
        _totalPedidosMeta,
        totalPedidos.isAcceptableOrUnknown(
          data['total_pedidos']!,
          _totalPedidosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalPedidosMeta);
    }
    if (data.containsKey('resumo')) {
      context.handle(
        _resumoMeta,
        resumo.isAcceptableOrUnknown(data['resumo']!, _resumoMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FechamentosCaixaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FechamentosCaixaData(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      caixaId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}caixa_id'],
          )!,
      dataFechamento:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}data_fechamento'],
          )!,
      saldoInicial:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}saldo_inicial'],
          )!,
      saldoFinal:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}saldo_final'],
          )!,
      receitaEc:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}receita_ec'],
          )!,
      receitaM:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}receita_m'],
          )!,
      receitaTotal:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}receita_total'],
          )!,
      totalPedidos:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}total_pedidos'],
          )!,
      resumo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resumo'],
      ),
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
    );
  }

  @override
  $FechamentosCaixaTable createAlias(String alias) {
    return $FechamentosCaixaTable(attachedDatabase, alias);
  }
}

class FechamentosCaixaData extends DataClass
    implements Insertable<FechamentosCaixaData> {
  final int id;
  final int caixaId;
  final String dataFechamento;
  final double saldoInicial;
  final double saldoFinal;
  final double receitaEc;
  final double receitaM;
  final double receitaTotal;
  final int totalPedidos;
  final String? resumo;
  final DateTime createdAt;
  const FechamentosCaixaData({
    required this.id,
    required this.caixaId,
    required this.dataFechamento,
    required this.saldoInicial,
    required this.saldoFinal,
    required this.receitaEc,
    required this.receitaM,
    required this.receitaTotal,
    required this.totalPedidos,
    this.resumo,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['caixa_id'] = Variable<int>(caixaId);
    map['data_fechamento'] = Variable<String>(dataFechamento);
    map['saldo_inicial'] = Variable<double>(saldoInicial);
    map['saldo_final'] = Variable<double>(saldoFinal);
    map['receita_ec'] = Variable<double>(receitaEc);
    map['receita_m'] = Variable<double>(receitaM);
    map['receita_total'] = Variable<double>(receitaTotal);
    map['total_pedidos'] = Variable<int>(totalPedidos);
    if (!nullToAbsent || resumo != null) {
      map['resumo'] = Variable<String>(resumo);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  FechamentosCaixaCompanion toCompanion(bool nullToAbsent) {
    return FechamentosCaixaCompanion(
      id: Value(id),
      caixaId: Value(caixaId),
      dataFechamento: Value(dataFechamento),
      saldoInicial: Value(saldoInicial),
      saldoFinal: Value(saldoFinal),
      receitaEc: Value(receitaEc),
      receitaM: Value(receitaM),
      receitaTotal: Value(receitaTotal),
      totalPedidos: Value(totalPedidos),
      resumo:
          resumo == null && nullToAbsent ? const Value.absent() : Value(resumo),
      createdAt: Value(createdAt),
    );
  }

  factory FechamentosCaixaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FechamentosCaixaData(
      id: serializer.fromJson<int>(json['id']),
      caixaId: serializer.fromJson<int>(json['caixaId']),
      dataFechamento: serializer.fromJson<String>(json['dataFechamento']),
      saldoInicial: serializer.fromJson<double>(json['saldoInicial']),
      saldoFinal: serializer.fromJson<double>(json['saldoFinal']),
      receitaEc: serializer.fromJson<double>(json['receitaEc']),
      receitaM: serializer.fromJson<double>(json['receitaM']),
      receitaTotal: serializer.fromJson<double>(json['receitaTotal']),
      totalPedidos: serializer.fromJson<int>(json['totalPedidos']),
      resumo: serializer.fromJson<String?>(json['resumo']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'caixaId': serializer.toJson<int>(caixaId),
      'dataFechamento': serializer.toJson<String>(dataFechamento),
      'saldoInicial': serializer.toJson<double>(saldoInicial),
      'saldoFinal': serializer.toJson<double>(saldoFinal),
      'receitaEc': serializer.toJson<double>(receitaEc),
      'receitaM': serializer.toJson<double>(receitaM),
      'receitaTotal': serializer.toJson<double>(receitaTotal),
      'totalPedidos': serializer.toJson<int>(totalPedidos),
      'resumo': serializer.toJson<String?>(resumo),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  FechamentosCaixaData copyWith({
    int? id,
    int? caixaId,
    String? dataFechamento,
    double? saldoInicial,
    double? saldoFinal,
    double? receitaEc,
    double? receitaM,
    double? receitaTotal,
    int? totalPedidos,
    Value<String?> resumo = const Value.absent(),
    DateTime? createdAt,
  }) => FechamentosCaixaData(
    id: id ?? this.id,
    caixaId: caixaId ?? this.caixaId,
    dataFechamento: dataFechamento ?? this.dataFechamento,
    saldoInicial: saldoInicial ?? this.saldoInicial,
    saldoFinal: saldoFinal ?? this.saldoFinal,
    receitaEc: receitaEc ?? this.receitaEc,
    receitaM: receitaM ?? this.receitaM,
    receitaTotal: receitaTotal ?? this.receitaTotal,
    totalPedidos: totalPedidos ?? this.totalPedidos,
    resumo: resumo.present ? resumo.value : this.resumo,
    createdAt: createdAt ?? this.createdAt,
  );
  FechamentosCaixaData copyWithCompanion(FechamentosCaixaCompanion data) {
    return FechamentosCaixaData(
      id: data.id.present ? data.id.value : this.id,
      caixaId: data.caixaId.present ? data.caixaId.value : this.caixaId,
      dataFechamento:
          data.dataFechamento.present
              ? data.dataFechamento.value
              : this.dataFechamento,
      saldoInicial:
          data.saldoInicial.present
              ? data.saldoInicial.value
              : this.saldoInicial,
      saldoFinal:
          data.saldoFinal.present ? data.saldoFinal.value : this.saldoFinal,
      receitaEc: data.receitaEc.present ? data.receitaEc.value : this.receitaEc,
      receitaM: data.receitaM.present ? data.receitaM.value : this.receitaM,
      receitaTotal:
          data.receitaTotal.present
              ? data.receitaTotal.value
              : this.receitaTotal,
      totalPedidos:
          data.totalPedidos.present
              ? data.totalPedidos.value
              : this.totalPedidos,
      resumo: data.resumo.present ? data.resumo.value : this.resumo,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FechamentosCaixaData(')
          ..write('id: $id, ')
          ..write('caixaId: $caixaId, ')
          ..write('dataFechamento: $dataFechamento, ')
          ..write('saldoInicial: $saldoInicial, ')
          ..write('saldoFinal: $saldoFinal, ')
          ..write('receitaEc: $receitaEc, ')
          ..write('receitaM: $receitaM, ')
          ..write('receitaTotal: $receitaTotal, ')
          ..write('totalPedidos: $totalPedidos, ')
          ..write('resumo: $resumo, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    caixaId,
    dataFechamento,
    saldoInicial,
    saldoFinal,
    receitaEc,
    receitaM,
    receitaTotal,
    totalPedidos,
    resumo,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FechamentosCaixaData &&
          other.id == this.id &&
          other.caixaId == this.caixaId &&
          other.dataFechamento == this.dataFechamento &&
          other.saldoInicial == this.saldoInicial &&
          other.saldoFinal == this.saldoFinal &&
          other.receitaEc == this.receitaEc &&
          other.receitaM == this.receitaM &&
          other.receitaTotal == this.receitaTotal &&
          other.totalPedidos == this.totalPedidos &&
          other.resumo == this.resumo &&
          other.createdAt == this.createdAt);
}

class FechamentosCaixaCompanion extends UpdateCompanion<FechamentosCaixaData> {
  final Value<int> id;
  final Value<int> caixaId;
  final Value<String> dataFechamento;
  final Value<double> saldoInicial;
  final Value<double> saldoFinal;
  final Value<double> receitaEc;
  final Value<double> receitaM;
  final Value<double> receitaTotal;
  final Value<int> totalPedidos;
  final Value<String?> resumo;
  final Value<DateTime> createdAt;
  const FechamentosCaixaCompanion({
    this.id = const Value.absent(),
    this.caixaId = const Value.absent(),
    this.dataFechamento = const Value.absent(),
    this.saldoInicial = const Value.absent(),
    this.saldoFinal = const Value.absent(),
    this.receitaEc = const Value.absent(),
    this.receitaM = const Value.absent(),
    this.receitaTotal = const Value.absent(),
    this.totalPedidos = const Value.absent(),
    this.resumo = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  FechamentosCaixaCompanion.insert({
    this.id = const Value.absent(),
    required int caixaId,
    required String dataFechamento,
    required double saldoInicial,
    required double saldoFinal,
    required double receitaEc,
    required double receitaM,
    required double receitaTotal,
    required int totalPedidos,
    this.resumo = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : caixaId = Value(caixaId),
       dataFechamento = Value(dataFechamento),
       saldoInicial = Value(saldoInicial),
       saldoFinal = Value(saldoFinal),
       receitaEc = Value(receitaEc),
       receitaM = Value(receitaM),
       receitaTotal = Value(receitaTotal),
       totalPedidos = Value(totalPedidos);
  static Insertable<FechamentosCaixaData> custom({
    Expression<int>? id,
    Expression<int>? caixaId,
    Expression<String>? dataFechamento,
    Expression<double>? saldoInicial,
    Expression<double>? saldoFinal,
    Expression<double>? receitaEc,
    Expression<double>? receitaM,
    Expression<double>? receitaTotal,
    Expression<int>? totalPedidos,
    Expression<String>? resumo,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (caixaId != null) 'caixa_id': caixaId,
      if (dataFechamento != null) 'data_fechamento': dataFechamento,
      if (saldoInicial != null) 'saldo_inicial': saldoInicial,
      if (saldoFinal != null) 'saldo_final': saldoFinal,
      if (receitaEc != null) 'receita_ec': receitaEc,
      if (receitaM != null) 'receita_m': receitaM,
      if (receitaTotal != null) 'receita_total': receitaTotal,
      if (totalPedidos != null) 'total_pedidos': totalPedidos,
      if (resumo != null) 'resumo': resumo,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  FechamentosCaixaCompanion copyWith({
    Value<int>? id,
    Value<int>? caixaId,
    Value<String>? dataFechamento,
    Value<double>? saldoInicial,
    Value<double>? saldoFinal,
    Value<double>? receitaEc,
    Value<double>? receitaM,
    Value<double>? receitaTotal,
    Value<int>? totalPedidos,
    Value<String?>? resumo,
    Value<DateTime>? createdAt,
  }) {
    return FechamentosCaixaCompanion(
      id: id ?? this.id,
      caixaId: caixaId ?? this.caixaId,
      dataFechamento: dataFechamento ?? this.dataFechamento,
      saldoInicial: saldoInicial ?? this.saldoInicial,
      saldoFinal: saldoFinal ?? this.saldoFinal,
      receitaEc: receitaEc ?? this.receitaEc,
      receitaM: receitaM ?? this.receitaM,
      receitaTotal: receitaTotal ?? this.receitaTotal,
      totalPedidos: totalPedidos ?? this.totalPedidos,
      resumo: resumo ?? this.resumo,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (caixaId.present) {
      map['caixa_id'] = Variable<int>(caixaId.value);
    }
    if (dataFechamento.present) {
      map['data_fechamento'] = Variable<String>(dataFechamento.value);
    }
    if (saldoInicial.present) {
      map['saldo_inicial'] = Variable<double>(saldoInicial.value);
    }
    if (saldoFinal.present) {
      map['saldo_final'] = Variable<double>(saldoFinal.value);
    }
    if (receitaEc.present) {
      map['receita_ec'] = Variable<double>(receitaEc.value);
    }
    if (receitaM.present) {
      map['receita_m'] = Variable<double>(receitaM.value);
    }
    if (receitaTotal.present) {
      map['receita_total'] = Variable<double>(receitaTotal.value);
    }
    if (totalPedidos.present) {
      map['total_pedidos'] = Variable<int>(totalPedidos.value);
    }
    if (resumo.present) {
      map['resumo'] = Variable<String>(resumo.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FechamentosCaixaCompanion(')
          ..write('id: $id, ')
          ..write('caixaId: $caixaId, ')
          ..write('dataFechamento: $dataFechamento, ')
          ..write('saldoInicial: $saldoInicial, ')
          ..write('saldoFinal: $saldoFinal, ')
          ..write('receitaEc: $receitaEc, ')
          ..write('receitaM: $receitaM, ')
          ..write('receitaTotal: $receitaTotal, ')
          ..write('totalPedidos: $totalPedidos, ')
          ..write('resumo: $resumo, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $RelatoriosTable extends Relatorios
    with TableInfo<$RelatoriosTable, Relatorio> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RelatoriosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dataInicioMeta = const VerificationMeta(
    'dataInicio',
  );
  @override
  late final GeneratedColumn<String> dataInicio = GeneratedColumn<String>(
    'data_inicio',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dataFimMeta = const VerificationMeta(
    'dataFim',
  );
  @override
  late final GeneratedColumn<String> dataFim = GeneratedColumn<String>(
    'data_fim',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filtroEcMMeta = const VerificationMeta(
    'filtroEcM',
  );
  @override
  late final GeneratedColumn<String> filtroEcM = GeneratedColumn<String>(
    'filtro_ec_m',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _receitaTotalMeta = const VerificationMeta(
    'receitaTotal',
  );
  @override
  late final GeneratedColumn<double> receitaTotal = GeneratedColumn<double>(
    'receita_total',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalPedidosMeta = const VerificationMeta(
    'totalPedidos',
  );
  @override
  late final GeneratedColumn<int> totalPedidos = GeneratedColumn<int>(
    'total_pedidos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _produtosVendidosMeta = const VerificationMeta(
    'produtosVendidos',
  );
  @override
  late final GeneratedColumn<int> produtosVendidos = GeneratedColumn<int>(
    'produtos_vendidos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _ticketMedioMeta = const VerificationMeta(
    'ticketMedio',
  );
  @override
  late final GeneratedColumn<double> ticketMedio = GeneratedColumn<double>(
    'ticket_medio',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lucroEstimadoMeta = const VerificationMeta(
    'lucroEstimado',
  );
  @override
  late final GeneratedColumn<double> lucroEstimado = GeneratedColumn<double>(
    'lucro_estimado',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dadosJsonMeta = const VerificationMeta(
    'dadosJson',
  );
  @override
  late final GeneratedColumn<String> dadosJson = GeneratedColumn<String>(
    'dados_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tipo,
    dataInicio,
    dataFim,
    filtroEcM,
    receitaTotal,
    totalPedidos,
    produtosVendidos,
    ticketMedio,
    lucroEstimado,
    dadosJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'relatorios';
  @override
  VerificationContext validateIntegrity(
    Insertable<Relatorio> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('data_inicio')) {
      context.handle(
        _dataInicioMeta,
        dataInicio.isAcceptableOrUnknown(data['data_inicio']!, _dataInicioMeta),
      );
    } else if (isInserting) {
      context.missing(_dataInicioMeta);
    }
    if (data.containsKey('data_fim')) {
      context.handle(
        _dataFimMeta,
        dataFim.isAcceptableOrUnknown(data['data_fim']!, _dataFimMeta),
      );
    } else if (isInserting) {
      context.missing(_dataFimMeta);
    }
    if (data.containsKey('filtro_ec_m')) {
      context.handle(
        _filtroEcMMeta,
        filtroEcM.isAcceptableOrUnknown(data['filtro_ec_m']!, _filtroEcMMeta),
      );
    }
    if (data.containsKey('receita_total')) {
      context.handle(
        _receitaTotalMeta,
        receitaTotal.isAcceptableOrUnknown(
          data['receita_total']!,
          _receitaTotalMeta,
        ),
      );
    }
    if (data.containsKey('total_pedidos')) {
      context.handle(
        _totalPedidosMeta,
        totalPedidos.isAcceptableOrUnknown(
          data['total_pedidos']!,
          _totalPedidosMeta,
        ),
      );
    }
    if (data.containsKey('produtos_vendidos')) {
      context.handle(
        _produtosVendidosMeta,
        produtosVendidos.isAcceptableOrUnknown(
          data['produtos_vendidos']!,
          _produtosVendidosMeta,
        ),
      );
    }
    if (data.containsKey('ticket_medio')) {
      context.handle(
        _ticketMedioMeta,
        ticketMedio.isAcceptableOrUnknown(
          data['ticket_medio']!,
          _ticketMedioMeta,
        ),
      );
    }
    if (data.containsKey('lucro_estimado')) {
      context.handle(
        _lucroEstimadoMeta,
        lucroEstimado.isAcceptableOrUnknown(
          data['lucro_estimado']!,
          _lucroEstimadoMeta,
        ),
      );
    }
    if (data.containsKey('dados_json')) {
      context.handle(
        _dadosJsonMeta,
        dadosJson.isAcceptableOrUnknown(data['dados_json']!, _dadosJsonMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Relatorio map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Relatorio(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      tipo:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}tipo'],
          )!,
      dataInicio:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}data_inicio'],
          )!,
      dataFim:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}data_fim'],
          )!,
      filtroEcM: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}filtro_ec_m'],
      ),
      receitaTotal:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}receita_total'],
          )!,
      totalPedidos:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}total_pedidos'],
          )!,
      produtosVendidos:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}produtos_vendidos'],
          )!,
      ticketMedio:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}ticket_medio'],
          )!,
      lucroEstimado:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}lucro_estimado'],
          )!,
      dadosJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dados_json'],
      ),
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
    );
  }

  @override
  $RelatoriosTable createAlias(String alias) {
    return $RelatoriosTable(attachedDatabase, alias);
  }
}

class Relatorio extends DataClass implements Insertable<Relatorio> {
  final int id;
  final String tipo;
  final String dataInicio;
  final String dataFim;
  final String? filtroEcM;
  final double receitaTotal;
  final int totalPedidos;
  final int produtosVendidos;
  final double ticketMedio;
  final double lucroEstimado;
  final String? dadosJson;
  final DateTime createdAt;
  const Relatorio({
    required this.id,
    required this.tipo,
    required this.dataInicio,
    required this.dataFim,
    this.filtroEcM,
    required this.receitaTotal,
    required this.totalPedidos,
    required this.produtosVendidos,
    required this.ticketMedio,
    required this.lucroEstimado,
    this.dadosJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['tipo'] = Variable<String>(tipo);
    map['data_inicio'] = Variable<String>(dataInicio);
    map['data_fim'] = Variable<String>(dataFim);
    if (!nullToAbsent || filtroEcM != null) {
      map['filtro_ec_m'] = Variable<String>(filtroEcM);
    }
    map['receita_total'] = Variable<double>(receitaTotal);
    map['total_pedidos'] = Variable<int>(totalPedidos);
    map['produtos_vendidos'] = Variable<int>(produtosVendidos);
    map['ticket_medio'] = Variable<double>(ticketMedio);
    map['lucro_estimado'] = Variable<double>(lucroEstimado);
    if (!nullToAbsent || dadosJson != null) {
      map['dados_json'] = Variable<String>(dadosJson);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  RelatoriosCompanion toCompanion(bool nullToAbsent) {
    return RelatoriosCompanion(
      id: Value(id),
      tipo: Value(tipo),
      dataInicio: Value(dataInicio),
      dataFim: Value(dataFim),
      filtroEcM:
          filtroEcM == null && nullToAbsent
              ? const Value.absent()
              : Value(filtroEcM),
      receitaTotal: Value(receitaTotal),
      totalPedidos: Value(totalPedidos),
      produtosVendidos: Value(produtosVendidos),
      ticketMedio: Value(ticketMedio),
      lucroEstimado: Value(lucroEstimado),
      dadosJson:
          dadosJson == null && nullToAbsent
              ? const Value.absent()
              : Value(dadosJson),
      createdAt: Value(createdAt),
    );
  }

  factory Relatorio.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Relatorio(
      id: serializer.fromJson<int>(json['id']),
      tipo: serializer.fromJson<String>(json['tipo']),
      dataInicio: serializer.fromJson<String>(json['dataInicio']),
      dataFim: serializer.fromJson<String>(json['dataFim']),
      filtroEcM: serializer.fromJson<String?>(json['filtroEcM']),
      receitaTotal: serializer.fromJson<double>(json['receitaTotal']),
      totalPedidos: serializer.fromJson<int>(json['totalPedidos']),
      produtosVendidos: serializer.fromJson<int>(json['produtosVendidos']),
      ticketMedio: serializer.fromJson<double>(json['ticketMedio']),
      lucroEstimado: serializer.fromJson<double>(json['lucroEstimado']),
      dadosJson: serializer.fromJson<String?>(json['dadosJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tipo': serializer.toJson<String>(tipo),
      'dataInicio': serializer.toJson<String>(dataInicio),
      'dataFim': serializer.toJson<String>(dataFim),
      'filtroEcM': serializer.toJson<String?>(filtroEcM),
      'receitaTotal': serializer.toJson<double>(receitaTotal),
      'totalPedidos': serializer.toJson<int>(totalPedidos),
      'produtosVendidos': serializer.toJson<int>(produtosVendidos),
      'ticketMedio': serializer.toJson<double>(ticketMedio),
      'lucroEstimado': serializer.toJson<double>(lucroEstimado),
      'dadosJson': serializer.toJson<String?>(dadosJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Relatorio copyWith({
    int? id,
    String? tipo,
    String? dataInicio,
    String? dataFim,
    Value<String?> filtroEcM = const Value.absent(),
    double? receitaTotal,
    int? totalPedidos,
    int? produtosVendidos,
    double? ticketMedio,
    double? lucroEstimado,
    Value<String?> dadosJson = const Value.absent(),
    DateTime? createdAt,
  }) => Relatorio(
    id: id ?? this.id,
    tipo: tipo ?? this.tipo,
    dataInicio: dataInicio ?? this.dataInicio,
    dataFim: dataFim ?? this.dataFim,
    filtroEcM: filtroEcM.present ? filtroEcM.value : this.filtroEcM,
    receitaTotal: receitaTotal ?? this.receitaTotal,
    totalPedidos: totalPedidos ?? this.totalPedidos,
    produtosVendidos: produtosVendidos ?? this.produtosVendidos,
    ticketMedio: ticketMedio ?? this.ticketMedio,
    lucroEstimado: lucroEstimado ?? this.lucroEstimado,
    dadosJson: dadosJson.present ? dadosJson.value : this.dadosJson,
    createdAt: createdAt ?? this.createdAt,
  );
  Relatorio copyWithCompanion(RelatoriosCompanion data) {
    return Relatorio(
      id: data.id.present ? data.id.value : this.id,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      dataInicio:
          data.dataInicio.present ? data.dataInicio.value : this.dataInicio,
      dataFim: data.dataFim.present ? data.dataFim.value : this.dataFim,
      filtroEcM: data.filtroEcM.present ? data.filtroEcM.value : this.filtroEcM,
      receitaTotal:
          data.receitaTotal.present
              ? data.receitaTotal.value
              : this.receitaTotal,
      totalPedidos:
          data.totalPedidos.present
              ? data.totalPedidos.value
              : this.totalPedidos,
      produtosVendidos:
          data.produtosVendidos.present
              ? data.produtosVendidos.value
              : this.produtosVendidos,
      ticketMedio:
          data.ticketMedio.present ? data.ticketMedio.value : this.ticketMedio,
      lucroEstimado:
          data.lucroEstimado.present
              ? data.lucroEstimado.value
              : this.lucroEstimado,
      dadosJson: data.dadosJson.present ? data.dadosJson.value : this.dadosJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Relatorio(')
          ..write('id: $id, ')
          ..write('tipo: $tipo, ')
          ..write('dataInicio: $dataInicio, ')
          ..write('dataFim: $dataFim, ')
          ..write('filtroEcM: $filtroEcM, ')
          ..write('receitaTotal: $receitaTotal, ')
          ..write('totalPedidos: $totalPedidos, ')
          ..write('produtosVendidos: $produtosVendidos, ')
          ..write('ticketMedio: $ticketMedio, ')
          ..write('lucroEstimado: $lucroEstimado, ')
          ..write('dadosJson: $dadosJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tipo,
    dataInicio,
    dataFim,
    filtroEcM,
    receitaTotal,
    totalPedidos,
    produtosVendidos,
    ticketMedio,
    lucroEstimado,
    dadosJson,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Relatorio &&
          other.id == this.id &&
          other.tipo == this.tipo &&
          other.dataInicio == this.dataInicio &&
          other.dataFim == this.dataFim &&
          other.filtroEcM == this.filtroEcM &&
          other.receitaTotal == this.receitaTotal &&
          other.totalPedidos == this.totalPedidos &&
          other.produtosVendidos == this.produtosVendidos &&
          other.ticketMedio == this.ticketMedio &&
          other.lucroEstimado == this.lucroEstimado &&
          other.dadosJson == this.dadosJson &&
          other.createdAt == this.createdAt);
}

class RelatoriosCompanion extends UpdateCompanion<Relatorio> {
  final Value<int> id;
  final Value<String> tipo;
  final Value<String> dataInicio;
  final Value<String> dataFim;
  final Value<String?> filtroEcM;
  final Value<double> receitaTotal;
  final Value<int> totalPedidos;
  final Value<int> produtosVendidos;
  final Value<double> ticketMedio;
  final Value<double> lucroEstimado;
  final Value<String?> dadosJson;
  final Value<DateTime> createdAt;
  const RelatoriosCompanion({
    this.id = const Value.absent(),
    this.tipo = const Value.absent(),
    this.dataInicio = const Value.absent(),
    this.dataFim = const Value.absent(),
    this.filtroEcM = const Value.absent(),
    this.receitaTotal = const Value.absent(),
    this.totalPedidos = const Value.absent(),
    this.produtosVendidos = const Value.absent(),
    this.ticketMedio = const Value.absent(),
    this.lucroEstimado = const Value.absent(),
    this.dadosJson = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  RelatoriosCompanion.insert({
    this.id = const Value.absent(),
    required String tipo,
    required String dataInicio,
    required String dataFim,
    this.filtroEcM = const Value.absent(),
    this.receitaTotal = const Value.absent(),
    this.totalPedidos = const Value.absent(),
    this.produtosVendidos = const Value.absent(),
    this.ticketMedio = const Value.absent(),
    this.lucroEstimado = const Value.absent(),
    this.dadosJson = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : tipo = Value(tipo),
       dataInicio = Value(dataInicio),
       dataFim = Value(dataFim);
  static Insertable<Relatorio> custom({
    Expression<int>? id,
    Expression<String>? tipo,
    Expression<String>? dataInicio,
    Expression<String>? dataFim,
    Expression<String>? filtroEcM,
    Expression<double>? receitaTotal,
    Expression<int>? totalPedidos,
    Expression<int>? produtosVendidos,
    Expression<double>? ticketMedio,
    Expression<double>? lucroEstimado,
    Expression<String>? dadosJson,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tipo != null) 'tipo': tipo,
      if (dataInicio != null) 'data_inicio': dataInicio,
      if (dataFim != null) 'data_fim': dataFim,
      if (filtroEcM != null) 'filtro_ec_m': filtroEcM,
      if (receitaTotal != null) 'receita_total': receitaTotal,
      if (totalPedidos != null) 'total_pedidos': totalPedidos,
      if (produtosVendidos != null) 'produtos_vendidos': produtosVendidos,
      if (ticketMedio != null) 'ticket_medio': ticketMedio,
      if (lucroEstimado != null) 'lucro_estimado': lucroEstimado,
      if (dadosJson != null) 'dados_json': dadosJson,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  RelatoriosCompanion copyWith({
    Value<int>? id,
    Value<String>? tipo,
    Value<String>? dataInicio,
    Value<String>? dataFim,
    Value<String?>? filtroEcM,
    Value<double>? receitaTotal,
    Value<int>? totalPedidos,
    Value<int>? produtosVendidos,
    Value<double>? ticketMedio,
    Value<double>? lucroEstimado,
    Value<String?>? dadosJson,
    Value<DateTime>? createdAt,
  }) {
    return RelatoriosCompanion(
      id: id ?? this.id,
      tipo: tipo ?? this.tipo,
      dataInicio: dataInicio ?? this.dataInicio,
      dataFim: dataFim ?? this.dataFim,
      filtroEcM: filtroEcM ?? this.filtroEcM,
      receitaTotal: receitaTotal ?? this.receitaTotal,
      totalPedidos: totalPedidos ?? this.totalPedidos,
      produtosVendidos: produtosVendidos ?? this.produtosVendidos,
      ticketMedio: ticketMedio ?? this.ticketMedio,
      lucroEstimado: lucroEstimado ?? this.lucroEstimado,
      dadosJson: dadosJson ?? this.dadosJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (dataInicio.present) {
      map['data_inicio'] = Variable<String>(dataInicio.value);
    }
    if (dataFim.present) {
      map['data_fim'] = Variable<String>(dataFim.value);
    }
    if (filtroEcM.present) {
      map['filtro_ec_m'] = Variable<String>(filtroEcM.value);
    }
    if (receitaTotal.present) {
      map['receita_total'] = Variable<double>(receitaTotal.value);
    }
    if (totalPedidos.present) {
      map['total_pedidos'] = Variable<int>(totalPedidos.value);
    }
    if (produtosVendidos.present) {
      map['produtos_vendidos'] = Variable<int>(produtosVendidos.value);
    }
    if (ticketMedio.present) {
      map['ticket_medio'] = Variable<double>(ticketMedio.value);
    }
    if (lucroEstimado.present) {
      map['lucro_estimado'] = Variable<double>(lucroEstimado.value);
    }
    if (dadosJson.present) {
      map['dados_json'] = Variable<String>(dadosJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RelatoriosCompanion(')
          ..write('id: $id, ')
          ..write('tipo: $tipo, ')
          ..write('dataInicio: $dataInicio, ')
          ..write('dataFim: $dataFim, ')
          ..write('filtroEcM: $filtroEcM, ')
          ..write('receitaTotal: $receitaTotal, ')
          ..write('totalPedidos: $totalPedidos, ')
          ..write('produtosVendidos: $produtosVendidos, ')
          ..write('ticketMedio: $ticketMedio, ')
          ..write('lucroEstimado: $lucroEstimado, ')
          ..write('dadosJson: $dadosJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ConfiguracoesTable extends Configuracoes
    with TableInfo<$ConfiguracoesTable, Configuracoe> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConfiguracoesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _chaveMeta = const VerificationMeta('chave');
  @override
  late final GeneratedColumn<String> chave = GeneratedColumn<String>(
    'chave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<String> valor = GeneratedColumn<String>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    chave,
    valor,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'configuracoes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Configuracoe> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('chave')) {
      context.handle(
        _chaveMeta,
        chave.isAcceptableOrUnknown(data['chave']!, _chaveMeta),
      );
    } else if (isInserting) {
      context.missing(_chaveMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Configuracoe map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Configuracoe(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      chave:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}chave'],
          )!,
      valor:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}valor'],
          )!,
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $ConfiguracoesTable createAlias(String alias) {
    return $ConfiguracoesTable(attachedDatabase, alias);
  }
}

class Configuracoe extends DataClass implements Insertable<Configuracoe> {
  final int id;
  final String chave;
  final String valor;
  final DateTime createdAt;
  final DateTime? updatedAt;
  const Configuracoe({
    required this.id,
    required this.chave,
    required this.valor,
    required this.createdAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['chave'] = Variable<String>(chave);
    map['valor'] = Variable<String>(valor);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  ConfiguracoesCompanion toCompanion(bool nullToAbsent) {
    return ConfiguracoesCompanion(
      id: Value(id),
      chave: Value(chave),
      valor: Value(valor),
      createdAt: Value(createdAt),
      updatedAt:
          updatedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(updatedAt),
    );
  }

  factory Configuracoe.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Configuracoe(
      id: serializer.fromJson<int>(json['id']),
      chave: serializer.fromJson<String>(json['chave']),
      valor: serializer.fromJson<String>(json['valor']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'chave': serializer.toJson<String>(chave),
      'valor': serializer.toJson<String>(valor),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  Configuracoe copyWith({
    int? id,
    String? chave,
    String? valor,
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => Configuracoe(
    id: id ?? this.id,
    chave: chave ?? this.chave,
    valor: valor ?? this.valor,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  Configuracoe copyWithCompanion(ConfiguracoesCompanion data) {
    return Configuracoe(
      id: data.id.present ? data.id.value : this.id,
      chave: data.chave.present ? data.chave.value : this.chave,
      valor: data.valor.present ? data.valor.value : this.valor,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Configuracoe(')
          ..write('id: $id, ')
          ..write('chave: $chave, ')
          ..write('valor: $valor, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, chave, valor, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Configuracoe &&
          other.id == this.id &&
          other.chave == this.chave &&
          other.valor == this.valor &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ConfiguracoesCompanion extends UpdateCompanion<Configuracoe> {
  final Value<int> id;
  final Value<String> chave;
  final Value<String> valor;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  const ConfiguracoesCompanion({
    this.id = const Value.absent(),
    this.chave = const Value.absent(),
    this.valor = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ConfiguracoesCompanion.insert({
    this.id = const Value.absent(),
    required String chave,
    required String valor,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : chave = Value(chave),
       valor = Value(valor);
  static Insertable<Configuracoe> custom({
    Expression<int>? id,
    Expression<String>? chave,
    Expression<String>? valor,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (chave != null) 'chave': chave,
      if (valor != null) 'valor': valor,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ConfiguracoesCompanion copyWith({
    Value<int>? id,
    Value<String>? chave,
    Value<String>? valor,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
  }) {
    return ConfiguracoesCompanion(
      id: id ?? this.id,
      chave: chave ?? this.chave,
      valor: valor ?? this.valor,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (chave.present) {
      map['chave'] = Variable<String>(chave.value);
    }
    if (valor.present) {
      map['valor'] = Variable<String>(valor.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConfiguracoesCompanion(')
          ..write('id: $id, ')
          ..write('chave: $chave, ')
          ..write('valor: $valor, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $HistoricoTable extends Historico
    with TableInfo<$HistoricoTable, HistoricoData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HistoricoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _entidadeMeta = const VerificationMeta(
    'entidade',
  );
  @override
  late final GeneratedColumn<String> entidade = GeneratedColumn<String>(
    'entidade',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entidadeIdMeta = const VerificationMeta(
    'entidadeId',
  );
  @override
  late final GeneratedColumn<int> entidadeId = GeneratedColumn<int>(
    'entidade_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _acaoMeta = const VerificationMeta('acao');
  @override
  late final GeneratedColumn<String> acao = GeneratedColumn<String>(
    'acao',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dadosAnterioresMeta = const VerificationMeta(
    'dadosAnteriores',
  );
  @override
  late final GeneratedColumn<String> dadosAnteriores = GeneratedColumn<String>(
    'dados_anteriores',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dadosNovosMeta = const VerificationMeta(
    'dadosNovos',
  );
  @override
  late final GeneratedColumn<String> dadosNovos = GeneratedColumn<String>(
    'dados_novos',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entidade,
    entidadeId,
    acao,
    dadosAnteriores,
    dadosNovos,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'historico';
  @override
  VerificationContext validateIntegrity(
    Insertable<HistoricoData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('entidade')) {
      context.handle(
        _entidadeMeta,
        entidade.isAcceptableOrUnknown(data['entidade']!, _entidadeMeta),
      );
    } else if (isInserting) {
      context.missing(_entidadeMeta);
    }
    if (data.containsKey('entidade_id')) {
      context.handle(
        _entidadeIdMeta,
        entidadeId.isAcceptableOrUnknown(data['entidade_id']!, _entidadeIdMeta),
      );
    }
    if (data.containsKey('acao')) {
      context.handle(
        _acaoMeta,
        acao.isAcceptableOrUnknown(data['acao']!, _acaoMeta),
      );
    } else if (isInserting) {
      context.missing(_acaoMeta);
    }
    if (data.containsKey('dados_anteriores')) {
      context.handle(
        _dadosAnterioresMeta,
        dadosAnteriores.isAcceptableOrUnknown(
          data['dados_anteriores']!,
          _dadosAnterioresMeta,
        ),
      );
    }
    if (data.containsKey('dados_novos')) {
      context.handle(
        _dadosNovosMeta,
        dadosNovos.isAcceptableOrUnknown(data['dados_novos']!, _dadosNovosMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HistoricoData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HistoricoData(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      entidade:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}entidade'],
          )!,
      entidadeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}entidade_id'],
      ),
      acao:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}acao'],
          )!,
      dadosAnteriores: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dados_anteriores'],
      ),
      dadosNovos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dados_novos'],
      ),
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
    );
  }

  @override
  $HistoricoTable createAlias(String alias) {
    return $HistoricoTable(attachedDatabase, alias);
  }
}

class HistoricoData extends DataClass implements Insertable<HistoricoData> {
  final int id;
  final String entidade;
  final int? entidadeId;
  final String acao;
  final String? dadosAnteriores;
  final String? dadosNovos;
  final DateTime createdAt;
  const HistoricoData({
    required this.id,
    required this.entidade,
    this.entidadeId,
    required this.acao,
    this.dadosAnteriores,
    this.dadosNovos,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['entidade'] = Variable<String>(entidade);
    if (!nullToAbsent || entidadeId != null) {
      map['entidade_id'] = Variable<int>(entidadeId);
    }
    map['acao'] = Variable<String>(acao);
    if (!nullToAbsent || dadosAnteriores != null) {
      map['dados_anteriores'] = Variable<String>(dadosAnteriores);
    }
    if (!nullToAbsent || dadosNovos != null) {
      map['dados_novos'] = Variable<String>(dadosNovos);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  HistoricoCompanion toCompanion(bool nullToAbsent) {
    return HistoricoCompanion(
      id: Value(id),
      entidade: Value(entidade),
      entidadeId:
          entidadeId == null && nullToAbsent
              ? const Value.absent()
              : Value(entidadeId),
      acao: Value(acao),
      dadosAnteriores:
          dadosAnteriores == null && nullToAbsent
              ? const Value.absent()
              : Value(dadosAnteriores),
      dadosNovos:
          dadosNovos == null && nullToAbsent
              ? const Value.absent()
              : Value(dadosNovos),
      createdAt: Value(createdAt),
    );
  }

  factory HistoricoData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HistoricoData(
      id: serializer.fromJson<int>(json['id']),
      entidade: serializer.fromJson<String>(json['entidade']),
      entidadeId: serializer.fromJson<int?>(json['entidadeId']),
      acao: serializer.fromJson<String>(json['acao']),
      dadosAnteriores: serializer.fromJson<String?>(json['dadosAnteriores']),
      dadosNovos: serializer.fromJson<String?>(json['dadosNovos']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'entidade': serializer.toJson<String>(entidade),
      'entidadeId': serializer.toJson<int?>(entidadeId),
      'acao': serializer.toJson<String>(acao),
      'dadosAnteriores': serializer.toJson<String?>(dadosAnteriores),
      'dadosNovos': serializer.toJson<String?>(dadosNovos),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  HistoricoData copyWith({
    int? id,
    String? entidade,
    Value<int?> entidadeId = const Value.absent(),
    String? acao,
    Value<String?> dadosAnteriores = const Value.absent(),
    Value<String?> dadosNovos = const Value.absent(),
    DateTime? createdAt,
  }) => HistoricoData(
    id: id ?? this.id,
    entidade: entidade ?? this.entidade,
    entidadeId: entidadeId.present ? entidadeId.value : this.entidadeId,
    acao: acao ?? this.acao,
    dadosAnteriores:
        dadosAnteriores.present ? dadosAnteriores.value : this.dadosAnteriores,
    dadosNovos: dadosNovos.present ? dadosNovos.value : this.dadosNovos,
    createdAt: createdAt ?? this.createdAt,
  );
  HistoricoData copyWithCompanion(HistoricoCompanion data) {
    return HistoricoData(
      id: data.id.present ? data.id.value : this.id,
      entidade: data.entidade.present ? data.entidade.value : this.entidade,
      entidadeId:
          data.entidadeId.present ? data.entidadeId.value : this.entidadeId,
      acao: data.acao.present ? data.acao.value : this.acao,
      dadosAnteriores:
          data.dadosAnteriores.present
              ? data.dadosAnteriores.value
              : this.dadosAnteriores,
      dadosNovos:
          data.dadosNovos.present ? data.dadosNovos.value : this.dadosNovos,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HistoricoData(')
          ..write('id: $id, ')
          ..write('entidade: $entidade, ')
          ..write('entidadeId: $entidadeId, ')
          ..write('acao: $acao, ')
          ..write('dadosAnteriores: $dadosAnteriores, ')
          ..write('dadosNovos: $dadosNovos, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    entidade,
    entidadeId,
    acao,
    dadosAnteriores,
    dadosNovos,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HistoricoData &&
          other.id == this.id &&
          other.entidade == this.entidade &&
          other.entidadeId == this.entidadeId &&
          other.acao == this.acao &&
          other.dadosAnteriores == this.dadosAnteriores &&
          other.dadosNovos == this.dadosNovos &&
          other.createdAt == this.createdAt);
}

class HistoricoCompanion extends UpdateCompanion<HistoricoData> {
  final Value<int> id;
  final Value<String> entidade;
  final Value<int?> entidadeId;
  final Value<String> acao;
  final Value<String?> dadosAnteriores;
  final Value<String?> dadosNovos;
  final Value<DateTime> createdAt;
  const HistoricoCompanion({
    this.id = const Value.absent(),
    this.entidade = const Value.absent(),
    this.entidadeId = const Value.absent(),
    this.acao = const Value.absent(),
    this.dadosAnteriores = const Value.absent(),
    this.dadosNovos = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  HistoricoCompanion.insert({
    this.id = const Value.absent(),
    required String entidade,
    this.entidadeId = const Value.absent(),
    required String acao,
    this.dadosAnteriores = const Value.absent(),
    this.dadosNovos = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : entidade = Value(entidade),
       acao = Value(acao);
  static Insertable<HistoricoData> custom({
    Expression<int>? id,
    Expression<String>? entidade,
    Expression<int>? entidadeId,
    Expression<String>? acao,
    Expression<String>? dadosAnteriores,
    Expression<String>? dadosNovos,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entidade != null) 'entidade': entidade,
      if (entidadeId != null) 'entidade_id': entidadeId,
      if (acao != null) 'acao': acao,
      if (dadosAnteriores != null) 'dados_anteriores': dadosAnteriores,
      if (dadosNovos != null) 'dados_novos': dadosNovos,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  HistoricoCompanion copyWith({
    Value<int>? id,
    Value<String>? entidade,
    Value<int?>? entidadeId,
    Value<String>? acao,
    Value<String?>? dadosAnteriores,
    Value<String?>? dadosNovos,
    Value<DateTime>? createdAt,
  }) {
    return HistoricoCompanion(
      id: id ?? this.id,
      entidade: entidade ?? this.entidade,
      entidadeId: entidadeId ?? this.entidadeId,
      acao: acao ?? this.acao,
      dadosAnteriores: dadosAnteriores ?? this.dadosAnteriores,
      dadosNovos: dadosNovos ?? this.dadosNovos,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (entidade.present) {
      map['entidade'] = Variable<String>(entidade.value);
    }
    if (entidadeId.present) {
      map['entidade_id'] = Variable<int>(entidadeId.value);
    }
    if (acao.present) {
      map['acao'] = Variable<String>(acao.value);
    }
    if (dadosAnteriores.present) {
      map['dados_anteriores'] = Variable<String>(dadosAnteriores.value);
    }
    if (dadosNovos.present) {
      map['dados_novos'] = Variable<String>(dadosNovos.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HistoricoCompanion(')
          ..write('id: $id, ')
          ..write('entidade: $entidade, ')
          ..write('entidadeId: $entidadeId, ')
          ..write('acao: $acao, ')
          ..write('dadosAnteriores: $dadosAnteriores, ')
          ..write('dadosNovos: $dadosNovos, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $UsuariosTable extends Usuarios with TableInfo<$UsuariosTable, Usuario> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsuariosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _senhaHashMeta = const VerificationMeta(
    'senhaHash',
  );
  @override
  late final GeneratedColumn<String> senhaHash = GeneratedColumn<String>(
    'senha_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _papelMeta = const VerificationMeta('papel');
  @override
  late final GeneratedColumn<String> papel = GeneratedColumn<String>(
    'papel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('operador'),
  );
  static const VerificationMeta _ativoMeta = const VerificationMeta('ativo');
  @override
  late final GeneratedColumn<bool> ativo = GeneratedColumn<bool>(
    'ativo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ativo" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nome,
    email,
    senhaHash,
    papel,
    ativo,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'usuarios';
  @override
  VerificationContext validateIntegrity(
    Insertable<Usuario> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('senha_hash')) {
      context.handle(
        _senhaHashMeta,
        senhaHash.isAcceptableOrUnknown(data['senha_hash']!, _senhaHashMeta),
      );
    }
    if (data.containsKey('papel')) {
      context.handle(
        _papelMeta,
        papel.isAcceptableOrUnknown(data['papel']!, _papelMeta),
      );
    }
    if (data.containsKey('ativo')) {
      context.handle(
        _ativoMeta,
        ativo.isAcceptableOrUnknown(data['ativo']!, _ativoMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Usuario map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Usuario(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      nome:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}nome'],
          )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      senhaHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}senha_hash'],
      ),
      papel:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}papel'],
          )!,
      ativo:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}ativo'],
          )!,
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $UsuariosTable createAlias(String alias) {
    return $UsuariosTable(attachedDatabase, alias);
  }
}

class Usuario extends DataClass implements Insertable<Usuario> {
  final int id;
  final String nome;
  final String? email;
  final String? senhaHash;
  final String papel;
  final bool ativo;
  final DateTime createdAt;
  final DateTime? updatedAt;
  const Usuario({
    required this.id,
    required this.nome,
    this.email,
    this.senhaHash,
    required this.papel,
    required this.ativo,
    required this.createdAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nome'] = Variable<String>(nome);
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || senhaHash != null) {
      map['senha_hash'] = Variable<String>(senhaHash);
    }
    map['papel'] = Variable<String>(papel);
    map['ativo'] = Variable<bool>(ativo);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  UsuariosCompanion toCompanion(bool nullToAbsent) {
    return UsuariosCompanion(
      id: Value(id),
      nome: Value(nome),
      email:
          email == null && nullToAbsent ? const Value.absent() : Value(email),
      senhaHash:
          senhaHash == null && nullToAbsent
              ? const Value.absent()
              : Value(senhaHash),
      papel: Value(papel),
      ativo: Value(ativo),
      createdAt: Value(createdAt),
      updatedAt:
          updatedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(updatedAt),
    );
  }

  factory Usuario.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Usuario(
      id: serializer.fromJson<int>(json['id']),
      nome: serializer.fromJson<String>(json['nome']),
      email: serializer.fromJson<String?>(json['email']),
      senhaHash: serializer.fromJson<String?>(json['senhaHash']),
      papel: serializer.fromJson<String>(json['papel']),
      ativo: serializer.fromJson<bool>(json['ativo']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nome': serializer.toJson<String>(nome),
      'email': serializer.toJson<String?>(email),
      'senhaHash': serializer.toJson<String?>(senhaHash),
      'papel': serializer.toJson<String>(papel),
      'ativo': serializer.toJson<bool>(ativo),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  Usuario copyWith({
    int? id,
    String? nome,
    Value<String?> email = const Value.absent(),
    Value<String?> senhaHash = const Value.absent(),
    String? papel,
    bool? ativo,
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => Usuario(
    id: id ?? this.id,
    nome: nome ?? this.nome,
    email: email.present ? email.value : this.email,
    senhaHash: senhaHash.present ? senhaHash.value : this.senhaHash,
    papel: papel ?? this.papel,
    ativo: ativo ?? this.ativo,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  Usuario copyWithCompanion(UsuariosCompanion data) {
    return Usuario(
      id: data.id.present ? data.id.value : this.id,
      nome: data.nome.present ? data.nome.value : this.nome,
      email: data.email.present ? data.email.value : this.email,
      senhaHash: data.senhaHash.present ? data.senhaHash.value : this.senhaHash,
      papel: data.papel.present ? data.papel.value : this.papel,
      ativo: data.ativo.present ? data.ativo.value : this.ativo,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Usuario(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('email: $email, ')
          ..write('senhaHash: $senhaHash, ')
          ..write('papel: $papel, ')
          ..write('ativo: $ativo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nome,
    email,
    senhaHash,
    papel,
    ativo,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Usuario &&
          other.id == this.id &&
          other.nome == this.nome &&
          other.email == this.email &&
          other.senhaHash == this.senhaHash &&
          other.papel == this.papel &&
          other.ativo == this.ativo &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class UsuariosCompanion extends UpdateCompanion<Usuario> {
  final Value<int> id;
  final Value<String> nome;
  final Value<String?> email;
  final Value<String?> senhaHash;
  final Value<String> papel;
  final Value<bool> ativo;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  const UsuariosCompanion({
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.email = const Value.absent(),
    this.senhaHash = const Value.absent(),
    this.papel = const Value.absent(),
    this.ativo = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  UsuariosCompanion.insert({
    this.id = const Value.absent(),
    required String nome,
    this.email = const Value.absent(),
    this.senhaHash = const Value.absent(),
    this.papel = const Value.absent(),
    this.ativo = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : nome = Value(nome);
  static Insertable<Usuario> custom({
    Expression<int>? id,
    Expression<String>? nome,
    Expression<String>? email,
    Expression<String>? senhaHash,
    Expression<String>? papel,
    Expression<bool>? ativo,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (email != null) 'email': email,
      if (senhaHash != null) 'senha_hash': senhaHash,
      if (papel != null) 'papel': papel,
      if (ativo != null) 'ativo': ativo,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  UsuariosCompanion copyWith({
    Value<int>? id,
    Value<String>? nome,
    Value<String?>? email,
    Value<String?>? senhaHash,
    Value<String>? papel,
    Value<bool>? ativo,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
  }) {
    return UsuariosCompanion(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      email: email ?? this.email,
      senhaHash: senhaHash ?? this.senhaHash,
      papel: papel ?? this.papel,
      ativo: ativo ?? this.ativo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (senhaHash.present) {
      map['senha_hash'] = Variable<String>(senhaHash.value);
    }
    if (papel.present) {
      map['papel'] = Variable<String>(papel.value);
    }
    if (ativo.present) {
      map['ativo'] = Variable<bool>(ativo.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsuariosCompanion(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('email: $email, ')
          ..write('senhaHash: $senhaHash, ')
          ..write('papel: $papel, ')
          ..write('ativo: $ativo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $KPIsTable extends KPIs with TableInfo<$KPIsTable, KPI> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KPIsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dataReferenciaMeta = const VerificationMeta(
    'dataReferencia',
  );
  @override
  late final GeneratedColumn<String> dataReferencia = GeneratedColumn<String>(
    'data_referencia',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receitaEcMeta = const VerificationMeta(
    'receitaEc',
  );
  @override
  late final GeneratedColumn<double> receitaEc = GeneratedColumn<double>(
    'receita_ec',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _receitaMMeta = const VerificationMeta(
    'receitaM',
  );
  @override
  late final GeneratedColumn<double> receitaM = GeneratedColumn<double>(
    'receita_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _receitaTotalMeta = const VerificationMeta(
    'receitaTotal',
  );
  @override
  late final GeneratedColumn<double> receitaTotal = GeneratedColumn<double>(
    'receita_total',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalPedidosMeta = const VerificationMeta(
    'totalPedidos',
  );
  @override
  late final GeneratedColumn<int> totalPedidos = GeneratedColumn<int>(
    'total_pedidos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _ticketMedioMeta = const VerificationMeta(
    'ticketMedio',
  );
  @override
  late final GeneratedColumn<double> ticketMedio = GeneratedColumn<double>(
    'ticket_medio',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _produtosVendidosMeta = const VerificationMeta(
    'produtosVendidos',
  );
  @override
  late final GeneratedColumn<int> produtosVendidos = GeneratedColumn<int>(
    'produtos_vendidos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _custoProdutosMeta = const VerificationMeta(
    'custoProdutos',
  );
  @override
  late final GeneratedColumn<double> custoProdutos = GeneratedColumn<double>(
    'custo_produtos',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalDespesasMeta = const VerificationMeta(
    'totalDespesas',
  );
  @override
  late final GeneratedColumn<double> totalDespesas = GeneratedColumn<double>(
    'total_despesas',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalDescontosMeta = const VerificationMeta(
    'totalDescontos',
  );
  @override
  late final GeneratedColumn<double> totalDescontos = GeneratedColumn<double>(
    'total_descontos',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lucroEstimadoMeta = const VerificationMeta(
    'lucroEstimado',
  );
  @override
  late final GeneratedColumn<double> lucroEstimado = GeneratedColumn<double>(
    'lucro_estimado',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dataReferencia,
    tipo,
    receitaEc,
    receitaM,
    receitaTotal,
    totalPedidos,
    ticketMedio,
    produtosVendidos,
    custoProdutos,
    totalDespesas,
    totalDescontos,
    lucroEstimado,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'k_p_is';
  @override
  VerificationContext validateIntegrity(
    Insertable<KPI> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('data_referencia')) {
      context.handle(
        _dataReferenciaMeta,
        dataReferencia.isAcceptableOrUnknown(
          data['data_referencia']!,
          _dataReferenciaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dataReferenciaMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('receita_ec')) {
      context.handle(
        _receitaEcMeta,
        receitaEc.isAcceptableOrUnknown(data['receita_ec']!, _receitaEcMeta),
      );
    }
    if (data.containsKey('receita_m')) {
      context.handle(
        _receitaMMeta,
        receitaM.isAcceptableOrUnknown(data['receita_m']!, _receitaMMeta),
      );
    }
    if (data.containsKey('receita_total')) {
      context.handle(
        _receitaTotalMeta,
        receitaTotal.isAcceptableOrUnknown(
          data['receita_total']!,
          _receitaTotalMeta,
        ),
      );
    }
    if (data.containsKey('total_pedidos')) {
      context.handle(
        _totalPedidosMeta,
        totalPedidos.isAcceptableOrUnknown(
          data['total_pedidos']!,
          _totalPedidosMeta,
        ),
      );
    }
    if (data.containsKey('ticket_medio')) {
      context.handle(
        _ticketMedioMeta,
        ticketMedio.isAcceptableOrUnknown(
          data['ticket_medio']!,
          _ticketMedioMeta,
        ),
      );
    }
    if (data.containsKey('produtos_vendidos')) {
      context.handle(
        _produtosVendidosMeta,
        produtosVendidos.isAcceptableOrUnknown(
          data['produtos_vendidos']!,
          _produtosVendidosMeta,
        ),
      );
    }
    if (data.containsKey('custo_produtos')) {
      context.handle(
        _custoProdutosMeta,
        custoProdutos.isAcceptableOrUnknown(
          data['custo_produtos']!,
          _custoProdutosMeta,
        ),
      );
    }
    if (data.containsKey('total_despesas')) {
      context.handle(
        _totalDespesasMeta,
        totalDespesas.isAcceptableOrUnknown(
          data['total_despesas']!,
          _totalDespesasMeta,
        ),
      );
    }
    if (data.containsKey('total_descontos')) {
      context.handle(
        _totalDescontosMeta,
        totalDescontos.isAcceptableOrUnknown(
          data['total_descontos']!,
          _totalDescontosMeta,
        ),
      );
    }
    if (data.containsKey('lucro_estimado')) {
      context.handle(
        _lucroEstimadoMeta,
        lucroEstimado.isAcceptableOrUnknown(
          data['lucro_estimado']!,
          _lucroEstimadoMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KPI map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KPI(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      dataReferencia:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}data_referencia'],
          )!,
      tipo:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}tipo'],
          )!,
      receitaEc:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}receita_ec'],
          )!,
      receitaM:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}receita_m'],
          )!,
      receitaTotal:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}receita_total'],
          )!,
      totalPedidos:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}total_pedidos'],
          )!,
      ticketMedio:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}ticket_medio'],
          )!,
      produtosVendidos:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}produtos_vendidos'],
          )!,
      custoProdutos:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}custo_produtos'],
          )!,
      totalDespesas:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}total_despesas'],
          )!,
      totalDescontos:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}total_descontos'],
          )!,
      lucroEstimado:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}lucro_estimado'],
          )!,
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
    );
  }

  @override
  $KPIsTable createAlias(String alias) {
    return $KPIsTable(attachedDatabase, alias);
  }
}

class KPI extends DataClass implements Insertable<KPI> {
  final int id;
  final String dataReferencia;
  final String tipo;
  final double receitaEc;
  final double receitaM;
  final double receitaTotal;
  final int totalPedidos;
  final double ticketMedio;
  final int produtosVendidos;
  final double custoProdutos;
  final double totalDespesas;
  final double totalDescontos;
  final double lucroEstimado;
  final DateTime createdAt;
  const KPI({
    required this.id,
    required this.dataReferencia,
    required this.tipo,
    required this.receitaEc,
    required this.receitaM,
    required this.receitaTotal,
    required this.totalPedidos,
    required this.ticketMedio,
    required this.produtosVendidos,
    required this.custoProdutos,
    required this.totalDespesas,
    required this.totalDescontos,
    required this.lucroEstimado,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['data_referencia'] = Variable<String>(dataReferencia);
    map['tipo'] = Variable<String>(tipo);
    map['receita_ec'] = Variable<double>(receitaEc);
    map['receita_m'] = Variable<double>(receitaM);
    map['receita_total'] = Variable<double>(receitaTotal);
    map['total_pedidos'] = Variable<int>(totalPedidos);
    map['ticket_medio'] = Variable<double>(ticketMedio);
    map['produtos_vendidos'] = Variable<int>(produtosVendidos);
    map['custo_produtos'] = Variable<double>(custoProdutos);
    map['total_despesas'] = Variable<double>(totalDespesas);
    map['total_descontos'] = Variable<double>(totalDescontos);
    map['lucro_estimado'] = Variable<double>(lucroEstimado);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  KPIsCompanion toCompanion(bool nullToAbsent) {
    return KPIsCompanion(
      id: Value(id),
      dataReferencia: Value(dataReferencia),
      tipo: Value(tipo),
      receitaEc: Value(receitaEc),
      receitaM: Value(receitaM),
      receitaTotal: Value(receitaTotal),
      totalPedidos: Value(totalPedidos),
      ticketMedio: Value(ticketMedio),
      produtosVendidos: Value(produtosVendidos),
      custoProdutos: Value(custoProdutos),
      totalDespesas: Value(totalDespesas),
      totalDescontos: Value(totalDescontos),
      lucroEstimado: Value(lucroEstimado),
      createdAt: Value(createdAt),
    );
  }

  factory KPI.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KPI(
      id: serializer.fromJson<int>(json['id']),
      dataReferencia: serializer.fromJson<String>(json['dataReferencia']),
      tipo: serializer.fromJson<String>(json['tipo']),
      receitaEc: serializer.fromJson<double>(json['receitaEc']),
      receitaM: serializer.fromJson<double>(json['receitaM']),
      receitaTotal: serializer.fromJson<double>(json['receitaTotal']),
      totalPedidos: serializer.fromJson<int>(json['totalPedidos']),
      ticketMedio: serializer.fromJson<double>(json['ticketMedio']),
      produtosVendidos: serializer.fromJson<int>(json['produtosVendidos']),
      custoProdutos: serializer.fromJson<double>(json['custoProdutos']),
      totalDespesas: serializer.fromJson<double>(json['totalDespesas']),
      totalDescontos: serializer.fromJson<double>(json['totalDescontos']),
      lucroEstimado: serializer.fromJson<double>(json['lucroEstimado']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dataReferencia': serializer.toJson<String>(dataReferencia),
      'tipo': serializer.toJson<String>(tipo),
      'receitaEc': serializer.toJson<double>(receitaEc),
      'receitaM': serializer.toJson<double>(receitaM),
      'receitaTotal': serializer.toJson<double>(receitaTotal),
      'totalPedidos': serializer.toJson<int>(totalPedidos),
      'ticketMedio': serializer.toJson<double>(ticketMedio),
      'produtosVendidos': serializer.toJson<int>(produtosVendidos),
      'custoProdutos': serializer.toJson<double>(custoProdutos),
      'totalDespesas': serializer.toJson<double>(totalDespesas),
      'totalDescontos': serializer.toJson<double>(totalDescontos),
      'lucroEstimado': serializer.toJson<double>(lucroEstimado),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  KPI copyWith({
    int? id,
    String? dataReferencia,
    String? tipo,
    double? receitaEc,
    double? receitaM,
    double? receitaTotal,
    int? totalPedidos,
    double? ticketMedio,
    int? produtosVendidos,
    double? custoProdutos,
    double? totalDespesas,
    double? totalDescontos,
    double? lucroEstimado,
    DateTime? createdAt,
  }) => KPI(
    id: id ?? this.id,
    dataReferencia: dataReferencia ?? this.dataReferencia,
    tipo: tipo ?? this.tipo,
    receitaEc: receitaEc ?? this.receitaEc,
    receitaM: receitaM ?? this.receitaM,
    receitaTotal: receitaTotal ?? this.receitaTotal,
    totalPedidos: totalPedidos ?? this.totalPedidos,
    ticketMedio: ticketMedio ?? this.ticketMedio,
    produtosVendidos: produtosVendidos ?? this.produtosVendidos,
    custoProdutos: custoProdutos ?? this.custoProdutos,
    totalDespesas: totalDespesas ?? this.totalDespesas,
    totalDescontos: totalDescontos ?? this.totalDescontos,
    lucroEstimado: lucroEstimado ?? this.lucroEstimado,
    createdAt: createdAt ?? this.createdAt,
  );
  KPI copyWithCompanion(KPIsCompanion data) {
    return KPI(
      id: data.id.present ? data.id.value : this.id,
      dataReferencia:
          data.dataReferencia.present
              ? data.dataReferencia.value
              : this.dataReferencia,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      receitaEc: data.receitaEc.present ? data.receitaEc.value : this.receitaEc,
      receitaM: data.receitaM.present ? data.receitaM.value : this.receitaM,
      receitaTotal:
          data.receitaTotal.present
              ? data.receitaTotal.value
              : this.receitaTotal,
      totalPedidos:
          data.totalPedidos.present
              ? data.totalPedidos.value
              : this.totalPedidos,
      ticketMedio:
          data.ticketMedio.present ? data.ticketMedio.value : this.ticketMedio,
      produtosVendidos:
          data.produtosVendidos.present
              ? data.produtosVendidos.value
              : this.produtosVendidos,
      custoProdutos:
          data.custoProdutos.present
              ? data.custoProdutos.value
              : this.custoProdutos,
      totalDespesas:
          data.totalDespesas.present
              ? data.totalDespesas.value
              : this.totalDespesas,
      totalDescontos:
          data.totalDescontos.present
              ? data.totalDescontos.value
              : this.totalDescontos,
      lucroEstimado:
          data.lucroEstimado.present
              ? data.lucroEstimado.value
              : this.lucroEstimado,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KPI(')
          ..write('id: $id, ')
          ..write('dataReferencia: $dataReferencia, ')
          ..write('tipo: $tipo, ')
          ..write('receitaEc: $receitaEc, ')
          ..write('receitaM: $receitaM, ')
          ..write('receitaTotal: $receitaTotal, ')
          ..write('totalPedidos: $totalPedidos, ')
          ..write('ticketMedio: $ticketMedio, ')
          ..write('produtosVendidos: $produtosVendidos, ')
          ..write('custoProdutos: $custoProdutos, ')
          ..write('totalDespesas: $totalDespesas, ')
          ..write('totalDescontos: $totalDescontos, ')
          ..write('lucroEstimado: $lucroEstimado, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dataReferencia,
    tipo,
    receitaEc,
    receitaM,
    receitaTotal,
    totalPedidos,
    ticketMedio,
    produtosVendidos,
    custoProdutos,
    totalDespesas,
    totalDescontos,
    lucroEstimado,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KPI &&
          other.id == this.id &&
          other.dataReferencia == this.dataReferencia &&
          other.tipo == this.tipo &&
          other.receitaEc == this.receitaEc &&
          other.receitaM == this.receitaM &&
          other.receitaTotal == this.receitaTotal &&
          other.totalPedidos == this.totalPedidos &&
          other.ticketMedio == this.ticketMedio &&
          other.produtosVendidos == this.produtosVendidos &&
          other.custoProdutos == this.custoProdutos &&
          other.totalDespesas == this.totalDespesas &&
          other.totalDescontos == this.totalDescontos &&
          other.lucroEstimado == this.lucroEstimado &&
          other.createdAt == this.createdAt);
}

class KPIsCompanion extends UpdateCompanion<KPI> {
  final Value<int> id;
  final Value<String> dataReferencia;
  final Value<String> tipo;
  final Value<double> receitaEc;
  final Value<double> receitaM;
  final Value<double> receitaTotal;
  final Value<int> totalPedidos;
  final Value<double> ticketMedio;
  final Value<int> produtosVendidos;
  final Value<double> custoProdutos;
  final Value<double> totalDespesas;
  final Value<double> totalDescontos;
  final Value<double> lucroEstimado;
  final Value<DateTime> createdAt;
  const KPIsCompanion({
    this.id = const Value.absent(),
    this.dataReferencia = const Value.absent(),
    this.tipo = const Value.absent(),
    this.receitaEc = const Value.absent(),
    this.receitaM = const Value.absent(),
    this.receitaTotal = const Value.absent(),
    this.totalPedidos = const Value.absent(),
    this.ticketMedio = const Value.absent(),
    this.produtosVendidos = const Value.absent(),
    this.custoProdutos = const Value.absent(),
    this.totalDespesas = const Value.absent(),
    this.totalDescontos = const Value.absent(),
    this.lucroEstimado = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  KPIsCompanion.insert({
    this.id = const Value.absent(),
    required String dataReferencia,
    required String tipo,
    this.receitaEc = const Value.absent(),
    this.receitaM = const Value.absent(),
    this.receitaTotal = const Value.absent(),
    this.totalPedidos = const Value.absent(),
    this.ticketMedio = const Value.absent(),
    this.produtosVendidos = const Value.absent(),
    this.custoProdutos = const Value.absent(),
    this.totalDespesas = const Value.absent(),
    this.totalDescontos = const Value.absent(),
    this.lucroEstimado = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : dataReferencia = Value(dataReferencia),
       tipo = Value(tipo);
  static Insertable<KPI> custom({
    Expression<int>? id,
    Expression<String>? dataReferencia,
    Expression<String>? tipo,
    Expression<double>? receitaEc,
    Expression<double>? receitaM,
    Expression<double>? receitaTotal,
    Expression<int>? totalPedidos,
    Expression<double>? ticketMedio,
    Expression<int>? produtosVendidos,
    Expression<double>? custoProdutos,
    Expression<double>? totalDespesas,
    Expression<double>? totalDescontos,
    Expression<double>? lucroEstimado,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dataReferencia != null) 'data_referencia': dataReferencia,
      if (tipo != null) 'tipo': tipo,
      if (receitaEc != null) 'receita_ec': receitaEc,
      if (receitaM != null) 'receita_m': receitaM,
      if (receitaTotal != null) 'receita_total': receitaTotal,
      if (totalPedidos != null) 'total_pedidos': totalPedidos,
      if (ticketMedio != null) 'ticket_medio': ticketMedio,
      if (produtosVendidos != null) 'produtos_vendidos': produtosVendidos,
      if (custoProdutos != null) 'custo_produtos': custoProdutos,
      if (totalDespesas != null) 'total_despesas': totalDespesas,
      if (totalDescontos != null) 'total_descontos': totalDescontos,
      if (lucroEstimado != null) 'lucro_estimado': lucroEstimado,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  KPIsCompanion copyWith({
    Value<int>? id,
    Value<String>? dataReferencia,
    Value<String>? tipo,
    Value<double>? receitaEc,
    Value<double>? receitaM,
    Value<double>? receitaTotal,
    Value<int>? totalPedidos,
    Value<double>? ticketMedio,
    Value<int>? produtosVendidos,
    Value<double>? custoProdutos,
    Value<double>? totalDespesas,
    Value<double>? totalDescontos,
    Value<double>? lucroEstimado,
    Value<DateTime>? createdAt,
  }) {
    return KPIsCompanion(
      id: id ?? this.id,
      dataReferencia: dataReferencia ?? this.dataReferencia,
      tipo: tipo ?? this.tipo,
      receitaEc: receitaEc ?? this.receitaEc,
      receitaM: receitaM ?? this.receitaM,
      receitaTotal: receitaTotal ?? this.receitaTotal,
      totalPedidos: totalPedidos ?? this.totalPedidos,
      ticketMedio: ticketMedio ?? this.ticketMedio,
      produtosVendidos: produtosVendidos ?? this.produtosVendidos,
      custoProdutos: custoProdutos ?? this.custoProdutos,
      totalDespesas: totalDespesas ?? this.totalDespesas,
      totalDescontos: totalDescontos ?? this.totalDescontos,
      lucroEstimado: lucroEstimado ?? this.lucroEstimado,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dataReferencia.present) {
      map['data_referencia'] = Variable<String>(dataReferencia.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (receitaEc.present) {
      map['receita_ec'] = Variable<double>(receitaEc.value);
    }
    if (receitaM.present) {
      map['receita_m'] = Variable<double>(receitaM.value);
    }
    if (receitaTotal.present) {
      map['receita_total'] = Variable<double>(receitaTotal.value);
    }
    if (totalPedidos.present) {
      map['total_pedidos'] = Variable<int>(totalPedidos.value);
    }
    if (ticketMedio.present) {
      map['ticket_medio'] = Variable<double>(ticketMedio.value);
    }
    if (produtosVendidos.present) {
      map['produtos_vendidos'] = Variable<int>(produtosVendidos.value);
    }
    if (custoProdutos.present) {
      map['custo_produtos'] = Variable<double>(custoProdutos.value);
    }
    if (totalDespesas.present) {
      map['total_despesas'] = Variable<double>(totalDespesas.value);
    }
    if (totalDescontos.present) {
      map['total_descontos'] = Variable<double>(totalDescontos.value);
    }
    if (lucroEstimado.present) {
      map['lucro_estimado'] = Variable<double>(lucroEstimado.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KPIsCompanion(')
          ..write('id: $id, ')
          ..write('dataReferencia: $dataReferencia, ')
          ..write('tipo: $tipo, ')
          ..write('receitaEc: $receitaEc, ')
          ..write('receitaM: $receitaM, ')
          ..write('receitaTotal: $receitaTotal, ')
          ..write('totalPedidos: $totalPedidos, ')
          ..write('ticketMedio: $ticketMedio, ')
          ..write('produtosVendidos: $produtosVendidos, ')
          ..write('custoProdutos: $custoProdutos, ')
          ..write('totalDespesas: $totalDespesas, ')
          ..write('totalDescontos: $totalDescontos, ')
          ..write('lucroEstimado: $lucroEstimado, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $InsumosTable extends Insumos with TableInfo<$InsumosTable, Insumo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InsumosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unidadeMeta = const VerificationMeta(
    'unidade',
  );
  @override
  late final GeneratedColumn<String> unidade = GeneratedColumn<String>(
    'unidade',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _precoAtualMeta = const VerificationMeta(
    'precoAtual',
  );
  @override
  late final GeneratedColumn<double> precoAtual = GeneratedColumn<double>(
    'preco_atual',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _descricaoMeta = const VerificationMeta(
    'descricao',
  );
  @override
  late final GeneratedColumn<String> descricao = GeneratedColumn<String>(
    'descricao',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _responsavelMeta = const VerificationMeta(
    'responsavel',
  );
  @override
  late final GeneratedColumn<String> responsavel = GeneratedColumn<String>(
    'responsavel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('EC'),
  );
  static const VerificationMeta _ativoMeta = const VerificationMeta('ativo');
  @override
  late final GeneratedColumn<bool> ativo = GeneratedColumn<bool>(
    'ativo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ativo" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nome,
    unidade,
    precoAtual,
    descricao,
    responsavel,
    ativo,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'insumos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Insumo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('unidade')) {
      context.handle(
        _unidadeMeta,
        unidade.isAcceptableOrUnknown(data['unidade']!, _unidadeMeta),
      );
    } else if (isInserting) {
      context.missing(_unidadeMeta);
    }
    if (data.containsKey('preco_atual')) {
      context.handle(
        _precoAtualMeta,
        precoAtual.isAcceptableOrUnknown(data['preco_atual']!, _precoAtualMeta),
      );
    }
    if (data.containsKey('descricao')) {
      context.handle(
        _descricaoMeta,
        descricao.isAcceptableOrUnknown(data['descricao']!, _descricaoMeta),
      );
    }
    if (data.containsKey('responsavel')) {
      context.handle(
        _responsavelMeta,
        responsavel.isAcceptableOrUnknown(
          data['responsavel']!,
          _responsavelMeta,
        ),
      );
    }
    if (data.containsKey('ativo')) {
      context.handle(
        _ativoMeta,
        ativo.isAcceptableOrUnknown(data['ativo']!, _ativoMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Insumo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Insumo(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      nome:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}nome'],
          )!,
      unidade:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}unidade'],
          )!,
      precoAtual:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}preco_atual'],
          )!,
      descricao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}descricao'],
      ),
      responsavel:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}responsavel'],
          )!,
      ativo:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}ativo'],
          )!,
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $InsumosTable createAlias(String alias) {
    return $InsumosTable(attachedDatabase, alias);
  }
}

class Insumo extends DataClass implements Insertable<Insumo> {
  final int id;
  final String nome;
  final String unidade;
  final double precoAtual;
  final String? descricao;

  /// Responsável financeiro do insumo. Mantém a mesma classificação EC/M
  /// usada nos produtos para facilitar a ficha técnica.
  final String responsavel;
  final bool ativo;
  final DateTime createdAt;
  final DateTime? updatedAt;
  const Insumo({
    required this.id,
    required this.nome,
    required this.unidade,
    required this.precoAtual,
    this.descricao,
    required this.responsavel,
    required this.ativo,
    required this.createdAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nome'] = Variable<String>(nome);
    map['unidade'] = Variable<String>(unidade);
    map['preco_atual'] = Variable<double>(precoAtual);
    if (!nullToAbsent || descricao != null) {
      map['descricao'] = Variable<String>(descricao);
    }
    map['responsavel'] = Variable<String>(responsavel);
    map['ativo'] = Variable<bool>(ativo);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  InsumosCompanion toCompanion(bool nullToAbsent) {
    return InsumosCompanion(
      id: Value(id),
      nome: Value(nome),
      unidade: Value(unidade),
      precoAtual: Value(precoAtual),
      descricao:
          descricao == null && nullToAbsent
              ? const Value.absent()
              : Value(descricao),
      responsavel: Value(responsavel),
      ativo: Value(ativo),
      createdAt: Value(createdAt),
      updatedAt:
          updatedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(updatedAt),
    );
  }

  factory Insumo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Insumo(
      id: serializer.fromJson<int>(json['id']),
      nome: serializer.fromJson<String>(json['nome']),
      unidade: serializer.fromJson<String>(json['unidade']),
      precoAtual: serializer.fromJson<double>(json['precoAtual']),
      descricao: serializer.fromJson<String?>(json['descricao']),
      responsavel: serializer.fromJson<String>(json['responsavel']),
      ativo: serializer.fromJson<bool>(json['ativo']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nome': serializer.toJson<String>(nome),
      'unidade': serializer.toJson<String>(unidade),
      'precoAtual': serializer.toJson<double>(precoAtual),
      'descricao': serializer.toJson<String?>(descricao),
      'responsavel': serializer.toJson<String>(responsavel),
      'ativo': serializer.toJson<bool>(ativo),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  Insumo copyWith({
    int? id,
    String? nome,
    String? unidade,
    double? precoAtual,
    Value<String?> descricao = const Value.absent(),
    String? responsavel,
    bool? ativo,
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => Insumo(
    id: id ?? this.id,
    nome: nome ?? this.nome,
    unidade: unidade ?? this.unidade,
    precoAtual: precoAtual ?? this.precoAtual,
    descricao: descricao.present ? descricao.value : this.descricao,
    responsavel: responsavel ?? this.responsavel,
    ativo: ativo ?? this.ativo,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  Insumo copyWithCompanion(InsumosCompanion data) {
    return Insumo(
      id: data.id.present ? data.id.value : this.id,
      nome: data.nome.present ? data.nome.value : this.nome,
      unidade: data.unidade.present ? data.unidade.value : this.unidade,
      precoAtual:
          data.precoAtual.present ? data.precoAtual.value : this.precoAtual,
      descricao: data.descricao.present ? data.descricao.value : this.descricao,
      responsavel:
          data.responsavel.present ? data.responsavel.value : this.responsavel,
      ativo: data.ativo.present ? data.ativo.value : this.ativo,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Insumo(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('unidade: $unidade, ')
          ..write('precoAtual: $precoAtual, ')
          ..write('descricao: $descricao, ')
          ..write('responsavel: $responsavel, ')
          ..write('ativo: $ativo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nome,
    unidade,
    precoAtual,
    descricao,
    responsavel,
    ativo,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Insumo &&
          other.id == this.id &&
          other.nome == this.nome &&
          other.unidade == this.unidade &&
          other.precoAtual == this.precoAtual &&
          other.descricao == this.descricao &&
          other.responsavel == this.responsavel &&
          other.ativo == this.ativo &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class InsumosCompanion extends UpdateCompanion<Insumo> {
  final Value<int> id;
  final Value<String> nome;
  final Value<String> unidade;
  final Value<double> precoAtual;
  final Value<String?> descricao;
  final Value<String> responsavel;
  final Value<bool> ativo;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  const InsumosCompanion({
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.unidade = const Value.absent(),
    this.precoAtual = const Value.absent(),
    this.descricao = const Value.absent(),
    this.responsavel = const Value.absent(),
    this.ativo = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  InsumosCompanion.insert({
    this.id = const Value.absent(),
    required String nome,
    required String unidade,
    this.precoAtual = const Value.absent(),
    this.descricao = const Value.absent(),
    this.responsavel = const Value.absent(),
    this.ativo = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : nome = Value(nome),
       unidade = Value(unidade);
  static Insertable<Insumo> custom({
    Expression<int>? id,
    Expression<String>? nome,
    Expression<String>? unidade,
    Expression<double>? precoAtual,
    Expression<String>? descricao,
    Expression<String>? responsavel,
    Expression<bool>? ativo,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (unidade != null) 'unidade': unidade,
      if (precoAtual != null) 'preco_atual': precoAtual,
      if (descricao != null) 'descricao': descricao,
      if (responsavel != null) 'responsavel': responsavel,
      if (ativo != null) 'ativo': ativo,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  InsumosCompanion copyWith({
    Value<int>? id,
    Value<String>? nome,
    Value<String>? unidade,
    Value<double>? precoAtual,
    Value<String?>? descricao,
    Value<String>? responsavel,
    Value<bool>? ativo,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
  }) {
    return InsumosCompanion(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      unidade: unidade ?? this.unidade,
      precoAtual: precoAtual ?? this.precoAtual,
      descricao: descricao ?? this.descricao,
      responsavel: responsavel ?? this.responsavel,
      ativo: ativo ?? this.ativo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (unidade.present) {
      map['unidade'] = Variable<String>(unidade.value);
    }
    if (precoAtual.present) {
      map['preco_atual'] = Variable<double>(precoAtual.value);
    }
    if (descricao.present) {
      map['descricao'] = Variable<String>(descricao.value);
    }
    if (responsavel.present) {
      map['responsavel'] = Variable<String>(responsavel.value);
    }
    if (ativo.present) {
      map['ativo'] = Variable<bool>(ativo.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InsumosCompanion(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('unidade: $unidade, ')
          ..write('precoAtual: $precoAtual, ')
          ..write('descricao: $descricao, ')
          ..write('responsavel: $responsavel, ')
          ..write('ativo: $ativo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ComprasInsumosTable extends ComprasInsumos
    with TableInfo<$ComprasInsumosTable, ComprasInsumo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ComprasInsumosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _insumoIdMeta = const VerificationMeta(
    'insumoId',
  );
  @override
  late final GeneratedColumn<int> insumoId = GeneratedColumn<int>(
    'insumo_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES insumos (id)',
    ),
  );
  static const VerificationMeta _quantidadeCompraMeta = const VerificationMeta(
    'quantidadeCompra',
  );
  @override
  late final GeneratedColumn<double> quantidadeCompra = GeneratedColumn<double>(
    'quantidade_compra',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unidadeCompraMeta = const VerificationMeta(
    'unidadeCompra',
  );
  @override
  late final GeneratedColumn<String> unidadeCompra = GeneratedColumn<String>(
    'unidade_compra',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorTotalMeta = const VerificationMeta(
    'valorTotal',
  );
  @override
  late final GeneratedColumn<double> valorTotal = GeneratedColumn<double>(
    'valor_total',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantidadeBaseMeta = const VerificationMeta(
    'quantidadeBase',
  );
  @override
  late final GeneratedColumn<double> quantidadeBase = GeneratedColumn<double>(
    'quantidade_base',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _custoUnitarioBaseMeta = const VerificationMeta(
    'custoUnitarioBase',
  );
  @override
  late final GeneratedColumn<double> custoUnitarioBase =
      GeneratedColumn<double>(
        'custo_unitario_base',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _dataCompraMeta = const VerificationMeta(
    'dataCompra',
  );
  @override
  late final GeneratedColumn<DateTime> dataCompra = GeneratedColumn<DateTime>(
    'data_compra',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _observacoesMeta = const VerificationMeta(
    'observacoes',
  );
  @override
  late final GeneratedColumn<String> observacoes = GeneratedColumn<String>(
    'observacoes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    insumoId,
    quantidadeCompra,
    unidadeCompra,
    valorTotal,
    quantidadeBase,
    custoUnitarioBase,
    dataCompra,
    observacoes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'compras_insumos';
  @override
  VerificationContext validateIntegrity(
    Insertable<ComprasInsumo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('insumo_id')) {
      context.handle(
        _insumoIdMeta,
        insumoId.isAcceptableOrUnknown(data['insumo_id']!, _insumoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_insumoIdMeta);
    }
    if (data.containsKey('quantidade_compra')) {
      context.handle(
        _quantidadeCompraMeta,
        quantidadeCompra.isAcceptableOrUnknown(
          data['quantidade_compra']!,
          _quantidadeCompraMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantidadeCompraMeta);
    }
    if (data.containsKey('unidade_compra')) {
      context.handle(
        _unidadeCompraMeta,
        unidadeCompra.isAcceptableOrUnknown(
          data['unidade_compra']!,
          _unidadeCompraMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_unidadeCompraMeta);
    }
    if (data.containsKey('valor_total')) {
      context.handle(
        _valorTotalMeta,
        valorTotal.isAcceptableOrUnknown(data['valor_total']!, _valorTotalMeta),
      );
    } else if (isInserting) {
      context.missing(_valorTotalMeta);
    }
    if (data.containsKey('quantidade_base')) {
      context.handle(
        _quantidadeBaseMeta,
        quantidadeBase.isAcceptableOrUnknown(
          data['quantidade_base']!,
          _quantidadeBaseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantidadeBaseMeta);
    }
    if (data.containsKey('custo_unitario_base')) {
      context.handle(
        _custoUnitarioBaseMeta,
        custoUnitarioBase.isAcceptableOrUnknown(
          data['custo_unitario_base']!,
          _custoUnitarioBaseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_custoUnitarioBaseMeta);
    }
    if (data.containsKey('data_compra')) {
      context.handle(
        _dataCompraMeta,
        dataCompra.isAcceptableOrUnknown(data['data_compra']!, _dataCompraMeta),
      );
    } else if (isInserting) {
      context.missing(_dataCompraMeta);
    }
    if (data.containsKey('observacoes')) {
      context.handle(
        _observacoesMeta,
        observacoes.isAcceptableOrUnknown(
          data['observacoes']!,
          _observacoesMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ComprasInsumo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ComprasInsumo(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      insumoId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}insumo_id'],
          )!,
      quantidadeCompra:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}quantidade_compra'],
          )!,
      unidadeCompra:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}unidade_compra'],
          )!,
      valorTotal:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}valor_total'],
          )!,
      quantidadeBase:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}quantidade_base'],
          )!,
      custoUnitarioBase:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}custo_unitario_base'],
          )!,
      dataCompra:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}data_compra'],
          )!,
      observacoes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observacoes'],
      ),
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
    );
  }

  @override
  $ComprasInsumosTable createAlias(String alias) {
    return $ComprasInsumosTable(attachedDatabase, alias);
  }
}

class ComprasInsumo extends DataClass implements Insertable<ComprasInsumo> {
  final int id;
  final int insumoId;
  final double quantidadeCompra;
  final String unidadeCompra;
  final double valorTotal;
  final double quantidadeBase;
  final double custoUnitarioBase;
  final DateTime dataCompra;
  final String? observacoes;
  final DateTime createdAt;
  const ComprasInsumo({
    required this.id,
    required this.insumoId,
    required this.quantidadeCompra,
    required this.unidadeCompra,
    required this.valorTotal,
    required this.quantidadeBase,
    required this.custoUnitarioBase,
    required this.dataCompra,
    this.observacoes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['insumo_id'] = Variable<int>(insumoId);
    map['quantidade_compra'] = Variable<double>(quantidadeCompra);
    map['unidade_compra'] = Variable<String>(unidadeCompra);
    map['valor_total'] = Variable<double>(valorTotal);
    map['quantidade_base'] = Variable<double>(quantidadeBase);
    map['custo_unitario_base'] = Variable<double>(custoUnitarioBase);
    map['data_compra'] = Variable<DateTime>(dataCompra);
    if (!nullToAbsent || observacoes != null) {
      map['observacoes'] = Variable<String>(observacoes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ComprasInsumosCompanion toCompanion(bool nullToAbsent) {
    return ComprasInsumosCompanion(
      id: Value(id),
      insumoId: Value(insumoId),
      quantidadeCompra: Value(quantidadeCompra),
      unidadeCompra: Value(unidadeCompra),
      valorTotal: Value(valorTotal),
      quantidadeBase: Value(quantidadeBase),
      custoUnitarioBase: Value(custoUnitarioBase),
      dataCompra: Value(dataCompra),
      observacoes:
          observacoes == null && nullToAbsent
              ? const Value.absent()
              : Value(observacoes),
      createdAt: Value(createdAt),
    );
  }

  factory ComprasInsumo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ComprasInsumo(
      id: serializer.fromJson<int>(json['id']),
      insumoId: serializer.fromJson<int>(json['insumoId']),
      quantidadeCompra: serializer.fromJson<double>(json['quantidadeCompra']),
      unidadeCompra: serializer.fromJson<String>(json['unidadeCompra']),
      valorTotal: serializer.fromJson<double>(json['valorTotal']),
      quantidadeBase: serializer.fromJson<double>(json['quantidadeBase']),
      custoUnitarioBase: serializer.fromJson<double>(json['custoUnitarioBase']),
      dataCompra: serializer.fromJson<DateTime>(json['dataCompra']),
      observacoes: serializer.fromJson<String?>(json['observacoes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'insumoId': serializer.toJson<int>(insumoId),
      'quantidadeCompra': serializer.toJson<double>(quantidadeCompra),
      'unidadeCompra': serializer.toJson<String>(unidadeCompra),
      'valorTotal': serializer.toJson<double>(valorTotal),
      'quantidadeBase': serializer.toJson<double>(quantidadeBase),
      'custoUnitarioBase': serializer.toJson<double>(custoUnitarioBase),
      'dataCompra': serializer.toJson<DateTime>(dataCompra),
      'observacoes': serializer.toJson<String?>(observacoes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ComprasInsumo copyWith({
    int? id,
    int? insumoId,
    double? quantidadeCompra,
    String? unidadeCompra,
    double? valorTotal,
    double? quantidadeBase,
    double? custoUnitarioBase,
    DateTime? dataCompra,
    Value<String?> observacoes = const Value.absent(),
    DateTime? createdAt,
  }) => ComprasInsumo(
    id: id ?? this.id,
    insumoId: insumoId ?? this.insumoId,
    quantidadeCompra: quantidadeCompra ?? this.quantidadeCompra,
    unidadeCompra: unidadeCompra ?? this.unidadeCompra,
    valorTotal: valorTotal ?? this.valorTotal,
    quantidadeBase: quantidadeBase ?? this.quantidadeBase,
    custoUnitarioBase: custoUnitarioBase ?? this.custoUnitarioBase,
    dataCompra: dataCompra ?? this.dataCompra,
    observacoes: observacoes.present ? observacoes.value : this.observacoes,
    createdAt: createdAt ?? this.createdAt,
  );
  ComprasInsumo copyWithCompanion(ComprasInsumosCompanion data) {
    return ComprasInsumo(
      id: data.id.present ? data.id.value : this.id,
      insumoId: data.insumoId.present ? data.insumoId.value : this.insumoId,
      quantidadeCompra:
          data.quantidadeCompra.present
              ? data.quantidadeCompra.value
              : this.quantidadeCompra,
      unidadeCompra:
          data.unidadeCompra.present
              ? data.unidadeCompra.value
              : this.unidadeCompra,
      valorTotal:
          data.valorTotal.present ? data.valorTotal.value : this.valorTotal,
      quantidadeBase:
          data.quantidadeBase.present
              ? data.quantidadeBase.value
              : this.quantidadeBase,
      custoUnitarioBase:
          data.custoUnitarioBase.present
              ? data.custoUnitarioBase.value
              : this.custoUnitarioBase,
      dataCompra:
          data.dataCompra.present ? data.dataCompra.value : this.dataCompra,
      observacoes:
          data.observacoes.present ? data.observacoes.value : this.observacoes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ComprasInsumo(')
          ..write('id: $id, ')
          ..write('insumoId: $insumoId, ')
          ..write('quantidadeCompra: $quantidadeCompra, ')
          ..write('unidadeCompra: $unidadeCompra, ')
          ..write('valorTotal: $valorTotal, ')
          ..write('quantidadeBase: $quantidadeBase, ')
          ..write('custoUnitarioBase: $custoUnitarioBase, ')
          ..write('dataCompra: $dataCompra, ')
          ..write('observacoes: $observacoes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    insumoId,
    quantidadeCompra,
    unidadeCompra,
    valorTotal,
    quantidadeBase,
    custoUnitarioBase,
    dataCompra,
    observacoes,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ComprasInsumo &&
          other.id == this.id &&
          other.insumoId == this.insumoId &&
          other.quantidadeCompra == this.quantidadeCompra &&
          other.unidadeCompra == this.unidadeCompra &&
          other.valorTotal == this.valorTotal &&
          other.quantidadeBase == this.quantidadeBase &&
          other.custoUnitarioBase == this.custoUnitarioBase &&
          other.dataCompra == this.dataCompra &&
          other.observacoes == this.observacoes &&
          other.createdAt == this.createdAt);
}

class ComprasInsumosCompanion extends UpdateCompanion<ComprasInsumo> {
  final Value<int> id;
  final Value<int> insumoId;
  final Value<double> quantidadeCompra;
  final Value<String> unidadeCompra;
  final Value<double> valorTotal;
  final Value<double> quantidadeBase;
  final Value<double> custoUnitarioBase;
  final Value<DateTime> dataCompra;
  final Value<String?> observacoes;
  final Value<DateTime> createdAt;
  const ComprasInsumosCompanion({
    this.id = const Value.absent(),
    this.insumoId = const Value.absent(),
    this.quantidadeCompra = const Value.absent(),
    this.unidadeCompra = const Value.absent(),
    this.valorTotal = const Value.absent(),
    this.quantidadeBase = const Value.absent(),
    this.custoUnitarioBase = const Value.absent(),
    this.dataCompra = const Value.absent(),
    this.observacoes = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ComprasInsumosCompanion.insert({
    this.id = const Value.absent(),
    required int insumoId,
    required double quantidadeCompra,
    required String unidadeCompra,
    required double valorTotal,
    required double quantidadeBase,
    required double custoUnitarioBase,
    required DateTime dataCompra,
    this.observacoes = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : insumoId = Value(insumoId),
       quantidadeCompra = Value(quantidadeCompra),
       unidadeCompra = Value(unidadeCompra),
       valorTotal = Value(valorTotal),
       quantidadeBase = Value(quantidadeBase),
       custoUnitarioBase = Value(custoUnitarioBase),
       dataCompra = Value(dataCompra);
  static Insertable<ComprasInsumo> custom({
    Expression<int>? id,
    Expression<int>? insumoId,
    Expression<double>? quantidadeCompra,
    Expression<String>? unidadeCompra,
    Expression<double>? valorTotal,
    Expression<double>? quantidadeBase,
    Expression<double>? custoUnitarioBase,
    Expression<DateTime>? dataCompra,
    Expression<String>? observacoes,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (insumoId != null) 'insumo_id': insumoId,
      if (quantidadeCompra != null) 'quantidade_compra': quantidadeCompra,
      if (unidadeCompra != null) 'unidade_compra': unidadeCompra,
      if (valorTotal != null) 'valor_total': valorTotal,
      if (quantidadeBase != null) 'quantidade_base': quantidadeBase,
      if (custoUnitarioBase != null) 'custo_unitario_base': custoUnitarioBase,
      if (dataCompra != null) 'data_compra': dataCompra,
      if (observacoes != null) 'observacoes': observacoes,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ComprasInsumosCompanion copyWith({
    Value<int>? id,
    Value<int>? insumoId,
    Value<double>? quantidadeCompra,
    Value<String>? unidadeCompra,
    Value<double>? valorTotal,
    Value<double>? quantidadeBase,
    Value<double>? custoUnitarioBase,
    Value<DateTime>? dataCompra,
    Value<String?>? observacoes,
    Value<DateTime>? createdAt,
  }) {
    return ComprasInsumosCompanion(
      id: id ?? this.id,
      insumoId: insumoId ?? this.insumoId,
      quantidadeCompra: quantidadeCompra ?? this.quantidadeCompra,
      unidadeCompra: unidadeCompra ?? this.unidadeCompra,
      valorTotal: valorTotal ?? this.valorTotal,
      quantidadeBase: quantidadeBase ?? this.quantidadeBase,
      custoUnitarioBase: custoUnitarioBase ?? this.custoUnitarioBase,
      dataCompra: dataCompra ?? this.dataCompra,
      observacoes: observacoes ?? this.observacoes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (insumoId.present) {
      map['insumo_id'] = Variable<int>(insumoId.value);
    }
    if (quantidadeCompra.present) {
      map['quantidade_compra'] = Variable<double>(quantidadeCompra.value);
    }
    if (unidadeCompra.present) {
      map['unidade_compra'] = Variable<String>(unidadeCompra.value);
    }
    if (valorTotal.present) {
      map['valor_total'] = Variable<double>(valorTotal.value);
    }
    if (quantidadeBase.present) {
      map['quantidade_base'] = Variable<double>(quantidadeBase.value);
    }
    if (custoUnitarioBase.present) {
      map['custo_unitario_base'] = Variable<double>(custoUnitarioBase.value);
    }
    if (dataCompra.present) {
      map['data_compra'] = Variable<DateTime>(dataCompra.value);
    }
    if (observacoes.present) {
      map['observacoes'] = Variable<String>(observacoes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ComprasInsumosCompanion(')
          ..write('id: $id, ')
          ..write('insumoId: $insumoId, ')
          ..write('quantidadeCompra: $quantidadeCompra, ')
          ..write('unidadeCompra: $unidadeCompra, ')
          ..write('valorTotal: $valorTotal, ')
          ..write('quantidadeBase: $quantidadeBase, ')
          ..write('custoUnitarioBase: $custoUnitarioBase, ')
          ..write('dataCompra: $dataCompra, ')
          ..write('observacoes: $observacoes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ProdutoInsumosTable extends ProdutoInsumos
    with TableInfo<$ProdutoInsumosTable, ProdutoInsumo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProdutoInsumosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _produtoIdMeta = const VerificationMeta(
    'produtoId',
  );
  @override
  late final GeneratedColumn<int> produtoId = GeneratedColumn<int>(
    'produto_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES produtos (id)',
    ),
  );
  static const VerificationMeta _insumoIdMeta = const VerificationMeta(
    'insumoId',
  );
  @override
  late final GeneratedColumn<int> insumoId = GeneratedColumn<int>(
    'insumo_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES insumos (id)',
    ),
  );
  static const VerificationMeta _quantidadeMeta = const VerificationMeta(
    'quantidade',
  );
  @override
  late final GeneratedColumn<double> quantidade = GeneratedColumn<double>(
    'quantidade',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    produtoId,
    insumoId,
    quantidade,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'produto_insumos';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProdutoInsumo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('produto_id')) {
      context.handle(
        _produtoIdMeta,
        produtoId.isAcceptableOrUnknown(data['produto_id']!, _produtoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_produtoIdMeta);
    }
    if (data.containsKey('insumo_id')) {
      context.handle(
        _insumoIdMeta,
        insumoId.isAcceptableOrUnknown(data['insumo_id']!, _insumoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_insumoIdMeta);
    }
    if (data.containsKey('quantidade')) {
      context.handle(
        _quantidadeMeta,
        quantidade.isAcceptableOrUnknown(data['quantidade']!, _quantidadeMeta),
      );
    } else if (isInserting) {
      context.missing(_quantidadeMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProdutoInsumo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProdutoInsumo(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      produtoId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}produto_id'],
          )!,
      insumoId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}insumo_id'],
          )!,
      quantidade:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}quantidade'],
          )!,
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $ProdutoInsumosTable createAlias(String alias) {
    return $ProdutoInsumosTable(attachedDatabase, alias);
  }
}

class ProdutoInsumo extends DataClass implements Insertable<ProdutoInsumo> {
  final int id;
  final int produtoId;
  final int insumoId;
  final double quantidade;
  final DateTime createdAt;
  final DateTime? updatedAt;
  const ProdutoInsumo({
    required this.id,
    required this.produtoId,
    required this.insumoId,
    required this.quantidade,
    required this.createdAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['produto_id'] = Variable<int>(produtoId);
    map['insumo_id'] = Variable<int>(insumoId);
    map['quantidade'] = Variable<double>(quantidade);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  ProdutoInsumosCompanion toCompanion(bool nullToAbsent) {
    return ProdutoInsumosCompanion(
      id: Value(id),
      produtoId: Value(produtoId),
      insumoId: Value(insumoId),
      quantidade: Value(quantidade),
      createdAt: Value(createdAt),
      updatedAt:
          updatedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(updatedAt),
    );
  }

  factory ProdutoInsumo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProdutoInsumo(
      id: serializer.fromJson<int>(json['id']),
      produtoId: serializer.fromJson<int>(json['produtoId']),
      insumoId: serializer.fromJson<int>(json['insumoId']),
      quantidade: serializer.fromJson<double>(json['quantidade']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'produtoId': serializer.toJson<int>(produtoId),
      'insumoId': serializer.toJson<int>(insumoId),
      'quantidade': serializer.toJson<double>(quantidade),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  ProdutoInsumo copyWith({
    int? id,
    int? produtoId,
    int? insumoId,
    double? quantidade,
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => ProdutoInsumo(
    id: id ?? this.id,
    produtoId: produtoId ?? this.produtoId,
    insumoId: insumoId ?? this.insumoId,
    quantidade: quantidade ?? this.quantidade,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  ProdutoInsumo copyWithCompanion(ProdutoInsumosCompanion data) {
    return ProdutoInsumo(
      id: data.id.present ? data.id.value : this.id,
      produtoId: data.produtoId.present ? data.produtoId.value : this.produtoId,
      insumoId: data.insumoId.present ? data.insumoId.value : this.insumoId,
      quantidade:
          data.quantidade.present ? data.quantidade.value : this.quantidade,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProdutoInsumo(')
          ..write('id: $id, ')
          ..write('produtoId: $produtoId, ')
          ..write('insumoId: $insumoId, ')
          ..write('quantidade: $quantidade, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, produtoId, insumoId, quantidade, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProdutoInsumo &&
          other.id == this.id &&
          other.produtoId == this.produtoId &&
          other.insumoId == this.insumoId &&
          other.quantidade == this.quantidade &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ProdutoInsumosCompanion extends UpdateCompanion<ProdutoInsumo> {
  final Value<int> id;
  final Value<int> produtoId;
  final Value<int> insumoId;
  final Value<double> quantidade;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  const ProdutoInsumosCompanion({
    this.id = const Value.absent(),
    this.produtoId = const Value.absent(),
    this.insumoId = const Value.absent(),
    this.quantidade = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ProdutoInsumosCompanion.insert({
    this.id = const Value.absent(),
    required int produtoId,
    required int insumoId,
    required double quantidade,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : produtoId = Value(produtoId),
       insumoId = Value(insumoId),
       quantidade = Value(quantidade);
  static Insertable<ProdutoInsumo> custom({
    Expression<int>? id,
    Expression<int>? produtoId,
    Expression<int>? insumoId,
    Expression<double>? quantidade,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (produtoId != null) 'produto_id': produtoId,
      if (insumoId != null) 'insumo_id': insumoId,
      if (quantidade != null) 'quantidade': quantidade,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ProdutoInsumosCompanion copyWith({
    Value<int>? id,
    Value<int>? produtoId,
    Value<int>? insumoId,
    Value<double>? quantidade,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
  }) {
    return ProdutoInsumosCompanion(
      id: id ?? this.id,
      produtoId: produtoId ?? this.produtoId,
      insumoId: insumoId ?? this.insumoId,
      quantidade: quantidade ?? this.quantidade,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (produtoId.present) {
      map['produto_id'] = Variable<int>(produtoId.value);
    }
    if (insumoId.present) {
      map['insumo_id'] = Variable<int>(insumoId.value);
    }
    if (quantidade.present) {
      map['quantidade'] = Variable<double>(quantidade.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProdutoInsumosCompanion(')
          ..write('id: $id, ')
          ..write('produtoId: $produtoId, ')
          ..write('insumoId: $insumoId, ')
          ..write('quantidade: $quantidade, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $DespesasTable extends Despesas with TableInfo<$DespesasTable, Despesa> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DespesasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<String> data = GeneratedColumn<String>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _diaOperacionalMeta = const VerificationMeta(
    'diaOperacional',
  );
  @override
  late final GeneratedColumn<String> diaOperacional = GeneratedColumn<String>(
    'dia_operacional',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descricaoMeta = const VerificationMeta(
    'descricao',
  );
  @override
  late final GeneratedColumn<String> descricao = GeneratedColumn<String>(
    'descricao',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<double> valor = GeneratedColumn<double>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _insumoIdMeta = const VerificationMeta(
    'insumoId',
  );
  @override
  late final GeneratedColumn<int> insumoId = GeneratedColumn<int>(
    'insumo_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES insumos (id)',
    ),
  );
  static const VerificationMeta _observacoesMeta = const VerificationMeta(
    'observacoes',
  );
  @override
  late final GeneratedColumn<String> observacoes = GeneratedColumn<String>(
    'observacoes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    data,
    diaOperacional,
    tipo,
    descricao,
    valor,
    insumoId,
    observacoes,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'despesas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Despesa> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    if (data.containsKey('dia_operacional')) {
      context.handle(
        _diaOperacionalMeta,
        diaOperacional.isAcceptableOrUnknown(
          data['dia_operacional']!,
          _diaOperacionalMeta,
        ),
      );
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('descricao')) {
      context.handle(
        _descricaoMeta,
        descricao.isAcceptableOrUnknown(data['descricao']!, _descricaoMeta),
      );
    } else if (isInserting) {
      context.missing(_descricaoMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    if (data.containsKey('insumo_id')) {
      context.handle(
        _insumoIdMeta,
        insumoId.isAcceptableOrUnknown(data['insumo_id']!, _insumoIdMeta),
      );
    }
    if (data.containsKey('observacoes')) {
      context.handle(
        _observacoesMeta,
        observacoes.isAcceptableOrUnknown(
          data['observacoes']!,
          _observacoesMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Despesa map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Despesa(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      data:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}data'],
          )!,
      diaOperacional:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}dia_operacional'],
          )!,
      tipo:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}tipo'],
          )!,
      descricao:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}descricao'],
          )!,
      valor:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}valor'],
          )!,
      insumoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}insumo_id'],
      ),
      observacoes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observacoes'],
      ),
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $DespesasTable createAlias(String alias) {
    return $DespesasTable(attachedDatabase, alias);
  }
}

class Despesa extends DataClass implements Insertable<Despesa> {
  final int id;
  final String data;
  final String diaOperacional;
  final String tipo;
  final String descricao;
  final double valor;
  final int? insumoId;
  final String? observacoes;
  final DateTime createdAt;
  final DateTime? updatedAt;
  const Despesa({
    required this.id,
    required this.data,
    required this.diaOperacional,
    required this.tipo,
    required this.descricao,
    required this.valor,
    this.insumoId,
    this.observacoes,
    required this.createdAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['data'] = Variable<String>(data);
    map['dia_operacional'] = Variable<String>(diaOperacional);
    map['tipo'] = Variable<String>(tipo);
    map['descricao'] = Variable<String>(descricao);
    map['valor'] = Variable<double>(valor);
    if (!nullToAbsent || insumoId != null) {
      map['insumo_id'] = Variable<int>(insumoId);
    }
    if (!nullToAbsent || observacoes != null) {
      map['observacoes'] = Variable<String>(observacoes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  DespesasCompanion toCompanion(bool nullToAbsent) {
    return DespesasCompanion(
      id: Value(id),
      data: Value(data),
      diaOperacional: Value(diaOperacional),
      tipo: Value(tipo),
      descricao: Value(descricao),
      valor: Value(valor),
      insumoId:
          insumoId == null && nullToAbsent
              ? const Value.absent()
              : Value(insumoId),
      observacoes:
          observacoes == null && nullToAbsent
              ? const Value.absent()
              : Value(observacoes),
      createdAt: Value(createdAt),
      updatedAt:
          updatedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(updatedAt),
    );
  }

  factory Despesa.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Despesa(
      id: serializer.fromJson<int>(json['id']),
      data: serializer.fromJson<String>(json['data']),
      diaOperacional: serializer.fromJson<String>(json['diaOperacional']),
      tipo: serializer.fromJson<String>(json['tipo']),
      descricao: serializer.fromJson<String>(json['descricao']),
      valor: serializer.fromJson<double>(json['valor']),
      insumoId: serializer.fromJson<int?>(json['insumoId']),
      observacoes: serializer.fromJson<String?>(json['observacoes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'data': serializer.toJson<String>(data),
      'diaOperacional': serializer.toJson<String>(diaOperacional),
      'tipo': serializer.toJson<String>(tipo),
      'descricao': serializer.toJson<String>(descricao),
      'valor': serializer.toJson<double>(valor),
      'insumoId': serializer.toJson<int?>(insumoId),
      'observacoes': serializer.toJson<String?>(observacoes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  Despesa copyWith({
    int? id,
    String? data,
    String? diaOperacional,
    String? tipo,
    String? descricao,
    double? valor,
    Value<int?> insumoId = const Value.absent(),
    Value<String?> observacoes = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => Despesa(
    id: id ?? this.id,
    data: data ?? this.data,
    diaOperacional: diaOperacional ?? this.diaOperacional,
    tipo: tipo ?? this.tipo,
    descricao: descricao ?? this.descricao,
    valor: valor ?? this.valor,
    insumoId: insumoId.present ? insumoId.value : this.insumoId,
    observacoes: observacoes.present ? observacoes.value : this.observacoes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  Despesa copyWithCompanion(DespesasCompanion data) {
    return Despesa(
      id: data.id.present ? data.id.value : this.id,
      data: data.data.present ? data.data.value : this.data,
      diaOperacional:
          data.diaOperacional.present
              ? data.diaOperacional.value
              : this.diaOperacional,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      descricao: data.descricao.present ? data.descricao.value : this.descricao,
      valor: data.valor.present ? data.valor.value : this.valor,
      insumoId: data.insumoId.present ? data.insumoId.value : this.insumoId,
      observacoes:
          data.observacoes.present ? data.observacoes.value : this.observacoes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Despesa(')
          ..write('id: $id, ')
          ..write('data: $data, ')
          ..write('diaOperacional: $diaOperacional, ')
          ..write('tipo: $tipo, ')
          ..write('descricao: $descricao, ')
          ..write('valor: $valor, ')
          ..write('insumoId: $insumoId, ')
          ..write('observacoes: $observacoes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    data,
    diaOperacional,
    tipo,
    descricao,
    valor,
    insumoId,
    observacoes,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Despesa &&
          other.id == this.id &&
          other.data == this.data &&
          other.diaOperacional == this.diaOperacional &&
          other.tipo == this.tipo &&
          other.descricao == this.descricao &&
          other.valor == this.valor &&
          other.insumoId == this.insumoId &&
          other.observacoes == this.observacoes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class DespesasCompanion extends UpdateCompanion<Despesa> {
  final Value<int> id;
  final Value<String> data;
  final Value<String> diaOperacional;
  final Value<String> tipo;
  final Value<String> descricao;
  final Value<double> valor;
  final Value<int?> insumoId;
  final Value<String?> observacoes;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  const DespesasCompanion({
    this.id = const Value.absent(),
    this.data = const Value.absent(),
    this.diaOperacional = const Value.absent(),
    this.tipo = const Value.absent(),
    this.descricao = const Value.absent(),
    this.valor = const Value.absent(),
    this.insumoId = const Value.absent(),
    this.observacoes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  DespesasCompanion.insert({
    this.id = const Value.absent(),
    required String data,
    this.diaOperacional = const Value.absent(),
    required String tipo,
    required String descricao,
    required double valor,
    this.insumoId = const Value.absent(),
    this.observacoes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : data = Value(data),
       tipo = Value(tipo),
       descricao = Value(descricao),
       valor = Value(valor);
  static Insertable<Despesa> custom({
    Expression<int>? id,
    Expression<String>? data,
    Expression<String>? diaOperacional,
    Expression<String>? tipo,
    Expression<String>? descricao,
    Expression<double>? valor,
    Expression<int>? insumoId,
    Expression<String>? observacoes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (data != null) 'data': data,
      if (diaOperacional != null) 'dia_operacional': diaOperacional,
      if (tipo != null) 'tipo': tipo,
      if (descricao != null) 'descricao': descricao,
      if (valor != null) 'valor': valor,
      if (insumoId != null) 'insumo_id': insumoId,
      if (observacoes != null) 'observacoes': observacoes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  DespesasCompanion copyWith({
    Value<int>? id,
    Value<String>? data,
    Value<String>? diaOperacional,
    Value<String>? tipo,
    Value<String>? descricao,
    Value<double>? valor,
    Value<int?>? insumoId,
    Value<String?>? observacoes,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
  }) {
    return DespesasCompanion(
      id: id ?? this.id,
      data: data ?? this.data,
      diaOperacional: diaOperacional ?? this.diaOperacional,
      tipo: tipo ?? this.tipo,
      descricao: descricao ?? this.descricao,
      valor: valor ?? this.valor,
      insumoId: insumoId ?? this.insumoId,
      observacoes: observacoes ?? this.observacoes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(data.value);
    }
    if (diaOperacional.present) {
      map['dia_operacional'] = Variable<String>(diaOperacional.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (descricao.present) {
      map['descricao'] = Variable<String>(descricao.value);
    }
    if (valor.present) {
      map['valor'] = Variable<double>(valor.value);
    }
    if (insumoId.present) {
      map['insumo_id'] = Variable<int>(insumoId.value);
    }
    if (observacoes.present) {
      map['observacoes'] = Variable<String>(observacoes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DespesasCompanion(')
          ..write('id: $id, ')
          ..write('data: $data, ')
          ..write('diaOperacional: $diaOperacional, ')
          ..write('tipo: $tipo, ')
          ..write('descricao: $descricao, ')
          ..write('valor: $valor, ')
          ..write('insumoId: $insumoId, ')
          ..write('observacoes: $observacoes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CategoriasTable categorias = $CategoriasTable(this);
  late final $ProdutosTable produtos = $ProdutosTable(this);
  late final $CardapiosTable cardapios = $CardapiosTable(this);
  late final $ItensCardapioTable itensCardapio = $ItensCardapioTable(this);
  late final $CaixaTable caixa = $CaixaTable(this);
  late final $PedidosTable pedidos = $PedidosTable(this);
  late final $ItensPedidoTable itensPedido = $ItensPedidoTable(this);
  late final $EstoqueTable estoque = $EstoqueTable(this);
  late final $MovimentacoesEstoqueTable movimentacoesEstoque =
      $MovimentacoesEstoqueTable(this);
  late final $LotesEstoqueTable lotesEstoque = $LotesEstoqueTable(this);
  late final $AlocacoesLotePedidoTable alocacoesLotePedido =
      $AlocacoesLotePedidoTable(this);
  late final $FechamentosCaixaTable fechamentosCaixa = $FechamentosCaixaTable(
    this,
  );
  late final $RelatoriosTable relatorios = $RelatoriosTable(this);
  late final $ConfiguracoesTable configuracoes = $ConfiguracoesTable(this);
  late final $HistoricoTable historico = $HistoricoTable(this);
  late final $UsuariosTable usuarios = $UsuariosTable(this);
  late final $KPIsTable kPIs = $KPIsTable(this);
  late final $InsumosTable insumos = $InsumosTable(this);
  late final $ComprasInsumosTable comprasInsumos = $ComprasInsumosTable(this);
  late final $ProdutoInsumosTable produtoInsumos = $ProdutoInsumosTable(this);
  late final $DespesasTable despesas = $DespesasTable(this);
  late final Index idxCardapiosDataUnique = Index(
    'idx_cardapios_data_unique',
    'CREATE UNIQUE INDEX idx_cardapios_data_unique ON cardapios (data)',
  );
  late final Index idxItensCardapioCardapioProdutoUnique = Index(
    'idx_itens_cardapio_cardapio_produto_unique',
    'CREATE UNIQUE INDEX idx_itens_cardapio_cardapio_produto_unique ON itens_cardapio (cardapio_id, produto_id)',
  );
  late final Index idxItensPedidoPedidoId = Index(
    'idx_itens_pedido_pedido_id',
    'CREATE INDEX idx_itens_pedido_pedido_id ON itens_pedido (pedido_id)',
  );
  late final Index idxMovimentacoesEstoqueProdutoId = Index(
    'idx_movimentacoes_estoque_produto_id',
    'CREATE INDEX idx_movimentacoes_estoque_produto_id ON movimentacoes_estoque (produto_id)',
  );
  late final Index idxLotesEstoqueProdutoDisponivel = Index(
    'idx_lotes_estoque_produto_disponivel',
    'CREATE INDEX idx_lotes_estoque_produto_disponivel ON lotes_estoque (produto_id, quantidade_disponivel, data_entrada)',
  );
  late final Index idxAlocacoesLoteItem = Index(
    'idx_alocacoes_lote_item',
    'CREATE INDEX idx_alocacoes_lote_item ON alocacoes_lote_pedido (item_pedido_id)',
  );
  late final Index idxAlocacoesLotePedido = Index(
    'idx_alocacoes_lote_pedido',
    'CREATE INDEX idx_alocacoes_lote_pedido ON alocacoes_lote_pedido (pedido_id)',
  );
  late final Index idxProdutoInsumosProdutoId = Index(
    'idx_produto_insumos_produto_id',
    'CREATE INDEX idx_produto_insumos_produto_id ON produto_insumos (produto_id)',
  );
  late final Index idxProdutoInsumoUnique = Index(
    'idx_produto_insumo_unique',
    'CREATE UNIQUE INDEX idx_produto_insumo_unique ON produto_insumos (produto_id, insumo_id)',
  );
  late final Index idxDespesasDiaOperacional = Index(
    'idx_despesas_dia_operacional',
    'CREATE INDEX idx_despesas_dia_operacional ON despesas (dia_operacional)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    categorias,
    produtos,
    cardapios,
    itensCardapio,
    caixa,
    pedidos,
    itensPedido,
    estoque,
    movimentacoesEstoque,
    lotesEstoque,
    alocacoesLotePedido,
    fechamentosCaixa,
    relatorios,
    configuracoes,
    historico,
    usuarios,
    kPIs,
    insumos,
    comprasInsumos,
    produtoInsumos,
    despesas,
    idxCardapiosDataUnique,
    idxItensCardapioCardapioProdutoUnique,
    idxItensPedidoPedidoId,
    idxMovimentacoesEstoqueProdutoId,
    idxLotesEstoqueProdutoDisponivel,
    idxAlocacoesLoteItem,
    idxAlocacoesLotePedido,
    idxProdutoInsumosProdutoId,
    idxProdutoInsumoUnique,
    idxDespesasDiaOperacional,
  ];
}

typedef $$CategoriasTableCreateCompanionBuilder =
    CategoriasCompanion Function({
      Value<int> id,
      required String nome,
      Value<String?> descricao,
      Value<double> precoPadrao,
      Value<bool> ativo,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
    });
typedef $$CategoriasTableUpdateCompanionBuilder =
    CategoriasCompanion Function({
      Value<int> id,
      Value<String> nome,
      Value<String?> descricao,
      Value<double> precoPadrao,
      Value<bool> ativo,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
    });

final class $$CategoriasTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriasTable, Categoria> {
  $$CategoriasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ProdutosTable, List<Produto>> _produtosRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.produtos,
    aliasName: $_aliasNameGenerator(db.categorias.id, db.produtos.categoriaId),
  );

  $$ProdutosTableProcessedTableManager get produtosRefs {
    final manager = $$ProdutosTableTableManager(
      $_db,
      $_db.produtos,
    ).filter((f) => f.categoriaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_produtosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriasTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get precoPadrao => $composableBuilder(
    column: $table.precoPadrao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ativo => $composableBuilder(
    column: $table.ativo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> produtosRefs(
    Expression<bool> Function($$ProdutosTableFilterComposer f) f,
  ) {
    final $$ProdutosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.categoriaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableFilterComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriasTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get precoPadrao => $composableBuilder(
    column: $table.precoPadrao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ativo => $composableBuilder(
    column: $table.ativo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriasTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get descricao =>
      $composableBuilder(column: $table.descricao, builder: (column) => column);

  GeneratedColumn<double> get precoPadrao => $composableBuilder(
    column: $table.precoPadrao,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get ativo =>
      $composableBuilder(column: $table.ativo, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> produtosRefs<T extends Object>(
    Expression<T> Function($$ProdutosTableAnnotationComposer a) f,
  ) {
    final $$ProdutosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.categoriaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableAnnotationComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriasTable,
          Categoria,
          $$CategoriasTableFilterComposer,
          $$CategoriasTableOrderingComposer,
          $$CategoriasTableAnnotationComposer,
          $$CategoriasTableCreateCompanionBuilder,
          $$CategoriasTableUpdateCompanionBuilder,
          (Categoria, $$CategoriasTableReferences),
          Categoria,
          PrefetchHooks Function({bool produtosRefs})
        > {
  $$CategoriasTableTableManager(_$AppDatabase db, $CategoriasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$CategoriasTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$CategoriasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$CategoriasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String?> descricao = const Value.absent(),
                Value<double> precoPadrao = const Value.absent(),
                Value<bool> ativo = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => CategoriasCompanion(
                id: id,
                nome: nome,
                descricao: descricao,
                precoPadrao: precoPadrao,
                ativo: ativo,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nome,
                Value<String?> descricao = const Value.absent(),
                Value<double> precoPadrao = const Value.absent(),
                Value<bool> ativo = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => CategoriasCompanion.insert(
                id: id,
                nome: nome,
                descricao: descricao,
                precoPadrao: precoPadrao,
                ativo: ativo,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          $$CategoriasTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({produtosRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (produtosRefs) db.produtos],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (produtosRefs)
                    await $_getPrefetchedData<
                      Categoria,
                      $CategoriasTable,
                      Produto
                    >(
                      currentTable: table,
                      referencedTable: $$CategoriasTableReferences
                          ._produtosRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$CategoriasTableReferences(
                                db,
                                table,
                                p0,
                              ).produtosRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.categoriaId == item.id,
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

typedef $$CategoriasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriasTable,
      Categoria,
      $$CategoriasTableFilterComposer,
      $$CategoriasTableOrderingComposer,
      $$CategoriasTableAnnotationComposer,
      $$CategoriasTableCreateCompanionBuilder,
      $$CategoriasTableUpdateCompanionBuilder,
      (Categoria, $$CategoriasTableReferences),
      Categoria,
      PrefetchHooks Function({bool produtosRefs})
    >;
typedef $$ProdutosTableCreateCompanionBuilder =
    ProdutosCompanion Function({
      Value<int> id,
      required String nome,
      Value<String?> descricao,
      required int categoriaId,
      required double preco,
      Value<double> precoCusto,
      Value<double> markupPercentual,
      Value<double> rendimentoLote,
      required String tipo,
      Value<bool> ativo,
      Value<bool> controlaEstoque,
      Value<String?> observacoes,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
    });
typedef $$ProdutosTableUpdateCompanionBuilder =
    ProdutosCompanion Function({
      Value<int> id,
      Value<String> nome,
      Value<String?> descricao,
      Value<int> categoriaId,
      Value<double> preco,
      Value<double> precoCusto,
      Value<double> markupPercentual,
      Value<double> rendimentoLote,
      Value<String> tipo,
      Value<bool> ativo,
      Value<bool> controlaEstoque,
      Value<String?> observacoes,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
    });

final class $$ProdutosTableReferences
    extends BaseReferences<_$AppDatabase, $ProdutosTable, Produto> {
  $$ProdutosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CategoriasTable _categoriaIdTable(_$AppDatabase db) =>
      db.categorias.createAlias(
        $_aliasNameGenerator(db.produtos.categoriaId, db.categorias.id),
      );

  $$CategoriasTableProcessedTableManager get categoriaId {
    final $_column = $_itemColumn<int>('categoria_id')!;

    final manager = $$CategoriasTableTableManager(
      $_db,
      $_db.categorias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoriaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ItensCardapioTable, List<ItensCardapioData>>
  _itensCardapioRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.itensCardapio,
    aliasName: $_aliasNameGenerator(db.produtos.id, db.itensCardapio.produtoId),
  );

  $$ItensCardapioTableProcessedTableManager get itensCardapioRefs {
    final manager = $$ItensCardapioTableTableManager(
      $_db,
      $_db.itensCardapio,
    ).filter((f) => f.produtoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_itensCardapioRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ItensPedidoTable, List<ItensPedidoData>>
  _itensPedidoRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.itensPedido,
    aliasName: $_aliasNameGenerator(db.produtos.id, db.itensPedido.produtoId),
  );

  $$ItensPedidoTableProcessedTableManager get itensPedidoRefs {
    final manager = $$ItensPedidoTableTableManager(
      $_db,
      $_db.itensPedido,
    ).filter((f) => f.produtoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_itensPedidoRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EstoqueTable, List<EstoqueData>>
  _estoqueRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.estoque,
    aliasName: $_aliasNameGenerator(db.produtos.id, db.estoque.produtoId),
  );

  $$EstoqueTableProcessedTableManager get estoqueRefs {
    final manager = $$EstoqueTableTableManager(
      $_db,
      $_db.estoque,
    ).filter((f) => f.produtoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_estoqueRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $MovimentacoesEstoqueTable,
    List<MovimentacoesEstoqueData>
  >
  _movimentacoesEstoqueRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.movimentacoesEstoque,
        aliasName: $_aliasNameGenerator(
          db.produtos.id,
          db.movimentacoesEstoque.produtoId,
        ),
      );

  $$MovimentacoesEstoqueTableProcessedTableManager
  get movimentacoesEstoqueRefs {
    final manager = $$MovimentacoesEstoqueTableTableManager(
      $_db,
      $_db.movimentacoesEstoque,
    ).filter((f) => f.produtoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _movimentacoesEstoqueRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LotesEstoqueTable, List<LotesEstoqueData>>
  _lotesEstoqueRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.lotesEstoque,
    aliasName: $_aliasNameGenerator(db.produtos.id, db.lotesEstoque.produtoId),
  );

  $$LotesEstoqueTableProcessedTableManager get lotesEstoqueRefs {
    final manager = $$LotesEstoqueTableTableManager(
      $_db,
      $_db.lotesEstoque,
    ).filter((f) => f.produtoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_lotesEstoqueRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $AlocacoesLotePedidoTable,
    List<AlocacoesLotePedidoData>
  >
  _alocacoesLotePedidoRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.alocacoesLotePedido,
        aliasName: $_aliasNameGenerator(
          db.produtos.id,
          db.alocacoesLotePedido.produtoId,
        ),
      );

  $$AlocacoesLotePedidoTableProcessedTableManager get alocacoesLotePedidoRefs {
    final manager = $$AlocacoesLotePedidoTableTableManager(
      $_db,
      $_db.alocacoesLotePedido,
    ).filter((f) => f.produtoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _alocacoesLotePedidoRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ProdutoInsumosTable, List<ProdutoInsumo>>
  _produtoInsumosRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.produtoInsumos,
    aliasName: $_aliasNameGenerator(
      db.produtos.id,
      db.produtoInsumos.produtoId,
    ),
  );

  $$ProdutoInsumosTableProcessedTableManager get produtoInsumosRefs {
    final manager = $$ProdutoInsumosTableTableManager(
      $_db,
      $_db.produtoInsumos,
    ).filter((f) => f.produtoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_produtoInsumosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProdutosTableFilterComposer
    extends Composer<_$AppDatabase, $ProdutosTable> {
  $$ProdutosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get preco => $composableBuilder(
    column: $table.preco,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get precoCusto => $composableBuilder(
    column: $table.precoCusto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get markupPercentual => $composableBuilder(
    column: $table.markupPercentual,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rendimentoLote => $composableBuilder(
    column: $table.rendimentoLote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ativo => $composableBuilder(
    column: $table.ativo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get controlaEstoque => $composableBuilder(
    column: $table.controlaEstoque,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get observacoes => $composableBuilder(
    column: $table.observacoes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CategoriasTableFilterComposer get categoriaId {
    final $$CategoriasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableFilterComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> itensCardapioRefs(
    Expression<bool> Function($$ItensCardapioTableFilterComposer f) f,
  ) {
    final $$ItensCardapioTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itensCardapio,
      getReferencedColumn: (t) => t.produtoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensCardapioTableFilterComposer(
            $db: $db,
            $table: $db.itensCardapio,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> itensPedidoRefs(
    Expression<bool> Function($$ItensPedidoTableFilterComposer f) f,
  ) {
    final $$ItensPedidoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itensPedido,
      getReferencedColumn: (t) => t.produtoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensPedidoTableFilterComposer(
            $db: $db,
            $table: $db.itensPedido,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> estoqueRefs(
    Expression<bool> Function($$EstoqueTableFilterComposer f) f,
  ) {
    final $$EstoqueTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.estoque,
      getReferencedColumn: (t) => t.produtoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EstoqueTableFilterComposer(
            $db: $db,
            $table: $db.estoque,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> movimentacoesEstoqueRefs(
    Expression<bool> Function($$MovimentacoesEstoqueTableFilterComposer f) f,
  ) {
    final $$MovimentacoesEstoqueTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimentacoesEstoque,
      getReferencedColumn: (t) => t.produtoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovimentacoesEstoqueTableFilterComposer(
            $db: $db,
            $table: $db.movimentacoesEstoque,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> lotesEstoqueRefs(
    Expression<bool> Function($$LotesEstoqueTableFilterComposer f) f,
  ) {
    final $$LotesEstoqueTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lotesEstoque,
      getReferencedColumn: (t) => t.produtoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LotesEstoqueTableFilterComposer(
            $db: $db,
            $table: $db.lotesEstoque,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> alocacoesLotePedidoRefs(
    Expression<bool> Function($$AlocacoesLotePedidoTableFilterComposer f) f,
  ) {
    final $$AlocacoesLotePedidoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.alocacoesLotePedido,
      getReferencedColumn: (t) => t.produtoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlocacoesLotePedidoTableFilterComposer(
            $db: $db,
            $table: $db.alocacoesLotePedido,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> produtoInsumosRefs(
    Expression<bool> Function($$ProdutoInsumosTableFilterComposer f) f,
  ) {
    final $$ProdutoInsumosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.produtoInsumos,
      getReferencedColumn: (t) => t.produtoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutoInsumosTableFilterComposer(
            $db: $db,
            $table: $db.produtoInsumos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProdutosTableOrderingComposer
    extends Composer<_$AppDatabase, $ProdutosTable> {
  $$ProdutosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get preco => $composableBuilder(
    column: $table.preco,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get precoCusto => $composableBuilder(
    column: $table.precoCusto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get markupPercentual => $composableBuilder(
    column: $table.markupPercentual,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rendimentoLote => $composableBuilder(
    column: $table.rendimentoLote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ativo => $composableBuilder(
    column: $table.ativo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get controlaEstoque => $composableBuilder(
    column: $table.controlaEstoque,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get observacoes => $composableBuilder(
    column: $table.observacoes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriasTableOrderingComposer get categoriaId {
    final $$CategoriasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableOrderingComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProdutosTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProdutosTable> {
  $$ProdutosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get descricao =>
      $composableBuilder(column: $table.descricao, builder: (column) => column);

  GeneratedColumn<double> get preco =>
      $composableBuilder(column: $table.preco, builder: (column) => column);

  GeneratedColumn<double> get precoCusto => $composableBuilder(
    column: $table.precoCusto,
    builder: (column) => column,
  );

  GeneratedColumn<double> get markupPercentual => $composableBuilder(
    column: $table.markupPercentual,
    builder: (column) => column,
  );

  GeneratedColumn<double> get rendimentoLote => $composableBuilder(
    column: $table.rendimentoLote,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<bool> get ativo =>
      $composableBuilder(column: $table.ativo, builder: (column) => column);

  GeneratedColumn<bool> get controlaEstoque => $composableBuilder(
    column: $table.controlaEstoque,
    builder: (column) => column,
  );

  GeneratedColumn<String> get observacoes => $composableBuilder(
    column: $table.observacoes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CategoriasTableAnnotationComposer get categoriaId {
    final $$CategoriasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableAnnotationComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> itensCardapioRefs<T extends Object>(
    Expression<T> Function($$ItensCardapioTableAnnotationComposer a) f,
  ) {
    final $$ItensCardapioTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itensCardapio,
      getReferencedColumn: (t) => t.produtoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensCardapioTableAnnotationComposer(
            $db: $db,
            $table: $db.itensCardapio,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> itensPedidoRefs<T extends Object>(
    Expression<T> Function($$ItensPedidoTableAnnotationComposer a) f,
  ) {
    final $$ItensPedidoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itensPedido,
      getReferencedColumn: (t) => t.produtoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensPedidoTableAnnotationComposer(
            $db: $db,
            $table: $db.itensPedido,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> estoqueRefs<T extends Object>(
    Expression<T> Function($$EstoqueTableAnnotationComposer a) f,
  ) {
    final $$EstoqueTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.estoque,
      getReferencedColumn: (t) => t.produtoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EstoqueTableAnnotationComposer(
            $db: $db,
            $table: $db.estoque,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> movimentacoesEstoqueRefs<T extends Object>(
    Expression<T> Function($$MovimentacoesEstoqueTableAnnotationComposer a) f,
  ) {
    final $$MovimentacoesEstoqueTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.movimentacoesEstoque,
          getReferencedColumn: (t) => t.produtoId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MovimentacoesEstoqueTableAnnotationComposer(
                $db: $db,
                $table: $db.movimentacoesEstoque,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> lotesEstoqueRefs<T extends Object>(
    Expression<T> Function($$LotesEstoqueTableAnnotationComposer a) f,
  ) {
    final $$LotesEstoqueTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lotesEstoque,
      getReferencedColumn: (t) => t.produtoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LotesEstoqueTableAnnotationComposer(
            $db: $db,
            $table: $db.lotesEstoque,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> alocacoesLotePedidoRefs<T extends Object>(
    Expression<T> Function($$AlocacoesLotePedidoTableAnnotationComposer a) f,
  ) {
    final $$AlocacoesLotePedidoTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.alocacoesLotePedido,
          getReferencedColumn: (t) => t.produtoId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AlocacoesLotePedidoTableAnnotationComposer(
                $db: $db,
                $table: $db.alocacoesLotePedido,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> produtoInsumosRefs<T extends Object>(
    Expression<T> Function($$ProdutoInsumosTableAnnotationComposer a) f,
  ) {
    final $$ProdutoInsumosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.produtoInsumos,
      getReferencedColumn: (t) => t.produtoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutoInsumosTableAnnotationComposer(
            $db: $db,
            $table: $db.produtoInsumos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProdutosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProdutosTable,
          Produto,
          $$ProdutosTableFilterComposer,
          $$ProdutosTableOrderingComposer,
          $$ProdutosTableAnnotationComposer,
          $$ProdutosTableCreateCompanionBuilder,
          $$ProdutosTableUpdateCompanionBuilder,
          (Produto, $$ProdutosTableReferences),
          Produto,
          PrefetchHooks Function({
            bool categoriaId,
            bool itensCardapioRefs,
            bool itensPedidoRefs,
            bool estoqueRefs,
            bool movimentacoesEstoqueRefs,
            bool lotesEstoqueRefs,
            bool alocacoesLotePedidoRefs,
            bool produtoInsumosRefs,
          })
        > {
  $$ProdutosTableTableManager(_$AppDatabase db, $ProdutosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$ProdutosTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$ProdutosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$ProdutosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String?> descricao = const Value.absent(),
                Value<int> categoriaId = const Value.absent(),
                Value<double> preco = const Value.absent(),
                Value<double> precoCusto = const Value.absent(),
                Value<double> markupPercentual = const Value.absent(),
                Value<double> rendimentoLote = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<bool> ativo = const Value.absent(),
                Value<bool> controlaEstoque = const Value.absent(),
                Value<String?> observacoes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => ProdutosCompanion(
                id: id,
                nome: nome,
                descricao: descricao,
                categoriaId: categoriaId,
                preco: preco,
                precoCusto: precoCusto,
                markupPercentual: markupPercentual,
                rendimentoLote: rendimentoLote,
                tipo: tipo,
                ativo: ativo,
                controlaEstoque: controlaEstoque,
                observacoes: observacoes,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nome,
                Value<String?> descricao = const Value.absent(),
                required int categoriaId,
                required double preco,
                Value<double> precoCusto = const Value.absent(),
                Value<double> markupPercentual = const Value.absent(),
                Value<double> rendimentoLote = const Value.absent(),
                required String tipo,
                Value<bool> ativo = const Value.absent(),
                Value<bool> controlaEstoque = const Value.absent(),
                Value<String?> observacoes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => ProdutosCompanion.insert(
                id: id,
                nome: nome,
                descricao: descricao,
                categoriaId: categoriaId,
                preco: preco,
                precoCusto: precoCusto,
                markupPercentual: markupPercentual,
                rendimentoLote: rendimentoLote,
                tipo: tipo,
                ativo: ativo,
                controlaEstoque: controlaEstoque,
                observacoes: observacoes,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          $$ProdutosTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({
            categoriaId = false,
            itensCardapioRefs = false,
            itensPedidoRefs = false,
            estoqueRefs = false,
            movimentacoesEstoqueRefs = false,
            lotesEstoqueRefs = false,
            alocacoesLotePedidoRefs = false,
            produtoInsumosRefs = false,
          }) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (itensCardapioRefs) db.itensCardapio,
                if (itensPedidoRefs) db.itensPedido,
                if (estoqueRefs) db.estoque,
                if (movimentacoesEstoqueRefs) db.movimentacoesEstoque,
                if (lotesEstoqueRefs) db.lotesEstoque,
                if (alocacoesLotePedidoRefs) db.alocacoesLotePedido,
                if (produtoInsumosRefs) db.produtoInsumos,
              ],
              addJoins: <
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
                if (categoriaId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoriaId,
                            referencedTable: $$ProdutosTableReferences
                                ._categoriaIdTable(db),
                            referencedColumn:
                                $$ProdutosTableReferences
                                    ._categoriaIdTable(db)
                                    .id,
                          )
                          as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (itensCardapioRefs)
                    await $_getPrefetchedData<
                      Produto,
                      $ProdutosTable,
                      ItensCardapioData
                    >(
                      currentTable: table,
                      referencedTable: $$ProdutosTableReferences
                          ._itensCardapioRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$ProdutosTableReferences(
                                db,
                                table,
                                p0,
                              ).itensCardapioRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.produtoId == item.id,
                          ),
                      typedResults: items,
                    ),
                  if (itensPedidoRefs)
                    await $_getPrefetchedData<
                      Produto,
                      $ProdutosTable,
                      ItensPedidoData
                    >(
                      currentTable: table,
                      referencedTable: $$ProdutosTableReferences
                          ._itensPedidoRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$ProdutosTableReferences(
                                db,
                                table,
                                p0,
                              ).itensPedidoRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.produtoId == item.id,
                          ),
                      typedResults: items,
                    ),
                  if (estoqueRefs)
                    await $_getPrefetchedData<
                      Produto,
                      $ProdutosTable,
                      EstoqueData
                    >(
                      currentTable: table,
                      referencedTable: $$ProdutosTableReferences
                          ._estoqueRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$ProdutosTableReferences(
                                db,
                                table,
                                p0,
                              ).estoqueRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.produtoId == item.id,
                          ),
                      typedResults: items,
                    ),
                  if (movimentacoesEstoqueRefs)
                    await $_getPrefetchedData<
                      Produto,
                      $ProdutosTable,
                      MovimentacoesEstoqueData
                    >(
                      currentTable: table,
                      referencedTable: $$ProdutosTableReferences
                          ._movimentacoesEstoqueRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$ProdutosTableReferences(
                                db,
                                table,
                                p0,
                              ).movimentacoesEstoqueRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.produtoId == item.id,
                          ),
                      typedResults: items,
                    ),
                  if (lotesEstoqueRefs)
                    await $_getPrefetchedData<
                      Produto,
                      $ProdutosTable,
                      LotesEstoqueData
                    >(
                      currentTable: table,
                      referencedTable: $$ProdutosTableReferences
                          ._lotesEstoqueRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$ProdutosTableReferences(
                                db,
                                table,
                                p0,
                              ).lotesEstoqueRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.produtoId == item.id,
                          ),
                      typedResults: items,
                    ),
                  if (alocacoesLotePedidoRefs)
                    await $_getPrefetchedData<
                      Produto,
                      $ProdutosTable,
                      AlocacoesLotePedidoData
                    >(
                      currentTable: table,
                      referencedTable: $$ProdutosTableReferences
                          ._alocacoesLotePedidoRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$ProdutosTableReferences(
                                db,
                                table,
                                p0,
                              ).alocacoesLotePedidoRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.produtoId == item.id,
                          ),
                      typedResults: items,
                    ),
                  if (produtoInsumosRefs)
                    await $_getPrefetchedData<
                      Produto,
                      $ProdutosTable,
                      ProdutoInsumo
                    >(
                      currentTable: table,
                      referencedTable: $$ProdutosTableReferences
                          ._produtoInsumosRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$ProdutosTableReferences(
                                db,
                                table,
                                p0,
                              ).produtoInsumosRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.produtoId == item.id,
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

typedef $$ProdutosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProdutosTable,
      Produto,
      $$ProdutosTableFilterComposer,
      $$ProdutosTableOrderingComposer,
      $$ProdutosTableAnnotationComposer,
      $$ProdutosTableCreateCompanionBuilder,
      $$ProdutosTableUpdateCompanionBuilder,
      (Produto, $$ProdutosTableReferences),
      Produto,
      PrefetchHooks Function({
        bool categoriaId,
        bool itensCardapioRefs,
        bool itensPedidoRefs,
        bool estoqueRefs,
        bool movimentacoesEstoqueRefs,
        bool lotesEstoqueRefs,
        bool alocacoesLotePedidoRefs,
        bool produtoInsumosRefs,
      })
    >;
typedef $$CardapiosTableCreateCompanionBuilder =
    CardapiosCompanion Function({
      Value<int> id,
      required String nome,
      required String data,
      Value<bool> ativo,
      Value<bool> arquivado,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
    });
typedef $$CardapiosTableUpdateCompanionBuilder =
    CardapiosCompanion Function({
      Value<int> id,
      Value<String> nome,
      Value<String> data,
      Value<bool> ativo,
      Value<bool> arquivado,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
    });

final class $$CardapiosTableReferences
    extends BaseReferences<_$AppDatabase, $CardapiosTable, Cardapio> {
  $$CardapiosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ItensCardapioTable, List<ItensCardapioData>>
  _itensCardapioRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.itensCardapio,
    aliasName: $_aliasNameGenerator(
      db.cardapios.id,
      db.itensCardapio.cardapioId,
    ),
  );

  $$ItensCardapioTableProcessedTableManager get itensCardapioRefs {
    final manager = $$ItensCardapioTableTableManager(
      $_db,
      $_db.itensCardapio,
    ).filter((f) => f.cardapioId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_itensCardapioRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CardapiosTableFilterComposer
    extends Composer<_$AppDatabase, $CardapiosTable> {
  $$CardapiosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ativo => $composableBuilder(
    column: $table.ativo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get arquivado => $composableBuilder(
    column: $table.arquivado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> itensCardapioRefs(
    Expression<bool> Function($$ItensCardapioTableFilterComposer f) f,
  ) {
    final $$ItensCardapioTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itensCardapio,
      getReferencedColumn: (t) => t.cardapioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensCardapioTableFilterComposer(
            $db: $db,
            $table: $db.itensCardapio,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CardapiosTableOrderingComposer
    extends Composer<_$AppDatabase, $CardapiosTable> {
  $$CardapiosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ativo => $composableBuilder(
    column: $table.ativo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get arquivado => $composableBuilder(
    column: $table.arquivado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CardapiosTableAnnotationComposer
    extends Composer<_$AppDatabase, $CardapiosTable> {
  $$CardapiosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  GeneratedColumn<bool> get ativo =>
      $composableBuilder(column: $table.ativo, builder: (column) => column);

  GeneratedColumn<bool> get arquivado =>
      $composableBuilder(column: $table.arquivado, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> itensCardapioRefs<T extends Object>(
    Expression<T> Function($$ItensCardapioTableAnnotationComposer a) f,
  ) {
    final $$ItensCardapioTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itensCardapio,
      getReferencedColumn: (t) => t.cardapioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensCardapioTableAnnotationComposer(
            $db: $db,
            $table: $db.itensCardapio,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CardapiosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CardapiosTable,
          Cardapio,
          $$CardapiosTableFilterComposer,
          $$CardapiosTableOrderingComposer,
          $$CardapiosTableAnnotationComposer,
          $$CardapiosTableCreateCompanionBuilder,
          $$CardapiosTableUpdateCompanionBuilder,
          (Cardapio, $$CardapiosTableReferences),
          Cardapio,
          PrefetchHooks Function({bool itensCardapioRefs})
        > {
  $$CardapiosTableTableManager(_$AppDatabase db, $CardapiosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$CardapiosTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$CardapiosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$CardapiosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String> data = const Value.absent(),
                Value<bool> ativo = const Value.absent(),
                Value<bool> arquivado = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => CardapiosCompanion(
                id: id,
                nome: nome,
                data: data,
                ativo: ativo,
                arquivado: arquivado,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nome,
                required String data,
                Value<bool> ativo = const Value.absent(),
                Value<bool> arquivado = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => CardapiosCompanion.insert(
                id: id,
                nome: nome,
                data: data,
                ativo: ativo,
                arquivado: arquivado,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          $$CardapiosTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({itensCardapioRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (itensCardapioRefs) db.itensCardapio,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (itensCardapioRefs)
                    await $_getPrefetchedData<
                      Cardapio,
                      $CardapiosTable,
                      ItensCardapioData
                    >(
                      currentTable: table,
                      referencedTable: $$CardapiosTableReferences
                          ._itensCardapioRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$CardapiosTableReferences(
                                db,
                                table,
                                p0,
                              ).itensCardapioRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.cardapioId == item.id,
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

typedef $$CardapiosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CardapiosTable,
      Cardapio,
      $$CardapiosTableFilterComposer,
      $$CardapiosTableOrderingComposer,
      $$CardapiosTableAnnotationComposer,
      $$CardapiosTableCreateCompanionBuilder,
      $$CardapiosTableUpdateCompanionBuilder,
      (Cardapio, $$CardapiosTableReferences),
      Cardapio,
      PrefetchHooks Function({bool itensCardapioRefs})
    >;
typedef $$ItensCardapioTableCreateCompanionBuilder =
    ItensCardapioCompanion Function({
      Value<int> id,
      required int cardapioId,
      required int produtoId,
      required double quantidadeDisponivel,
      required double preco,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
    });
typedef $$ItensCardapioTableUpdateCompanionBuilder =
    ItensCardapioCompanion Function({
      Value<int> id,
      Value<int> cardapioId,
      Value<int> produtoId,
      Value<double> quantidadeDisponivel,
      Value<double> preco,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
    });

final class $$ItensCardapioTableReferences
    extends
        BaseReferences<_$AppDatabase, $ItensCardapioTable, ItensCardapioData> {
  $$ItensCardapioTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CardapiosTable _cardapioIdTable(_$AppDatabase db) =>
      db.cardapios.createAlias(
        $_aliasNameGenerator(db.itensCardapio.cardapioId, db.cardapios.id),
      );

  $$CardapiosTableProcessedTableManager get cardapioId {
    final $_column = $_itemColumn<int>('cardapio_id')!;

    final manager = $$CardapiosTableTableManager(
      $_db,
      $_db.cardapios,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cardapioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProdutosTable _produtoIdTable(_$AppDatabase db) =>
      db.produtos.createAlias(
        $_aliasNameGenerator(db.itensCardapio.produtoId, db.produtos.id),
      );

  $$ProdutosTableProcessedTableManager get produtoId {
    final $_column = $_itemColumn<int>('produto_id')!;

    final manager = $$ProdutosTableTableManager(
      $_db,
      $_db.produtos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_produtoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ItensCardapioTableFilterComposer
    extends Composer<_$AppDatabase, $ItensCardapioTable> {
  $$ItensCardapioTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantidadeDisponivel => $composableBuilder(
    column: $table.quantidadeDisponivel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get preco => $composableBuilder(
    column: $table.preco,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CardapiosTableFilterComposer get cardapioId {
    final $$CardapiosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardapioId,
      referencedTable: $db.cardapios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardapiosTableFilterComposer(
            $db: $db,
            $table: $db.cardapios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProdutosTableFilterComposer get produtoId {
    final $$ProdutosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produtoId,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableFilterComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItensCardapioTableOrderingComposer
    extends Composer<_$AppDatabase, $ItensCardapioTable> {
  $$ItensCardapioTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantidadeDisponivel => $composableBuilder(
    column: $table.quantidadeDisponivel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get preco => $composableBuilder(
    column: $table.preco,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CardapiosTableOrderingComposer get cardapioId {
    final $$CardapiosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardapioId,
      referencedTable: $db.cardapios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardapiosTableOrderingComposer(
            $db: $db,
            $table: $db.cardapios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProdutosTableOrderingComposer get produtoId {
    final $$ProdutosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produtoId,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableOrderingComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItensCardapioTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItensCardapioTable> {
  $$ItensCardapioTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get quantidadeDisponivel => $composableBuilder(
    column: $table.quantidadeDisponivel,
    builder: (column) => column,
  );

  GeneratedColumn<double> get preco =>
      $composableBuilder(column: $table.preco, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CardapiosTableAnnotationComposer get cardapioId {
    final $$CardapiosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardapioId,
      referencedTable: $db.cardapios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardapiosTableAnnotationComposer(
            $db: $db,
            $table: $db.cardapios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProdutosTableAnnotationComposer get produtoId {
    final $$ProdutosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produtoId,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableAnnotationComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItensCardapioTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItensCardapioTable,
          ItensCardapioData,
          $$ItensCardapioTableFilterComposer,
          $$ItensCardapioTableOrderingComposer,
          $$ItensCardapioTableAnnotationComposer,
          $$ItensCardapioTableCreateCompanionBuilder,
          $$ItensCardapioTableUpdateCompanionBuilder,
          (ItensCardapioData, $$ItensCardapioTableReferences),
          ItensCardapioData,
          PrefetchHooks Function({bool cardapioId, bool produtoId})
        > {
  $$ItensCardapioTableTableManager(_$AppDatabase db, $ItensCardapioTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$ItensCardapioTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () =>
                  $$ItensCardapioTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$ItensCardapioTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> cardapioId = const Value.absent(),
                Value<int> produtoId = const Value.absent(),
                Value<double> quantidadeDisponivel = const Value.absent(),
                Value<double> preco = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => ItensCardapioCompanion(
                id: id,
                cardapioId: cardapioId,
                produtoId: produtoId,
                quantidadeDisponivel: quantidadeDisponivel,
                preco: preco,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int cardapioId,
                required int produtoId,
                required double quantidadeDisponivel,
                required double preco,
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => ItensCardapioCompanion.insert(
                id: id,
                cardapioId: cardapioId,
                produtoId: produtoId,
                quantidadeDisponivel: quantidadeDisponivel,
                preco: preco,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          $$ItensCardapioTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({cardapioId = false, produtoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                if (cardapioId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.cardapioId,
                            referencedTable: $$ItensCardapioTableReferences
                                ._cardapioIdTable(db),
                            referencedColumn:
                                $$ItensCardapioTableReferences
                                    ._cardapioIdTable(db)
                                    .id,
                          )
                          as T;
                }
                if (produtoId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.produtoId,
                            referencedTable: $$ItensCardapioTableReferences
                                ._produtoIdTable(db),
                            referencedColumn:
                                $$ItensCardapioTableReferences
                                    ._produtoIdTable(db)
                                    .id,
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

typedef $$ItensCardapioTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItensCardapioTable,
      ItensCardapioData,
      $$ItensCardapioTableFilterComposer,
      $$ItensCardapioTableOrderingComposer,
      $$ItensCardapioTableAnnotationComposer,
      $$ItensCardapioTableCreateCompanionBuilder,
      $$ItensCardapioTableUpdateCompanionBuilder,
      (ItensCardapioData, $$ItensCardapioTableReferences),
      ItensCardapioData,
      PrefetchHooks Function({bool cardapioId, bool produtoId})
    >;
typedef $$CaixaTableCreateCompanionBuilder =
    CaixaCompanion Function({
      Value<int> id,
      required String dataAbertura,
      Value<String?> dataFechamento,
      Value<double> saldoInicial,
      Value<double> saldoFinal,
      Value<double> dinheiroEsperado,
      Value<double> dinheiroContado,
      Value<double> diferencaCaixa,
      Value<double> receitaEc,
      Value<double> receitaM,
      Value<double> receitaTotal,
      Value<int> pedidosFinalizados,
      Value<int> pedidosCancelados,
      required String status,
      Value<String?> observacoes,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
    });
typedef $$CaixaTableUpdateCompanionBuilder =
    CaixaCompanion Function({
      Value<int> id,
      Value<String> dataAbertura,
      Value<String?> dataFechamento,
      Value<double> saldoInicial,
      Value<double> saldoFinal,
      Value<double> dinheiroEsperado,
      Value<double> dinheiroContado,
      Value<double> diferencaCaixa,
      Value<double> receitaEc,
      Value<double> receitaM,
      Value<double> receitaTotal,
      Value<int> pedidosFinalizados,
      Value<int> pedidosCancelados,
      Value<String> status,
      Value<String?> observacoes,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
    });

final class $$CaixaTableReferences
    extends BaseReferences<_$AppDatabase, $CaixaTable, CaixaData> {
  $$CaixaTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PedidosTable, List<Pedido>> _pedidosRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.pedidos,
    aliasName: $_aliasNameGenerator(db.caixa.id, db.pedidos.caixaId),
  );

  $$PedidosTableProcessedTableManager get pedidosRefs {
    final manager = $$PedidosTableTableManager(
      $_db,
      $_db.pedidos,
    ).filter((f) => f.caixaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_pedidosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FechamentosCaixaTable, List<FechamentosCaixaData>>
  _fechamentosCaixaRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.fechamentosCaixa,
    aliasName: $_aliasNameGenerator(db.caixa.id, db.fechamentosCaixa.caixaId),
  );

  $$FechamentosCaixaTableProcessedTableManager get fechamentosCaixaRefs {
    final manager = $$FechamentosCaixaTableTableManager(
      $_db,
      $_db.fechamentosCaixa,
    ).filter((f) => f.caixaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _fechamentosCaixaRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CaixaTableFilterComposer extends Composer<_$AppDatabase, $CaixaTable> {
  $$CaixaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dataAbertura => $composableBuilder(
    column: $table.dataAbertura,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dataFechamento => $composableBuilder(
    column: $table.dataFechamento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get saldoInicial => $composableBuilder(
    column: $table.saldoInicial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get saldoFinal => $composableBuilder(
    column: $table.saldoFinal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get dinheiroEsperado => $composableBuilder(
    column: $table.dinheiroEsperado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get dinheiroContado => $composableBuilder(
    column: $table.dinheiroContado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get diferencaCaixa => $composableBuilder(
    column: $table.diferencaCaixa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get receitaEc => $composableBuilder(
    column: $table.receitaEc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get receitaM => $composableBuilder(
    column: $table.receitaM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get receitaTotal => $composableBuilder(
    column: $table.receitaTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pedidosFinalizados => $composableBuilder(
    column: $table.pedidosFinalizados,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pedidosCancelados => $composableBuilder(
    column: $table.pedidosCancelados,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get observacoes => $composableBuilder(
    column: $table.observacoes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> pedidosRefs(
    Expression<bool> Function($$PedidosTableFilterComposer f) f,
  ) {
    final $$PedidosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pedidos,
      getReferencedColumn: (t) => t.caixaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PedidosTableFilterComposer(
            $db: $db,
            $table: $db.pedidos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> fechamentosCaixaRefs(
    Expression<bool> Function($$FechamentosCaixaTableFilterComposer f) f,
  ) {
    final $$FechamentosCaixaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fechamentosCaixa,
      getReferencedColumn: (t) => t.caixaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FechamentosCaixaTableFilterComposer(
            $db: $db,
            $table: $db.fechamentosCaixa,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CaixaTableOrderingComposer
    extends Composer<_$AppDatabase, $CaixaTable> {
  $$CaixaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dataAbertura => $composableBuilder(
    column: $table.dataAbertura,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dataFechamento => $composableBuilder(
    column: $table.dataFechamento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get saldoInicial => $composableBuilder(
    column: $table.saldoInicial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get saldoFinal => $composableBuilder(
    column: $table.saldoFinal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get dinheiroEsperado => $composableBuilder(
    column: $table.dinheiroEsperado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get dinheiroContado => $composableBuilder(
    column: $table.dinheiroContado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get diferencaCaixa => $composableBuilder(
    column: $table.diferencaCaixa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get receitaEc => $composableBuilder(
    column: $table.receitaEc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get receitaM => $composableBuilder(
    column: $table.receitaM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get receitaTotal => $composableBuilder(
    column: $table.receitaTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pedidosFinalizados => $composableBuilder(
    column: $table.pedidosFinalizados,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pedidosCancelados => $composableBuilder(
    column: $table.pedidosCancelados,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get observacoes => $composableBuilder(
    column: $table.observacoes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CaixaTableAnnotationComposer
    extends Composer<_$AppDatabase, $CaixaTable> {
  $$CaixaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dataAbertura => $composableBuilder(
    column: $table.dataAbertura,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dataFechamento => $composableBuilder(
    column: $table.dataFechamento,
    builder: (column) => column,
  );

  GeneratedColumn<double> get saldoInicial => $composableBuilder(
    column: $table.saldoInicial,
    builder: (column) => column,
  );

  GeneratedColumn<double> get saldoFinal => $composableBuilder(
    column: $table.saldoFinal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get dinheiroEsperado => $composableBuilder(
    column: $table.dinheiroEsperado,
    builder: (column) => column,
  );

  GeneratedColumn<double> get dinheiroContado => $composableBuilder(
    column: $table.dinheiroContado,
    builder: (column) => column,
  );

  GeneratedColumn<double> get diferencaCaixa => $composableBuilder(
    column: $table.diferencaCaixa,
    builder: (column) => column,
  );

  GeneratedColumn<double> get receitaEc =>
      $composableBuilder(column: $table.receitaEc, builder: (column) => column);

  GeneratedColumn<double> get receitaM =>
      $composableBuilder(column: $table.receitaM, builder: (column) => column);

  GeneratedColumn<double> get receitaTotal => $composableBuilder(
    column: $table.receitaTotal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pedidosFinalizados => $composableBuilder(
    column: $table.pedidosFinalizados,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pedidosCancelados => $composableBuilder(
    column: $table.pedidosCancelados,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get observacoes => $composableBuilder(
    column: $table.observacoes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> pedidosRefs<T extends Object>(
    Expression<T> Function($$PedidosTableAnnotationComposer a) f,
  ) {
    final $$PedidosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pedidos,
      getReferencedColumn: (t) => t.caixaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PedidosTableAnnotationComposer(
            $db: $db,
            $table: $db.pedidos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> fechamentosCaixaRefs<T extends Object>(
    Expression<T> Function($$FechamentosCaixaTableAnnotationComposer a) f,
  ) {
    final $$FechamentosCaixaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fechamentosCaixa,
      getReferencedColumn: (t) => t.caixaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FechamentosCaixaTableAnnotationComposer(
            $db: $db,
            $table: $db.fechamentosCaixa,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CaixaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CaixaTable,
          CaixaData,
          $$CaixaTableFilterComposer,
          $$CaixaTableOrderingComposer,
          $$CaixaTableAnnotationComposer,
          $$CaixaTableCreateCompanionBuilder,
          $$CaixaTableUpdateCompanionBuilder,
          (CaixaData, $$CaixaTableReferences),
          CaixaData,
          PrefetchHooks Function({bool pedidosRefs, bool fechamentosCaixaRefs})
        > {
  $$CaixaTableTableManager(_$AppDatabase db, $CaixaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$CaixaTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$CaixaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$CaixaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> dataAbertura = const Value.absent(),
                Value<String?> dataFechamento = const Value.absent(),
                Value<double> saldoInicial = const Value.absent(),
                Value<double> saldoFinal = const Value.absent(),
                Value<double> dinheiroEsperado = const Value.absent(),
                Value<double> dinheiroContado = const Value.absent(),
                Value<double> diferencaCaixa = const Value.absent(),
                Value<double> receitaEc = const Value.absent(),
                Value<double> receitaM = const Value.absent(),
                Value<double> receitaTotal = const Value.absent(),
                Value<int> pedidosFinalizados = const Value.absent(),
                Value<int> pedidosCancelados = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> observacoes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => CaixaCompanion(
                id: id,
                dataAbertura: dataAbertura,
                dataFechamento: dataFechamento,
                saldoInicial: saldoInicial,
                saldoFinal: saldoFinal,
                dinheiroEsperado: dinheiroEsperado,
                dinheiroContado: dinheiroContado,
                diferencaCaixa: diferencaCaixa,
                receitaEc: receitaEc,
                receitaM: receitaM,
                receitaTotal: receitaTotal,
                pedidosFinalizados: pedidosFinalizados,
                pedidosCancelados: pedidosCancelados,
                status: status,
                observacoes: observacoes,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String dataAbertura,
                Value<String?> dataFechamento = const Value.absent(),
                Value<double> saldoInicial = const Value.absent(),
                Value<double> saldoFinal = const Value.absent(),
                Value<double> dinheiroEsperado = const Value.absent(),
                Value<double> dinheiroContado = const Value.absent(),
                Value<double> diferencaCaixa = const Value.absent(),
                Value<double> receitaEc = const Value.absent(),
                Value<double> receitaM = const Value.absent(),
                Value<double> receitaTotal = const Value.absent(),
                Value<int> pedidosFinalizados = const Value.absent(),
                Value<int> pedidosCancelados = const Value.absent(),
                required String status,
                Value<String?> observacoes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => CaixaCompanion.insert(
                id: id,
                dataAbertura: dataAbertura,
                dataFechamento: dataFechamento,
                saldoInicial: saldoInicial,
                saldoFinal: saldoFinal,
                dinheiroEsperado: dinheiroEsperado,
                dinheiroContado: dinheiroContado,
                diferencaCaixa: diferencaCaixa,
                receitaEc: receitaEc,
                receitaM: receitaM,
                receitaTotal: receitaTotal,
                pedidosFinalizados: pedidosFinalizados,
                pedidosCancelados: pedidosCancelados,
                status: status,
                observacoes: observacoes,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          $$CaixaTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({
            pedidosRefs = false,
            fechamentosCaixaRefs = false,
          }) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (pedidosRefs) db.pedidos,
                if (fechamentosCaixaRefs) db.fechamentosCaixa,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (pedidosRefs)
                    await $_getPrefetchedData<CaixaData, $CaixaTable, Pedido>(
                      currentTable: table,
                      referencedTable: $$CaixaTableReferences._pedidosRefsTable(
                        db,
                      ),
                      managerFromTypedResult:
                          (p0) =>
                              $$CaixaTableReferences(db, table, p0).pedidosRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.caixaId == item.id,
                          ),
                      typedResults: items,
                    ),
                  if (fechamentosCaixaRefs)
                    await $_getPrefetchedData<
                      CaixaData,
                      $CaixaTable,
                      FechamentosCaixaData
                    >(
                      currentTable: table,
                      referencedTable: $$CaixaTableReferences
                          ._fechamentosCaixaRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$CaixaTableReferences(
                                db,
                                table,
                                p0,
                              ).fechamentosCaixaRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.caixaId == item.id,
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

typedef $$CaixaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CaixaTable,
      CaixaData,
      $$CaixaTableFilterComposer,
      $$CaixaTableOrderingComposer,
      $$CaixaTableAnnotationComposer,
      $$CaixaTableCreateCompanionBuilder,
      $$CaixaTableUpdateCompanionBuilder,
      (CaixaData, $$CaixaTableReferences),
      CaixaData,
      PrefetchHooks Function({bool pedidosRefs, bool fechamentosCaixaRefs})
    >;
typedef $$PedidosTableCreateCompanionBuilder =
    PedidosCompanion Function({
      Value<int> id,
      Value<String?> mesa,
      required String status,
      Value<double> valorTotal,
      Value<double> desconto,
      Value<String?> observacoes,
      required String dataAbertura,
      Value<String?> dataFechamento,
      Value<String?> tipoPagamento,
      Value<double> receitaPix,
      Value<double> receitaCartao,
      Value<double> receitaDinheiro,
      Value<double> troco,
      Value<int?> caixaId,
      Value<int?> pedidoOrigemId,
      Value<bool> arquivado,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
    });
typedef $$PedidosTableUpdateCompanionBuilder =
    PedidosCompanion Function({
      Value<int> id,
      Value<String?> mesa,
      Value<String> status,
      Value<double> valorTotal,
      Value<double> desconto,
      Value<String?> observacoes,
      Value<String> dataAbertura,
      Value<String?> dataFechamento,
      Value<String?> tipoPagamento,
      Value<double> receitaPix,
      Value<double> receitaCartao,
      Value<double> receitaDinheiro,
      Value<double> troco,
      Value<int?> caixaId,
      Value<int?> pedidoOrigemId,
      Value<bool> arquivado,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
    });

final class $$PedidosTableReferences
    extends BaseReferences<_$AppDatabase, $PedidosTable, Pedido> {
  $$PedidosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CaixaTable _caixaIdTable(_$AppDatabase db) => db.caixa.createAlias(
    $_aliasNameGenerator(db.pedidos.caixaId, db.caixa.id),
  );

  $$CaixaTableProcessedTableManager? get caixaId {
    final $_column = $_itemColumn<int>('caixa_id');
    if ($_column == null) return null;
    final manager = $$CaixaTableTableManager(
      $_db,
      $_db.caixa,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_caixaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PedidosTable _pedidoOrigemIdTable(_$AppDatabase db) =>
      db.pedidos.createAlias(
        $_aliasNameGenerator(db.pedidos.pedidoOrigemId, db.pedidos.id),
      );

  $$PedidosTableProcessedTableManager? get pedidoOrigemId {
    final $_column = $_itemColumn<int>('pedido_origem_id');
    if ($_column == null) return null;
    final manager = $$PedidosTableTableManager(
      $_db,
      $_db.pedidos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pedidoOrigemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ItensPedidoTable, List<ItensPedidoData>>
  _itensPedidoRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.itensPedido,
    aliasName: $_aliasNameGenerator(db.pedidos.id, db.itensPedido.pedidoId),
  );

  $$ItensPedidoTableProcessedTableManager get itensPedidoRefs {
    final manager = $$ItensPedidoTableTableManager(
      $_db,
      $_db.itensPedido,
    ).filter((f) => f.pedidoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_itensPedidoRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $MovimentacoesEstoqueTable,
    List<MovimentacoesEstoqueData>
  >
  _movimentacoesEstoqueRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.movimentacoesEstoque,
        aliasName: $_aliasNameGenerator(
          db.pedidos.id,
          db.movimentacoesEstoque.pedidoId,
        ),
      );

  $$MovimentacoesEstoqueTableProcessedTableManager
  get movimentacoesEstoqueRefs {
    final manager = $$MovimentacoesEstoqueTableTableManager(
      $_db,
      $_db.movimentacoesEstoque,
    ).filter((f) => f.pedidoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _movimentacoesEstoqueRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $AlocacoesLotePedidoTable,
    List<AlocacoesLotePedidoData>
  >
  _alocacoesLotePedidoRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.alocacoesLotePedido,
        aliasName: $_aliasNameGenerator(
          db.pedidos.id,
          db.alocacoesLotePedido.pedidoId,
        ),
      );

  $$AlocacoesLotePedidoTableProcessedTableManager get alocacoesLotePedidoRefs {
    final manager = $$AlocacoesLotePedidoTableTableManager(
      $_db,
      $_db.alocacoesLotePedido,
    ).filter((f) => f.pedidoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _alocacoesLotePedidoRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PedidosTableFilterComposer
    extends Composer<_$AppDatabase, $PedidosTable> {
  $$PedidosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mesa => $composableBuilder(
    column: $table.mesa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get valorTotal => $composableBuilder(
    column: $table.valorTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get desconto => $composableBuilder(
    column: $table.desconto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get observacoes => $composableBuilder(
    column: $table.observacoes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dataAbertura => $composableBuilder(
    column: $table.dataAbertura,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dataFechamento => $composableBuilder(
    column: $table.dataFechamento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipoPagamento => $composableBuilder(
    column: $table.tipoPagamento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get receitaPix => $composableBuilder(
    column: $table.receitaPix,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get receitaCartao => $composableBuilder(
    column: $table.receitaCartao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get receitaDinheiro => $composableBuilder(
    column: $table.receitaDinheiro,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get troco => $composableBuilder(
    column: $table.troco,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get arquivado => $composableBuilder(
    column: $table.arquivado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CaixaTableFilterComposer get caixaId {
    final $$CaixaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caixaId,
      referencedTable: $db.caixa,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CaixaTableFilterComposer(
            $db: $db,
            $table: $db.caixa,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PedidosTableFilterComposer get pedidoOrigemId {
    final $$PedidosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoOrigemId,
      referencedTable: $db.pedidos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PedidosTableFilterComposer(
            $db: $db,
            $table: $db.pedidos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> itensPedidoRefs(
    Expression<bool> Function($$ItensPedidoTableFilterComposer f) f,
  ) {
    final $$ItensPedidoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itensPedido,
      getReferencedColumn: (t) => t.pedidoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensPedidoTableFilterComposer(
            $db: $db,
            $table: $db.itensPedido,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> movimentacoesEstoqueRefs(
    Expression<bool> Function($$MovimentacoesEstoqueTableFilterComposer f) f,
  ) {
    final $$MovimentacoesEstoqueTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimentacoesEstoque,
      getReferencedColumn: (t) => t.pedidoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovimentacoesEstoqueTableFilterComposer(
            $db: $db,
            $table: $db.movimentacoesEstoque,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> alocacoesLotePedidoRefs(
    Expression<bool> Function($$AlocacoesLotePedidoTableFilterComposer f) f,
  ) {
    final $$AlocacoesLotePedidoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.alocacoesLotePedido,
      getReferencedColumn: (t) => t.pedidoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlocacoesLotePedidoTableFilterComposer(
            $db: $db,
            $table: $db.alocacoesLotePedido,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PedidosTableOrderingComposer
    extends Composer<_$AppDatabase, $PedidosTable> {
  $$PedidosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mesa => $composableBuilder(
    column: $table.mesa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get valorTotal => $composableBuilder(
    column: $table.valorTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get desconto => $composableBuilder(
    column: $table.desconto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get observacoes => $composableBuilder(
    column: $table.observacoes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dataAbertura => $composableBuilder(
    column: $table.dataAbertura,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dataFechamento => $composableBuilder(
    column: $table.dataFechamento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipoPagamento => $composableBuilder(
    column: $table.tipoPagamento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get receitaPix => $composableBuilder(
    column: $table.receitaPix,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get receitaCartao => $composableBuilder(
    column: $table.receitaCartao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get receitaDinheiro => $composableBuilder(
    column: $table.receitaDinheiro,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get troco => $composableBuilder(
    column: $table.troco,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get arquivado => $composableBuilder(
    column: $table.arquivado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CaixaTableOrderingComposer get caixaId {
    final $$CaixaTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caixaId,
      referencedTable: $db.caixa,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CaixaTableOrderingComposer(
            $db: $db,
            $table: $db.caixa,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PedidosTableOrderingComposer get pedidoOrigemId {
    final $$PedidosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoOrigemId,
      referencedTable: $db.pedidos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PedidosTableOrderingComposer(
            $db: $db,
            $table: $db.pedidos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PedidosTableAnnotationComposer
    extends Composer<_$AppDatabase, $PedidosTable> {
  $$PedidosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get mesa =>
      $composableBuilder(column: $table.mesa, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get valorTotal => $composableBuilder(
    column: $table.valorTotal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get desconto =>
      $composableBuilder(column: $table.desconto, builder: (column) => column);

  GeneratedColumn<String> get observacoes => $composableBuilder(
    column: $table.observacoes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dataAbertura => $composableBuilder(
    column: $table.dataAbertura,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dataFechamento => $composableBuilder(
    column: $table.dataFechamento,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tipoPagamento => $composableBuilder(
    column: $table.tipoPagamento,
    builder: (column) => column,
  );

  GeneratedColumn<double> get receitaPix => $composableBuilder(
    column: $table.receitaPix,
    builder: (column) => column,
  );

  GeneratedColumn<double> get receitaCartao => $composableBuilder(
    column: $table.receitaCartao,
    builder: (column) => column,
  );

  GeneratedColumn<double> get receitaDinheiro => $composableBuilder(
    column: $table.receitaDinheiro,
    builder: (column) => column,
  );

  GeneratedColumn<double> get troco =>
      $composableBuilder(column: $table.troco, builder: (column) => column);

  GeneratedColumn<bool> get arquivado =>
      $composableBuilder(column: $table.arquivado, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CaixaTableAnnotationComposer get caixaId {
    final $$CaixaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caixaId,
      referencedTable: $db.caixa,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CaixaTableAnnotationComposer(
            $db: $db,
            $table: $db.caixa,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PedidosTableAnnotationComposer get pedidoOrigemId {
    final $$PedidosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoOrigemId,
      referencedTable: $db.pedidos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PedidosTableAnnotationComposer(
            $db: $db,
            $table: $db.pedidos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> itensPedidoRefs<T extends Object>(
    Expression<T> Function($$ItensPedidoTableAnnotationComposer a) f,
  ) {
    final $$ItensPedidoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itensPedido,
      getReferencedColumn: (t) => t.pedidoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensPedidoTableAnnotationComposer(
            $db: $db,
            $table: $db.itensPedido,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> movimentacoesEstoqueRefs<T extends Object>(
    Expression<T> Function($$MovimentacoesEstoqueTableAnnotationComposer a) f,
  ) {
    final $$MovimentacoesEstoqueTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.movimentacoesEstoque,
          getReferencedColumn: (t) => t.pedidoId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MovimentacoesEstoqueTableAnnotationComposer(
                $db: $db,
                $table: $db.movimentacoesEstoque,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> alocacoesLotePedidoRefs<T extends Object>(
    Expression<T> Function($$AlocacoesLotePedidoTableAnnotationComposer a) f,
  ) {
    final $$AlocacoesLotePedidoTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.alocacoesLotePedido,
          getReferencedColumn: (t) => t.pedidoId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AlocacoesLotePedidoTableAnnotationComposer(
                $db: $db,
                $table: $db.alocacoesLotePedido,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PedidosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PedidosTable,
          Pedido,
          $$PedidosTableFilterComposer,
          $$PedidosTableOrderingComposer,
          $$PedidosTableAnnotationComposer,
          $$PedidosTableCreateCompanionBuilder,
          $$PedidosTableUpdateCompanionBuilder,
          (Pedido, $$PedidosTableReferences),
          Pedido,
          PrefetchHooks Function({
            bool caixaId,
            bool pedidoOrigemId,
            bool itensPedidoRefs,
            bool movimentacoesEstoqueRefs,
            bool alocacoesLotePedidoRefs,
          })
        > {
  $$PedidosTableTableManager(_$AppDatabase db, $PedidosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$PedidosTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$PedidosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$PedidosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> mesa = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<double> valorTotal = const Value.absent(),
                Value<double> desconto = const Value.absent(),
                Value<String?> observacoes = const Value.absent(),
                Value<String> dataAbertura = const Value.absent(),
                Value<String?> dataFechamento = const Value.absent(),
                Value<String?> tipoPagamento = const Value.absent(),
                Value<double> receitaPix = const Value.absent(),
                Value<double> receitaCartao = const Value.absent(),
                Value<double> receitaDinheiro = const Value.absent(),
                Value<double> troco = const Value.absent(),
                Value<int?> caixaId = const Value.absent(),
                Value<int?> pedidoOrigemId = const Value.absent(),
                Value<bool> arquivado = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => PedidosCompanion(
                id: id,
                mesa: mesa,
                status: status,
                valorTotal: valorTotal,
                desconto: desconto,
                observacoes: observacoes,
                dataAbertura: dataAbertura,
                dataFechamento: dataFechamento,
                tipoPagamento: tipoPagamento,
                receitaPix: receitaPix,
                receitaCartao: receitaCartao,
                receitaDinheiro: receitaDinheiro,
                troco: troco,
                caixaId: caixaId,
                pedidoOrigemId: pedidoOrigemId,
                arquivado: arquivado,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> mesa = const Value.absent(),
                required String status,
                Value<double> valorTotal = const Value.absent(),
                Value<double> desconto = const Value.absent(),
                Value<String?> observacoes = const Value.absent(),
                required String dataAbertura,
                Value<String?> dataFechamento = const Value.absent(),
                Value<String?> tipoPagamento = const Value.absent(),
                Value<double> receitaPix = const Value.absent(),
                Value<double> receitaCartao = const Value.absent(),
                Value<double> receitaDinheiro = const Value.absent(),
                Value<double> troco = const Value.absent(),
                Value<int?> caixaId = const Value.absent(),
                Value<int?> pedidoOrigemId = const Value.absent(),
                Value<bool> arquivado = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => PedidosCompanion.insert(
                id: id,
                mesa: mesa,
                status: status,
                valorTotal: valorTotal,
                desconto: desconto,
                observacoes: observacoes,
                dataAbertura: dataAbertura,
                dataFechamento: dataFechamento,
                tipoPagamento: tipoPagamento,
                receitaPix: receitaPix,
                receitaCartao: receitaCartao,
                receitaDinheiro: receitaDinheiro,
                troco: troco,
                caixaId: caixaId,
                pedidoOrigemId: pedidoOrigemId,
                arquivado: arquivado,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          $$PedidosTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({
            caixaId = false,
            pedidoOrigemId = false,
            itensPedidoRefs = false,
            movimentacoesEstoqueRefs = false,
            alocacoesLotePedidoRefs = false,
          }) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (itensPedidoRefs) db.itensPedido,
                if (movimentacoesEstoqueRefs) db.movimentacoesEstoque,
                if (alocacoesLotePedidoRefs) db.alocacoesLotePedido,
              ],
              addJoins: <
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
                if (caixaId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.caixaId,
                            referencedTable: $$PedidosTableReferences
                                ._caixaIdTable(db),
                            referencedColumn:
                                $$PedidosTableReferences._caixaIdTable(db).id,
                          )
                          as T;
                }
                if (pedidoOrigemId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.pedidoOrigemId,
                            referencedTable: $$PedidosTableReferences
                                ._pedidoOrigemIdTable(db),
                            referencedColumn:
                                $$PedidosTableReferences
                                    ._pedidoOrigemIdTable(db)
                                    .id,
                          )
                          as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (itensPedidoRefs)
                    await $_getPrefetchedData<
                      Pedido,
                      $PedidosTable,
                      ItensPedidoData
                    >(
                      currentTable: table,
                      referencedTable: $$PedidosTableReferences
                          ._itensPedidoRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$PedidosTableReferences(
                                db,
                                table,
                                p0,
                              ).itensPedidoRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.pedidoId == item.id,
                          ),
                      typedResults: items,
                    ),
                  if (movimentacoesEstoqueRefs)
                    await $_getPrefetchedData<
                      Pedido,
                      $PedidosTable,
                      MovimentacoesEstoqueData
                    >(
                      currentTable: table,
                      referencedTable: $$PedidosTableReferences
                          ._movimentacoesEstoqueRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$PedidosTableReferences(
                                db,
                                table,
                                p0,
                              ).movimentacoesEstoqueRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.pedidoId == item.id,
                          ),
                      typedResults: items,
                    ),
                  if (alocacoesLotePedidoRefs)
                    await $_getPrefetchedData<
                      Pedido,
                      $PedidosTable,
                      AlocacoesLotePedidoData
                    >(
                      currentTable: table,
                      referencedTable: $$PedidosTableReferences
                          ._alocacoesLotePedidoRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$PedidosTableReferences(
                                db,
                                table,
                                p0,
                              ).alocacoesLotePedidoRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.pedidoId == item.id,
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

typedef $$PedidosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PedidosTable,
      Pedido,
      $$PedidosTableFilterComposer,
      $$PedidosTableOrderingComposer,
      $$PedidosTableAnnotationComposer,
      $$PedidosTableCreateCompanionBuilder,
      $$PedidosTableUpdateCompanionBuilder,
      (Pedido, $$PedidosTableReferences),
      Pedido,
      PrefetchHooks Function({
        bool caixaId,
        bool pedidoOrigemId,
        bool itensPedidoRefs,
        bool movimentacoesEstoqueRefs,
        bool alocacoesLotePedidoRefs,
      })
    >;
typedef $$ItensPedidoTableCreateCompanionBuilder =
    ItensPedidoCompanion Function({
      Value<int> id,
      required int pedidoId,
      required int produtoId,
      required double quantidade,
      required double precoUnitario,
      required double subtotal,
      Value<String?> observacao,
      Value<String> produtoNomeSnapshot,
      Value<String> categoriaNomeSnapshot,
      Value<String> produtoTipoSnapshot,
      Value<double> custoUnitarioSnapshot,
      Value<double> markupSnapshot,
      Value<DateTime> createdAt,
    });
typedef $$ItensPedidoTableUpdateCompanionBuilder =
    ItensPedidoCompanion Function({
      Value<int> id,
      Value<int> pedidoId,
      Value<int> produtoId,
      Value<double> quantidade,
      Value<double> precoUnitario,
      Value<double> subtotal,
      Value<String?> observacao,
      Value<String> produtoNomeSnapshot,
      Value<String> categoriaNomeSnapshot,
      Value<String> produtoTipoSnapshot,
      Value<double> custoUnitarioSnapshot,
      Value<double> markupSnapshot,
      Value<DateTime> createdAt,
    });

final class $$ItensPedidoTableReferences
    extends BaseReferences<_$AppDatabase, $ItensPedidoTable, ItensPedidoData> {
  $$ItensPedidoTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PedidosTable _pedidoIdTable(_$AppDatabase db) =>
      db.pedidos.createAlias(
        $_aliasNameGenerator(db.itensPedido.pedidoId, db.pedidos.id),
      );

  $$PedidosTableProcessedTableManager get pedidoId {
    final $_column = $_itemColumn<int>('pedido_id')!;

    final manager = $$PedidosTableTableManager(
      $_db,
      $_db.pedidos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pedidoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProdutosTable _produtoIdTable(_$AppDatabase db) =>
      db.produtos.createAlias(
        $_aliasNameGenerator(db.itensPedido.produtoId, db.produtos.id),
      );

  $$ProdutosTableProcessedTableManager get produtoId {
    final $_column = $_itemColumn<int>('produto_id')!;

    final manager = $$ProdutosTableTableManager(
      $_db,
      $_db.produtos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_produtoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ItensPedidoTableFilterComposer
    extends Composer<_$AppDatabase, $ItensPedidoTable> {
  $$ItensPedidoTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantidade => $composableBuilder(
    column: $table.quantidade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get precoUnitario => $composableBuilder(
    column: $table.precoUnitario,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get subtotal => $composableBuilder(
    column: $table.subtotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get observacao => $composableBuilder(
    column: $table.observacao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get produtoNomeSnapshot => $composableBuilder(
    column: $table.produtoNomeSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoriaNomeSnapshot => $composableBuilder(
    column: $table.categoriaNomeSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get produtoTipoSnapshot => $composableBuilder(
    column: $table.produtoTipoSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get custoUnitarioSnapshot => $composableBuilder(
    column: $table.custoUnitarioSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get markupSnapshot => $composableBuilder(
    column: $table.markupSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PedidosTableFilterComposer get pedidoId {
    final $$PedidosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoId,
      referencedTable: $db.pedidos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PedidosTableFilterComposer(
            $db: $db,
            $table: $db.pedidos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProdutosTableFilterComposer get produtoId {
    final $$ProdutosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produtoId,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableFilterComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItensPedidoTableOrderingComposer
    extends Composer<_$AppDatabase, $ItensPedidoTable> {
  $$ItensPedidoTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantidade => $composableBuilder(
    column: $table.quantidade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get precoUnitario => $composableBuilder(
    column: $table.precoUnitario,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get subtotal => $composableBuilder(
    column: $table.subtotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get observacao => $composableBuilder(
    column: $table.observacao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get produtoNomeSnapshot => $composableBuilder(
    column: $table.produtoNomeSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoriaNomeSnapshot => $composableBuilder(
    column: $table.categoriaNomeSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get produtoTipoSnapshot => $composableBuilder(
    column: $table.produtoTipoSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get custoUnitarioSnapshot => $composableBuilder(
    column: $table.custoUnitarioSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get markupSnapshot => $composableBuilder(
    column: $table.markupSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PedidosTableOrderingComposer get pedidoId {
    final $$PedidosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoId,
      referencedTable: $db.pedidos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PedidosTableOrderingComposer(
            $db: $db,
            $table: $db.pedidos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProdutosTableOrderingComposer get produtoId {
    final $$ProdutosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produtoId,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableOrderingComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItensPedidoTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItensPedidoTable> {
  $$ItensPedidoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get quantidade => $composableBuilder(
    column: $table.quantidade,
    builder: (column) => column,
  );

  GeneratedColumn<double> get precoUnitario => $composableBuilder(
    column: $table.precoUnitario,
    builder: (column) => column,
  );

  GeneratedColumn<double> get subtotal =>
      $composableBuilder(column: $table.subtotal, builder: (column) => column);

  GeneratedColumn<String> get observacao => $composableBuilder(
    column: $table.observacao,
    builder: (column) => column,
  );

  GeneratedColumn<String> get produtoNomeSnapshot => $composableBuilder(
    column: $table.produtoNomeSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoriaNomeSnapshot => $composableBuilder(
    column: $table.categoriaNomeSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get produtoTipoSnapshot => $composableBuilder(
    column: $table.produtoTipoSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<double> get custoUnitarioSnapshot => $composableBuilder(
    column: $table.custoUnitarioSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<double> get markupSnapshot => $composableBuilder(
    column: $table.markupSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$PedidosTableAnnotationComposer get pedidoId {
    final $$PedidosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoId,
      referencedTable: $db.pedidos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PedidosTableAnnotationComposer(
            $db: $db,
            $table: $db.pedidos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProdutosTableAnnotationComposer get produtoId {
    final $$ProdutosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produtoId,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableAnnotationComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItensPedidoTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItensPedidoTable,
          ItensPedidoData,
          $$ItensPedidoTableFilterComposer,
          $$ItensPedidoTableOrderingComposer,
          $$ItensPedidoTableAnnotationComposer,
          $$ItensPedidoTableCreateCompanionBuilder,
          $$ItensPedidoTableUpdateCompanionBuilder,
          (ItensPedidoData, $$ItensPedidoTableReferences),
          ItensPedidoData,
          PrefetchHooks Function({bool pedidoId, bool produtoId})
        > {
  $$ItensPedidoTableTableManager(_$AppDatabase db, $ItensPedidoTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$ItensPedidoTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$ItensPedidoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () =>
                  $$ItensPedidoTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> pedidoId = const Value.absent(),
                Value<int> produtoId = const Value.absent(),
                Value<double> quantidade = const Value.absent(),
                Value<double> precoUnitario = const Value.absent(),
                Value<double> subtotal = const Value.absent(),
                Value<String?> observacao = const Value.absent(),
                Value<String> produtoNomeSnapshot = const Value.absent(),
                Value<String> categoriaNomeSnapshot = const Value.absent(),
                Value<String> produtoTipoSnapshot = const Value.absent(),
                Value<double> custoUnitarioSnapshot = const Value.absent(),
                Value<double> markupSnapshot = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ItensPedidoCompanion(
                id: id,
                pedidoId: pedidoId,
                produtoId: produtoId,
                quantidade: quantidade,
                precoUnitario: precoUnitario,
                subtotal: subtotal,
                observacao: observacao,
                produtoNomeSnapshot: produtoNomeSnapshot,
                categoriaNomeSnapshot: categoriaNomeSnapshot,
                produtoTipoSnapshot: produtoTipoSnapshot,
                custoUnitarioSnapshot: custoUnitarioSnapshot,
                markupSnapshot: markupSnapshot,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int pedidoId,
                required int produtoId,
                required double quantidade,
                required double precoUnitario,
                required double subtotal,
                Value<String?> observacao = const Value.absent(),
                Value<String> produtoNomeSnapshot = const Value.absent(),
                Value<String> categoriaNomeSnapshot = const Value.absent(),
                Value<String> produtoTipoSnapshot = const Value.absent(),
                Value<double> custoUnitarioSnapshot = const Value.absent(),
                Value<double> markupSnapshot = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ItensPedidoCompanion.insert(
                id: id,
                pedidoId: pedidoId,
                produtoId: produtoId,
                quantidade: quantidade,
                precoUnitario: precoUnitario,
                subtotal: subtotal,
                observacao: observacao,
                produtoNomeSnapshot: produtoNomeSnapshot,
                categoriaNomeSnapshot: categoriaNomeSnapshot,
                produtoTipoSnapshot: produtoTipoSnapshot,
                custoUnitarioSnapshot: custoUnitarioSnapshot,
                markupSnapshot: markupSnapshot,
                createdAt: createdAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          $$ItensPedidoTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({pedidoId = false, produtoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                if (pedidoId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.pedidoId,
                            referencedTable: $$ItensPedidoTableReferences
                                ._pedidoIdTable(db),
                            referencedColumn:
                                $$ItensPedidoTableReferences
                                    ._pedidoIdTable(db)
                                    .id,
                          )
                          as T;
                }
                if (produtoId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.produtoId,
                            referencedTable: $$ItensPedidoTableReferences
                                ._produtoIdTable(db),
                            referencedColumn:
                                $$ItensPedidoTableReferences
                                    ._produtoIdTable(db)
                                    .id,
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

typedef $$ItensPedidoTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItensPedidoTable,
      ItensPedidoData,
      $$ItensPedidoTableFilterComposer,
      $$ItensPedidoTableOrderingComposer,
      $$ItensPedidoTableAnnotationComposer,
      $$ItensPedidoTableCreateCompanionBuilder,
      $$ItensPedidoTableUpdateCompanionBuilder,
      (ItensPedidoData, $$ItensPedidoTableReferences),
      ItensPedidoData,
      PrefetchHooks Function({bool pedidoId, bool produtoId})
    >;
typedef $$EstoqueTableCreateCompanionBuilder =
    EstoqueCompanion Function({
      Value<int> id,
      required int produtoId,
      Value<double> quantidadeAtual,
      Value<double> quantidadeMinima,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
    });
typedef $$EstoqueTableUpdateCompanionBuilder =
    EstoqueCompanion Function({
      Value<int> id,
      Value<int> produtoId,
      Value<double> quantidadeAtual,
      Value<double> quantidadeMinima,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
    });

final class $$EstoqueTableReferences
    extends BaseReferences<_$AppDatabase, $EstoqueTable, EstoqueData> {
  $$EstoqueTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProdutosTable _produtoIdTable(_$AppDatabase db) => db.produtos
      .createAlias($_aliasNameGenerator(db.estoque.produtoId, db.produtos.id));

  $$ProdutosTableProcessedTableManager get produtoId {
    final $_column = $_itemColumn<int>('produto_id')!;

    final manager = $$ProdutosTableTableManager(
      $_db,
      $_db.produtos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_produtoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EstoqueTableFilterComposer
    extends Composer<_$AppDatabase, $EstoqueTable> {
  $$EstoqueTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantidadeAtual => $composableBuilder(
    column: $table.quantidadeAtual,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantidadeMinima => $composableBuilder(
    column: $table.quantidadeMinima,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProdutosTableFilterComposer get produtoId {
    final $$ProdutosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produtoId,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableFilterComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EstoqueTableOrderingComposer
    extends Composer<_$AppDatabase, $EstoqueTable> {
  $$EstoqueTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantidadeAtual => $composableBuilder(
    column: $table.quantidadeAtual,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantidadeMinima => $composableBuilder(
    column: $table.quantidadeMinima,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProdutosTableOrderingComposer get produtoId {
    final $$ProdutosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produtoId,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableOrderingComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EstoqueTableAnnotationComposer
    extends Composer<_$AppDatabase, $EstoqueTable> {
  $$EstoqueTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get quantidadeAtual => $composableBuilder(
    column: $table.quantidadeAtual,
    builder: (column) => column,
  );

  GeneratedColumn<double> get quantidadeMinima => $composableBuilder(
    column: $table.quantidadeMinima,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ProdutosTableAnnotationComposer get produtoId {
    final $$ProdutosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produtoId,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableAnnotationComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EstoqueTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EstoqueTable,
          EstoqueData,
          $$EstoqueTableFilterComposer,
          $$EstoqueTableOrderingComposer,
          $$EstoqueTableAnnotationComposer,
          $$EstoqueTableCreateCompanionBuilder,
          $$EstoqueTableUpdateCompanionBuilder,
          (EstoqueData, $$EstoqueTableReferences),
          EstoqueData,
          PrefetchHooks Function({bool produtoId})
        > {
  $$EstoqueTableTableManager(_$AppDatabase db, $EstoqueTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$EstoqueTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$EstoqueTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$EstoqueTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> produtoId = const Value.absent(),
                Value<double> quantidadeAtual = const Value.absent(),
                Value<double> quantidadeMinima = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => EstoqueCompanion(
                id: id,
                produtoId: produtoId,
                quantidadeAtual: quantidadeAtual,
                quantidadeMinima: quantidadeMinima,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int produtoId,
                Value<double> quantidadeAtual = const Value.absent(),
                Value<double> quantidadeMinima = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => EstoqueCompanion.insert(
                id: id,
                produtoId: produtoId,
                quantidadeAtual: quantidadeAtual,
                quantidadeMinima: quantidadeMinima,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          $$EstoqueTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({produtoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                if (produtoId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.produtoId,
                            referencedTable: $$EstoqueTableReferences
                                ._produtoIdTable(db),
                            referencedColumn:
                                $$EstoqueTableReferences._produtoIdTable(db).id,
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

typedef $$EstoqueTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EstoqueTable,
      EstoqueData,
      $$EstoqueTableFilterComposer,
      $$EstoqueTableOrderingComposer,
      $$EstoqueTableAnnotationComposer,
      $$EstoqueTableCreateCompanionBuilder,
      $$EstoqueTableUpdateCompanionBuilder,
      (EstoqueData, $$EstoqueTableReferences),
      EstoqueData,
      PrefetchHooks Function({bool produtoId})
    >;
typedef $$MovimentacoesEstoqueTableCreateCompanionBuilder =
    MovimentacoesEstoqueCompanion Function({
      Value<int> id,
      required int produtoId,
      required String tipo,
      required double quantidade,
      required double saldoAnterior,
      required double saldoPosterior,
      Value<String?> observacao,
      Value<int?> pedidoId,
      Value<DateTime> createdAt,
    });
typedef $$MovimentacoesEstoqueTableUpdateCompanionBuilder =
    MovimentacoesEstoqueCompanion Function({
      Value<int> id,
      Value<int> produtoId,
      Value<String> tipo,
      Value<double> quantidade,
      Value<double> saldoAnterior,
      Value<double> saldoPosterior,
      Value<String?> observacao,
      Value<int?> pedidoId,
      Value<DateTime> createdAt,
    });

final class $$MovimentacoesEstoqueTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $MovimentacoesEstoqueTable,
          MovimentacoesEstoqueData
        > {
  $$MovimentacoesEstoqueTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProdutosTable _produtoIdTable(_$AppDatabase db) =>
      db.produtos.createAlias(
        $_aliasNameGenerator(db.movimentacoesEstoque.produtoId, db.produtos.id),
      );

  $$ProdutosTableProcessedTableManager get produtoId {
    final $_column = $_itemColumn<int>('produto_id')!;

    final manager = $$ProdutosTableTableManager(
      $_db,
      $_db.produtos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_produtoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PedidosTable _pedidoIdTable(_$AppDatabase db) =>
      db.pedidos.createAlias(
        $_aliasNameGenerator(db.movimentacoesEstoque.pedidoId, db.pedidos.id),
      );

  $$PedidosTableProcessedTableManager? get pedidoId {
    final $_column = $_itemColumn<int>('pedido_id');
    if ($_column == null) return null;
    final manager = $$PedidosTableTableManager(
      $_db,
      $_db.pedidos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pedidoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MovimentacoesEstoqueTableFilterComposer
    extends Composer<_$AppDatabase, $MovimentacoesEstoqueTable> {
  $$MovimentacoesEstoqueTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantidade => $composableBuilder(
    column: $table.quantidade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get saldoAnterior => $composableBuilder(
    column: $table.saldoAnterior,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get saldoPosterior => $composableBuilder(
    column: $table.saldoPosterior,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get observacao => $composableBuilder(
    column: $table.observacao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProdutosTableFilterComposer get produtoId {
    final $$ProdutosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produtoId,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableFilterComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PedidosTableFilterComposer get pedidoId {
    final $$PedidosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoId,
      referencedTable: $db.pedidos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PedidosTableFilterComposer(
            $db: $db,
            $table: $db.pedidos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovimentacoesEstoqueTableOrderingComposer
    extends Composer<_$AppDatabase, $MovimentacoesEstoqueTable> {
  $$MovimentacoesEstoqueTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantidade => $composableBuilder(
    column: $table.quantidade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get saldoAnterior => $composableBuilder(
    column: $table.saldoAnterior,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get saldoPosterior => $composableBuilder(
    column: $table.saldoPosterior,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get observacao => $composableBuilder(
    column: $table.observacao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProdutosTableOrderingComposer get produtoId {
    final $$ProdutosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produtoId,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableOrderingComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PedidosTableOrderingComposer get pedidoId {
    final $$PedidosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoId,
      referencedTable: $db.pedidos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PedidosTableOrderingComposer(
            $db: $db,
            $table: $db.pedidos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovimentacoesEstoqueTableAnnotationComposer
    extends Composer<_$AppDatabase, $MovimentacoesEstoqueTable> {
  $$MovimentacoesEstoqueTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<double> get quantidade => $composableBuilder(
    column: $table.quantidade,
    builder: (column) => column,
  );

  GeneratedColumn<double> get saldoAnterior => $composableBuilder(
    column: $table.saldoAnterior,
    builder: (column) => column,
  );

  GeneratedColumn<double> get saldoPosterior => $composableBuilder(
    column: $table.saldoPosterior,
    builder: (column) => column,
  );

  GeneratedColumn<String> get observacao => $composableBuilder(
    column: $table.observacao,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ProdutosTableAnnotationComposer get produtoId {
    final $$ProdutosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produtoId,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableAnnotationComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PedidosTableAnnotationComposer get pedidoId {
    final $$PedidosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoId,
      referencedTable: $db.pedidos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PedidosTableAnnotationComposer(
            $db: $db,
            $table: $db.pedidos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovimentacoesEstoqueTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MovimentacoesEstoqueTable,
          MovimentacoesEstoqueData,
          $$MovimentacoesEstoqueTableFilterComposer,
          $$MovimentacoesEstoqueTableOrderingComposer,
          $$MovimentacoesEstoqueTableAnnotationComposer,
          $$MovimentacoesEstoqueTableCreateCompanionBuilder,
          $$MovimentacoesEstoqueTableUpdateCompanionBuilder,
          (MovimentacoesEstoqueData, $$MovimentacoesEstoqueTableReferences),
          MovimentacoesEstoqueData,
          PrefetchHooks Function({bool produtoId, bool pedidoId})
        > {
  $$MovimentacoesEstoqueTableTableManager(
    _$AppDatabase db,
    $MovimentacoesEstoqueTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$MovimentacoesEstoqueTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer:
              () => $$MovimentacoesEstoqueTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$MovimentacoesEstoqueTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> produtoId = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<double> quantidade = const Value.absent(),
                Value<double> saldoAnterior = const Value.absent(),
                Value<double> saldoPosterior = const Value.absent(),
                Value<String?> observacao = const Value.absent(),
                Value<int?> pedidoId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => MovimentacoesEstoqueCompanion(
                id: id,
                produtoId: produtoId,
                tipo: tipo,
                quantidade: quantidade,
                saldoAnterior: saldoAnterior,
                saldoPosterior: saldoPosterior,
                observacao: observacao,
                pedidoId: pedidoId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int produtoId,
                required String tipo,
                required double quantidade,
                required double saldoAnterior,
                required double saldoPosterior,
                Value<String?> observacao = const Value.absent(),
                Value<int?> pedidoId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => MovimentacoesEstoqueCompanion.insert(
                id: id,
                produtoId: produtoId,
                tipo: tipo,
                quantidade: quantidade,
                saldoAnterior: saldoAnterior,
                saldoPosterior: saldoPosterior,
                observacao: observacao,
                pedidoId: pedidoId,
                createdAt: createdAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          $$MovimentacoesEstoqueTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({produtoId = false, pedidoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                if (produtoId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.produtoId,
                            referencedTable:
                                $$MovimentacoesEstoqueTableReferences
                                    ._produtoIdTable(db),
                            referencedColumn:
                                $$MovimentacoesEstoqueTableReferences
                                    ._produtoIdTable(db)
                                    .id,
                          )
                          as T;
                }
                if (pedidoId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.pedidoId,
                            referencedTable:
                                $$MovimentacoesEstoqueTableReferences
                                    ._pedidoIdTable(db),
                            referencedColumn:
                                $$MovimentacoesEstoqueTableReferences
                                    ._pedidoIdTable(db)
                                    .id,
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

typedef $$MovimentacoesEstoqueTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MovimentacoesEstoqueTable,
      MovimentacoesEstoqueData,
      $$MovimentacoesEstoqueTableFilterComposer,
      $$MovimentacoesEstoqueTableOrderingComposer,
      $$MovimentacoesEstoqueTableAnnotationComposer,
      $$MovimentacoesEstoqueTableCreateCompanionBuilder,
      $$MovimentacoesEstoqueTableUpdateCompanionBuilder,
      (MovimentacoesEstoqueData, $$MovimentacoesEstoqueTableReferences),
      MovimentacoesEstoqueData,
      PrefetchHooks Function({bool produtoId, bool pedidoId})
    >;
typedef $$LotesEstoqueTableCreateCompanionBuilder =
    LotesEstoqueCompanion Function({
      Value<int> id,
      required int produtoId,
      required String origem,
      required double quantidadeInicial,
      required double quantidadeDisponivel,
      Value<double> custoUnitario,
      Value<double> valorTotal,
      Value<String?> observacao,
      required DateTime dataEntrada,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
    });
typedef $$LotesEstoqueTableUpdateCompanionBuilder =
    LotesEstoqueCompanion Function({
      Value<int> id,
      Value<int> produtoId,
      Value<String> origem,
      Value<double> quantidadeInicial,
      Value<double> quantidadeDisponivel,
      Value<double> custoUnitario,
      Value<double> valorTotal,
      Value<String?> observacao,
      Value<DateTime> dataEntrada,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
    });

final class $$LotesEstoqueTableReferences
    extends
        BaseReferences<_$AppDatabase, $LotesEstoqueTable, LotesEstoqueData> {
  $$LotesEstoqueTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProdutosTable _produtoIdTable(_$AppDatabase db) =>
      db.produtos.createAlias(
        $_aliasNameGenerator(db.lotesEstoque.produtoId, db.produtos.id),
      );

  $$ProdutosTableProcessedTableManager get produtoId {
    final $_column = $_itemColumn<int>('produto_id')!;

    final manager = $$ProdutosTableTableManager(
      $_db,
      $_db.produtos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_produtoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $AlocacoesLotePedidoTable,
    List<AlocacoesLotePedidoData>
  >
  _alocacoesLotePedidoRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.alocacoesLotePedido,
        aliasName: $_aliasNameGenerator(
          db.lotesEstoque.id,
          db.alocacoesLotePedido.loteId,
        ),
      );

  $$AlocacoesLotePedidoTableProcessedTableManager get alocacoesLotePedidoRefs {
    final manager = $$AlocacoesLotePedidoTableTableManager(
      $_db,
      $_db.alocacoesLotePedido,
    ).filter((f) => f.loteId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _alocacoesLotePedidoRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LotesEstoqueTableFilterComposer
    extends Composer<_$AppDatabase, $LotesEstoqueTable> {
  $$LotesEstoqueTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origem => $composableBuilder(
    column: $table.origem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantidadeInicial => $composableBuilder(
    column: $table.quantidadeInicial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantidadeDisponivel => $composableBuilder(
    column: $table.quantidadeDisponivel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get custoUnitario => $composableBuilder(
    column: $table.custoUnitario,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get valorTotal => $composableBuilder(
    column: $table.valorTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get observacao => $composableBuilder(
    column: $table.observacao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dataEntrada => $composableBuilder(
    column: $table.dataEntrada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProdutosTableFilterComposer get produtoId {
    final $$ProdutosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produtoId,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableFilterComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> alocacoesLotePedidoRefs(
    Expression<bool> Function($$AlocacoesLotePedidoTableFilterComposer f) f,
  ) {
    final $$AlocacoesLotePedidoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.alocacoesLotePedido,
      getReferencedColumn: (t) => t.loteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlocacoesLotePedidoTableFilterComposer(
            $db: $db,
            $table: $db.alocacoesLotePedido,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LotesEstoqueTableOrderingComposer
    extends Composer<_$AppDatabase, $LotesEstoqueTable> {
  $$LotesEstoqueTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origem => $composableBuilder(
    column: $table.origem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantidadeInicial => $composableBuilder(
    column: $table.quantidadeInicial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantidadeDisponivel => $composableBuilder(
    column: $table.quantidadeDisponivel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get custoUnitario => $composableBuilder(
    column: $table.custoUnitario,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get valorTotal => $composableBuilder(
    column: $table.valorTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get observacao => $composableBuilder(
    column: $table.observacao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dataEntrada => $composableBuilder(
    column: $table.dataEntrada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProdutosTableOrderingComposer get produtoId {
    final $$ProdutosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produtoId,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableOrderingComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LotesEstoqueTableAnnotationComposer
    extends Composer<_$AppDatabase, $LotesEstoqueTable> {
  $$LotesEstoqueTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get origem =>
      $composableBuilder(column: $table.origem, builder: (column) => column);

  GeneratedColumn<double> get quantidadeInicial => $composableBuilder(
    column: $table.quantidadeInicial,
    builder: (column) => column,
  );

  GeneratedColumn<double> get quantidadeDisponivel => $composableBuilder(
    column: $table.quantidadeDisponivel,
    builder: (column) => column,
  );

  GeneratedColumn<double> get custoUnitario => $composableBuilder(
    column: $table.custoUnitario,
    builder: (column) => column,
  );

  GeneratedColumn<double> get valorTotal => $composableBuilder(
    column: $table.valorTotal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get observacao => $composableBuilder(
    column: $table.observacao,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dataEntrada => $composableBuilder(
    column: $table.dataEntrada,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ProdutosTableAnnotationComposer get produtoId {
    final $$ProdutosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produtoId,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableAnnotationComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> alocacoesLotePedidoRefs<T extends Object>(
    Expression<T> Function($$AlocacoesLotePedidoTableAnnotationComposer a) f,
  ) {
    final $$AlocacoesLotePedidoTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.alocacoesLotePedido,
          getReferencedColumn: (t) => t.loteId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AlocacoesLotePedidoTableAnnotationComposer(
                $db: $db,
                $table: $db.alocacoesLotePedido,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$LotesEstoqueTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LotesEstoqueTable,
          LotesEstoqueData,
          $$LotesEstoqueTableFilterComposer,
          $$LotesEstoqueTableOrderingComposer,
          $$LotesEstoqueTableAnnotationComposer,
          $$LotesEstoqueTableCreateCompanionBuilder,
          $$LotesEstoqueTableUpdateCompanionBuilder,
          (LotesEstoqueData, $$LotesEstoqueTableReferences),
          LotesEstoqueData,
          PrefetchHooks Function({bool produtoId, bool alocacoesLotePedidoRefs})
        > {
  $$LotesEstoqueTableTableManager(_$AppDatabase db, $LotesEstoqueTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$LotesEstoqueTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$LotesEstoqueTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () =>
                  $$LotesEstoqueTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> produtoId = const Value.absent(),
                Value<String> origem = const Value.absent(),
                Value<double> quantidadeInicial = const Value.absent(),
                Value<double> quantidadeDisponivel = const Value.absent(),
                Value<double> custoUnitario = const Value.absent(),
                Value<double> valorTotal = const Value.absent(),
                Value<String?> observacao = const Value.absent(),
                Value<DateTime> dataEntrada = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => LotesEstoqueCompanion(
                id: id,
                produtoId: produtoId,
                origem: origem,
                quantidadeInicial: quantidadeInicial,
                quantidadeDisponivel: quantidadeDisponivel,
                custoUnitario: custoUnitario,
                valorTotal: valorTotal,
                observacao: observacao,
                dataEntrada: dataEntrada,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int produtoId,
                required String origem,
                required double quantidadeInicial,
                required double quantidadeDisponivel,
                Value<double> custoUnitario = const Value.absent(),
                Value<double> valorTotal = const Value.absent(),
                Value<String?> observacao = const Value.absent(),
                required DateTime dataEntrada,
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => LotesEstoqueCompanion.insert(
                id: id,
                produtoId: produtoId,
                origem: origem,
                quantidadeInicial: quantidadeInicial,
                quantidadeDisponivel: quantidadeDisponivel,
                custoUnitario: custoUnitario,
                valorTotal: valorTotal,
                observacao: observacao,
                dataEntrada: dataEntrada,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          $$LotesEstoqueTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({
            produtoId = false,
            alocacoesLotePedidoRefs = false,
          }) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (alocacoesLotePedidoRefs) db.alocacoesLotePedido,
              ],
              addJoins: <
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
                if (produtoId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.produtoId,
                            referencedTable: $$LotesEstoqueTableReferences
                                ._produtoIdTable(db),
                            referencedColumn:
                                $$LotesEstoqueTableReferences
                                    ._produtoIdTable(db)
                                    .id,
                          )
                          as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (alocacoesLotePedidoRefs)
                    await $_getPrefetchedData<
                      LotesEstoqueData,
                      $LotesEstoqueTable,
                      AlocacoesLotePedidoData
                    >(
                      currentTable: table,
                      referencedTable: $$LotesEstoqueTableReferences
                          ._alocacoesLotePedidoRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$LotesEstoqueTableReferences(
                                db,
                                table,
                                p0,
                              ).alocacoesLotePedidoRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) =>
                              referencedItems.where((e) => e.loteId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$LotesEstoqueTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LotesEstoqueTable,
      LotesEstoqueData,
      $$LotesEstoqueTableFilterComposer,
      $$LotesEstoqueTableOrderingComposer,
      $$LotesEstoqueTableAnnotationComposer,
      $$LotesEstoqueTableCreateCompanionBuilder,
      $$LotesEstoqueTableUpdateCompanionBuilder,
      (LotesEstoqueData, $$LotesEstoqueTableReferences),
      LotesEstoqueData,
      PrefetchHooks Function({bool produtoId, bool alocacoesLotePedidoRefs})
    >;
typedef $$AlocacoesLotePedidoTableCreateCompanionBuilder =
    AlocacoesLotePedidoCompanion Function({
      Value<int> id,
      required int itemPedidoId,
      required int pedidoId,
      required int produtoId,
      required int loteId,
      required double quantidadeConsumida,
      Value<double> quantidadeDevolvida,
      required double custoUnitarioSnapshot,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
    });
typedef $$AlocacoesLotePedidoTableUpdateCompanionBuilder =
    AlocacoesLotePedidoCompanion Function({
      Value<int> id,
      Value<int> itemPedidoId,
      Value<int> pedidoId,
      Value<int> produtoId,
      Value<int> loteId,
      Value<double> quantidadeConsumida,
      Value<double> quantidadeDevolvida,
      Value<double> custoUnitarioSnapshot,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
    });

final class $$AlocacoesLotePedidoTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $AlocacoesLotePedidoTable,
          AlocacoesLotePedidoData
        > {
  $$AlocacoesLotePedidoTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PedidosTable _pedidoIdTable(_$AppDatabase db) =>
      db.pedidos.createAlias(
        $_aliasNameGenerator(db.alocacoesLotePedido.pedidoId, db.pedidos.id),
      );

  $$PedidosTableProcessedTableManager get pedidoId {
    final $_column = $_itemColumn<int>('pedido_id')!;

    final manager = $$PedidosTableTableManager(
      $_db,
      $_db.pedidos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pedidoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProdutosTable _produtoIdTable(_$AppDatabase db) =>
      db.produtos.createAlias(
        $_aliasNameGenerator(db.alocacoesLotePedido.produtoId, db.produtos.id),
      );

  $$ProdutosTableProcessedTableManager get produtoId {
    final $_column = $_itemColumn<int>('produto_id')!;

    final manager = $$ProdutosTableTableManager(
      $_db,
      $_db.produtos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_produtoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $LotesEstoqueTable _loteIdTable(_$AppDatabase db) =>
      db.lotesEstoque.createAlias(
        $_aliasNameGenerator(db.alocacoesLotePedido.loteId, db.lotesEstoque.id),
      );

  $$LotesEstoqueTableProcessedTableManager get loteId {
    final $_column = $_itemColumn<int>('lote_id')!;

    final manager = $$LotesEstoqueTableTableManager(
      $_db,
      $_db.lotesEstoque,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_loteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AlocacoesLotePedidoTableFilterComposer
    extends Composer<_$AppDatabase, $AlocacoesLotePedidoTable> {
  $$AlocacoesLotePedidoTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get itemPedidoId => $composableBuilder(
    column: $table.itemPedidoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantidadeConsumida => $composableBuilder(
    column: $table.quantidadeConsumida,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantidadeDevolvida => $composableBuilder(
    column: $table.quantidadeDevolvida,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get custoUnitarioSnapshot => $composableBuilder(
    column: $table.custoUnitarioSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PedidosTableFilterComposer get pedidoId {
    final $$PedidosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoId,
      referencedTable: $db.pedidos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PedidosTableFilterComposer(
            $db: $db,
            $table: $db.pedidos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProdutosTableFilterComposer get produtoId {
    final $$ProdutosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produtoId,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableFilterComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LotesEstoqueTableFilterComposer get loteId {
    final $$LotesEstoqueTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loteId,
      referencedTable: $db.lotesEstoque,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LotesEstoqueTableFilterComposer(
            $db: $db,
            $table: $db.lotesEstoque,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlocacoesLotePedidoTableOrderingComposer
    extends Composer<_$AppDatabase, $AlocacoesLotePedidoTable> {
  $$AlocacoesLotePedidoTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get itemPedidoId => $composableBuilder(
    column: $table.itemPedidoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantidadeConsumida => $composableBuilder(
    column: $table.quantidadeConsumida,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantidadeDevolvida => $composableBuilder(
    column: $table.quantidadeDevolvida,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get custoUnitarioSnapshot => $composableBuilder(
    column: $table.custoUnitarioSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PedidosTableOrderingComposer get pedidoId {
    final $$PedidosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoId,
      referencedTable: $db.pedidos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PedidosTableOrderingComposer(
            $db: $db,
            $table: $db.pedidos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProdutosTableOrderingComposer get produtoId {
    final $$ProdutosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produtoId,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableOrderingComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LotesEstoqueTableOrderingComposer get loteId {
    final $$LotesEstoqueTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loteId,
      referencedTable: $db.lotesEstoque,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LotesEstoqueTableOrderingComposer(
            $db: $db,
            $table: $db.lotesEstoque,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlocacoesLotePedidoTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlocacoesLotePedidoTable> {
  $$AlocacoesLotePedidoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get itemPedidoId => $composableBuilder(
    column: $table.itemPedidoId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get quantidadeConsumida => $composableBuilder(
    column: $table.quantidadeConsumida,
    builder: (column) => column,
  );

  GeneratedColumn<double> get quantidadeDevolvida => $composableBuilder(
    column: $table.quantidadeDevolvida,
    builder: (column) => column,
  );

  GeneratedColumn<double> get custoUnitarioSnapshot => $composableBuilder(
    column: $table.custoUnitarioSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$PedidosTableAnnotationComposer get pedidoId {
    final $$PedidosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoId,
      referencedTable: $db.pedidos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PedidosTableAnnotationComposer(
            $db: $db,
            $table: $db.pedidos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProdutosTableAnnotationComposer get produtoId {
    final $$ProdutosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produtoId,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableAnnotationComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LotesEstoqueTableAnnotationComposer get loteId {
    final $$LotesEstoqueTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loteId,
      referencedTable: $db.lotesEstoque,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LotesEstoqueTableAnnotationComposer(
            $db: $db,
            $table: $db.lotesEstoque,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlocacoesLotePedidoTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlocacoesLotePedidoTable,
          AlocacoesLotePedidoData,
          $$AlocacoesLotePedidoTableFilterComposer,
          $$AlocacoesLotePedidoTableOrderingComposer,
          $$AlocacoesLotePedidoTableAnnotationComposer,
          $$AlocacoesLotePedidoTableCreateCompanionBuilder,
          $$AlocacoesLotePedidoTableUpdateCompanionBuilder,
          (AlocacoesLotePedidoData, $$AlocacoesLotePedidoTableReferences),
          AlocacoesLotePedidoData,
          PrefetchHooks Function({bool pedidoId, bool produtoId, bool loteId})
        > {
  $$AlocacoesLotePedidoTableTableManager(
    _$AppDatabase db,
    $AlocacoesLotePedidoTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$AlocacoesLotePedidoTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer:
              () => $$AlocacoesLotePedidoTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$AlocacoesLotePedidoTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> itemPedidoId = const Value.absent(),
                Value<int> pedidoId = const Value.absent(),
                Value<int> produtoId = const Value.absent(),
                Value<int> loteId = const Value.absent(),
                Value<double> quantidadeConsumida = const Value.absent(),
                Value<double> quantidadeDevolvida = const Value.absent(),
                Value<double> custoUnitarioSnapshot = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => AlocacoesLotePedidoCompanion(
                id: id,
                itemPedidoId: itemPedidoId,
                pedidoId: pedidoId,
                produtoId: produtoId,
                loteId: loteId,
                quantidadeConsumida: quantidadeConsumida,
                quantidadeDevolvida: quantidadeDevolvida,
                custoUnitarioSnapshot: custoUnitarioSnapshot,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int itemPedidoId,
                required int pedidoId,
                required int produtoId,
                required int loteId,
                required double quantidadeConsumida,
                Value<double> quantidadeDevolvida = const Value.absent(),
                required double custoUnitarioSnapshot,
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => AlocacoesLotePedidoCompanion.insert(
                id: id,
                itemPedidoId: itemPedidoId,
                pedidoId: pedidoId,
                produtoId: produtoId,
                loteId: loteId,
                quantidadeConsumida: quantidadeConsumida,
                quantidadeDevolvida: quantidadeDevolvida,
                custoUnitarioSnapshot: custoUnitarioSnapshot,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          $$AlocacoesLotePedidoTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({
            pedidoId = false,
            produtoId = false,
            loteId = false,
          }) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                if (pedidoId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.pedidoId,
                            referencedTable:
                                $$AlocacoesLotePedidoTableReferences
                                    ._pedidoIdTable(db),
                            referencedColumn:
                                $$AlocacoesLotePedidoTableReferences
                                    ._pedidoIdTable(db)
                                    .id,
                          )
                          as T;
                }
                if (produtoId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.produtoId,
                            referencedTable:
                                $$AlocacoesLotePedidoTableReferences
                                    ._produtoIdTable(db),
                            referencedColumn:
                                $$AlocacoesLotePedidoTableReferences
                                    ._produtoIdTable(db)
                                    .id,
                          )
                          as T;
                }
                if (loteId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.loteId,
                            referencedTable:
                                $$AlocacoesLotePedidoTableReferences
                                    ._loteIdTable(db),
                            referencedColumn:
                                $$AlocacoesLotePedidoTableReferences
                                    ._loteIdTable(db)
                                    .id,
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

typedef $$AlocacoesLotePedidoTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlocacoesLotePedidoTable,
      AlocacoesLotePedidoData,
      $$AlocacoesLotePedidoTableFilterComposer,
      $$AlocacoesLotePedidoTableOrderingComposer,
      $$AlocacoesLotePedidoTableAnnotationComposer,
      $$AlocacoesLotePedidoTableCreateCompanionBuilder,
      $$AlocacoesLotePedidoTableUpdateCompanionBuilder,
      (AlocacoesLotePedidoData, $$AlocacoesLotePedidoTableReferences),
      AlocacoesLotePedidoData,
      PrefetchHooks Function({bool pedidoId, bool produtoId, bool loteId})
    >;
typedef $$FechamentosCaixaTableCreateCompanionBuilder =
    FechamentosCaixaCompanion Function({
      Value<int> id,
      required int caixaId,
      required String dataFechamento,
      required double saldoInicial,
      required double saldoFinal,
      required double receitaEc,
      required double receitaM,
      required double receitaTotal,
      required int totalPedidos,
      Value<String?> resumo,
      Value<DateTime> createdAt,
    });
typedef $$FechamentosCaixaTableUpdateCompanionBuilder =
    FechamentosCaixaCompanion Function({
      Value<int> id,
      Value<int> caixaId,
      Value<String> dataFechamento,
      Value<double> saldoInicial,
      Value<double> saldoFinal,
      Value<double> receitaEc,
      Value<double> receitaM,
      Value<double> receitaTotal,
      Value<int> totalPedidos,
      Value<String?> resumo,
      Value<DateTime> createdAt,
    });

final class $$FechamentosCaixaTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $FechamentosCaixaTable,
          FechamentosCaixaData
        > {
  $$FechamentosCaixaTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CaixaTable _caixaIdTable(_$AppDatabase db) => db.caixa.createAlias(
    $_aliasNameGenerator(db.fechamentosCaixa.caixaId, db.caixa.id),
  );

  $$CaixaTableProcessedTableManager get caixaId {
    final $_column = $_itemColumn<int>('caixa_id')!;

    final manager = $$CaixaTableTableManager(
      $_db,
      $_db.caixa,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_caixaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FechamentosCaixaTableFilterComposer
    extends Composer<_$AppDatabase, $FechamentosCaixaTable> {
  $$FechamentosCaixaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dataFechamento => $composableBuilder(
    column: $table.dataFechamento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get saldoInicial => $composableBuilder(
    column: $table.saldoInicial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get saldoFinal => $composableBuilder(
    column: $table.saldoFinal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get receitaEc => $composableBuilder(
    column: $table.receitaEc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get receitaM => $composableBuilder(
    column: $table.receitaM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get receitaTotal => $composableBuilder(
    column: $table.receitaTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalPedidos => $composableBuilder(
    column: $table.totalPedidos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resumo => $composableBuilder(
    column: $table.resumo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CaixaTableFilterComposer get caixaId {
    final $$CaixaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caixaId,
      referencedTable: $db.caixa,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CaixaTableFilterComposer(
            $db: $db,
            $table: $db.caixa,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FechamentosCaixaTableOrderingComposer
    extends Composer<_$AppDatabase, $FechamentosCaixaTable> {
  $$FechamentosCaixaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dataFechamento => $composableBuilder(
    column: $table.dataFechamento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get saldoInicial => $composableBuilder(
    column: $table.saldoInicial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get saldoFinal => $composableBuilder(
    column: $table.saldoFinal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get receitaEc => $composableBuilder(
    column: $table.receitaEc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get receitaM => $composableBuilder(
    column: $table.receitaM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get receitaTotal => $composableBuilder(
    column: $table.receitaTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalPedidos => $composableBuilder(
    column: $table.totalPedidos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resumo => $composableBuilder(
    column: $table.resumo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CaixaTableOrderingComposer get caixaId {
    final $$CaixaTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caixaId,
      referencedTable: $db.caixa,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CaixaTableOrderingComposer(
            $db: $db,
            $table: $db.caixa,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FechamentosCaixaTableAnnotationComposer
    extends Composer<_$AppDatabase, $FechamentosCaixaTable> {
  $$FechamentosCaixaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dataFechamento => $composableBuilder(
    column: $table.dataFechamento,
    builder: (column) => column,
  );

  GeneratedColumn<double> get saldoInicial => $composableBuilder(
    column: $table.saldoInicial,
    builder: (column) => column,
  );

  GeneratedColumn<double> get saldoFinal => $composableBuilder(
    column: $table.saldoFinal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get receitaEc =>
      $composableBuilder(column: $table.receitaEc, builder: (column) => column);

  GeneratedColumn<double> get receitaM =>
      $composableBuilder(column: $table.receitaM, builder: (column) => column);

  GeneratedColumn<double> get receitaTotal => $composableBuilder(
    column: $table.receitaTotal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalPedidos => $composableBuilder(
    column: $table.totalPedidos,
    builder: (column) => column,
  );

  GeneratedColumn<String> get resumo =>
      $composableBuilder(column: $table.resumo, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CaixaTableAnnotationComposer get caixaId {
    final $$CaixaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caixaId,
      referencedTable: $db.caixa,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CaixaTableAnnotationComposer(
            $db: $db,
            $table: $db.caixa,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FechamentosCaixaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FechamentosCaixaTable,
          FechamentosCaixaData,
          $$FechamentosCaixaTableFilterComposer,
          $$FechamentosCaixaTableOrderingComposer,
          $$FechamentosCaixaTableAnnotationComposer,
          $$FechamentosCaixaTableCreateCompanionBuilder,
          $$FechamentosCaixaTableUpdateCompanionBuilder,
          (FechamentosCaixaData, $$FechamentosCaixaTableReferences),
          FechamentosCaixaData,
          PrefetchHooks Function({bool caixaId})
        > {
  $$FechamentosCaixaTableTableManager(
    _$AppDatabase db,
    $FechamentosCaixaTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () =>
                  $$FechamentosCaixaTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$FechamentosCaixaTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$FechamentosCaixaTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> caixaId = const Value.absent(),
                Value<String> dataFechamento = const Value.absent(),
                Value<double> saldoInicial = const Value.absent(),
                Value<double> saldoFinal = const Value.absent(),
                Value<double> receitaEc = const Value.absent(),
                Value<double> receitaM = const Value.absent(),
                Value<double> receitaTotal = const Value.absent(),
                Value<int> totalPedidos = const Value.absent(),
                Value<String?> resumo = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => FechamentosCaixaCompanion(
                id: id,
                caixaId: caixaId,
                dataFechamento: dataFechamento,
                saldoInicial: saldoInicial,
                saldoFinal: saldoFinal,
                receitaEc: receitaEc,
                receitaM: receitaM,
                receitaTotal: receitaTotal,
                totalPedidos: totalPedidos,
                resumo: resumo,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int caixaId,
                required String dataFechamento,
                required double saldoInicial,
                required double saldoFinal,
                required double receitaEc,
                required double receitaM,
                required double receitaTotal,
                required int totalPedidos,
                Value<String?> resumo = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => FechamentosCaixaCompanion.insert(
                id: id,
                caixaId: caixaId,
                dataFechamento: dataFechamento,
                saldoInicial: saldoInicial,
                saldoFinal: saldoFinal,
                receitaEc: receitaEc,
                receitaM: receitaM,
                receitaTotal: receitaTotal,
                totalPedidos: totalPedidos,
                resumo: resumo,
                createdAt: createdAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          $$FechamentosCaixaTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({caixaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                if (caixaId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.caixaId,
                            referencedTable: $$FechamentosCaixaTableReferences
                                ._caixaIdTable(db),
                            referencedColumn:
                                $$FechamentosCaixaTableReferences
                                    ._caixaIdTable(db)
                                    .id,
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

typedef $$FechamentosCaixaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FechamentosCaixaTable,
      FechamentosCaixaData,
      $$FechamentosCaixaTableFilterComposer,
      $$FechamentosCaixaTableOrderingComposer,
      $$FechamentosCaixaTableAnnotationComposer,
      $$FechamentosCaixaTableCreateCompanionBuilder,
      $$FechamentosCaixaTableUpdateCompanionBuilder,
      (FechamentosCaixaData, $$FechamentosCaixaTableReferences),
      FechamentosCaixaData,
      PrefetchHooks Function({bool caixaId})
    >;
typedef $$RelatoriosTableCreateCompanionBuilder =
    RelatoriosCompanion Function({
      Value<int> id,
      required String tipo,
      required String dataInicio,
      required String dataFim,
      Value<String?> filtroEcM,
      Value<double> receitaTotal,
      Value<int> totalPedidos,
      Value<int> produtosVendidos,
      Value<double> ticketMedio,
      Value<double> lucroEstimado,
      Value<String?> dadosJson,
      Value<DateTime> createdAt,
    });
typedef $$RelatoriosTableUpdateCompanionBuilder =
    RelatoriosCompanion Function({
      Value<int> id,
      Value<String> tipo,
      Value<String> dataInicio,
      Value<String> dataFim,
      Value<String?> filtroEcM,
      Value<double> receitaTotal,
      Value<int> totalPedidos,
      Value<int> produtosVendidos,
      Value<double> ticketMedio,
      Value<double> lucroEstimado,
      Value<String?> dadosJson,
      Value<DateTime> createdAt,
    });

class $$RelatoriosTableFilterComposer
    extends Composer<_$AppDatabase, $RelatoriosTable> {
  $$RelatoriosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dataInicio => $composableBuilder(
    column: $table.dataInicio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dataFim => $composableBuilder(
    column: $table.dataFim,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filtroEcM => $composableBuilder(
    column: $table.filtroEcM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get receitaTotal => $composableBuilder(
    column: $table.receitaTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalPedidos => $composableBuilder(
    column: $table.totalPedidos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get produtosVendidos => $composableBuilder(
    column: $table.produtosVendidos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ticketMedio => $composableBuilder(
    column: $table.ticketMedio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lucroEstimado => $composableBuilder(
    column: $table.lucroEstimado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dadosJson => $composableBuilder(
    column: $table.dadosJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RelatoriosTableOrderingComposer
    extends Composer<_$AppDatabase, $RelatoriosTable> {
  $$RelatoriosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dataInicio => $composableBuilder(
    column: $table.dataInicio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dataFim => $composableBuilder(
    column: $table.dataFim,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filtroEcM => $composableBuilder(
    column: $table.filtroEcM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get receitaTotal => $composableBuilder(
    column: $table.receitaTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalPedidos => $composableBuilder(
    column: $table.totalPedidos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get produtosVendidos => $composableBuilder(
    column: $table.produtosVendidos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ticketMedio => $composableBuilder(
    column: $table.ticketMedio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lucroEstimado => $composableBuilder(
    column: $table.lucroEstimado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dadosJson => $composableBuilder(
    column: $table.dadosJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RelatoriosTableAnnotationComposer
    extends Composer<_$AppDatabase, $RelatoriosTable> {
  $$RelatoriosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get dataInicio => $composableBuilder(
    column: $table.dataInicio,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dataFim =>
      $composableBuilder(column: $table.dataFim, builder: (column) => column);

  GeneratedColumn<String> get filtroEcM =>
      $composableBuilder(column: $table.filtroEcM, builder: (column) => column);

  GeneratedColumn<double> get receitaTotal => $composableBuilder(
    column: $table.receitaTotal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalPedidos => $composableBuilder(
    column: $table.totalPedidos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get produtosVendidos => $composableBuilder(
    column: $table.produtosVendidos,
    builder: (column) => column,
  );

  GeneratedColumn<double> get ticketMedio => $composableBuilder(
    column: $table.ticketMedio,
    builder: (column) => column,
  );

  GeneratedColumn<double> get lucroEstimado => $composableBuilder(
    column: $table.lucroEstimado,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dadosJson =>
      $composableBuilder(column: $table.dadosJson, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$RelatoriosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RelatoriosTable,
          Relatorio,
          $$RelatoriosTableFilterComposer,
          $$RelatoriosTableOrderingComposer,
          $$RelatoriosTableAnnotationComposer,
          $$RelatoriosTableCreateCompanionBuilder,
          $$RelatoriosTableUpdateCompanionBuilder,
          (
            Relatorio,
            BaseReferences<_$AppDatabase, $RelatoriosTable, Relatorio>,
          ),
          Relatorio,
          PrefetchHooks Function()
        > {
  $$RelatoriosTableTableManager(_$AppDatabase db, $RelatoriosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$RelatoriosTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$RelatoriosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$RelatoriosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<String> dataInicio = const Value.absent(),
                Value<String> dataFim = const Value.absent(),
                Value<String?> filtroEcM = const Value.absent(),
                Value<double> receitaTotal = const Value.absent(),
                Value<int> totalPedidos = const Value.absent(),
                Value<int> produtosVendidos = const Value.absent(),
                Value<double> ticketMedio = const Value.absent(),
                Value<double> lucroEstimado = const Value.absent(),
                Value<String?> dadosJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => RelatoriosCompanion(
                id: id,
                tipo: tipo,
                dataInicio: dataInicio,
                dataFim: dataFim,
                filtroEcM: filtroEcM,
                receitaTotal: receitaTotal,
                totalPedidos: totalPedidos,
                produtosVendidos: produtosVendidos,
                ticketMedio: ticketMedio,
                lucroEstimado: lucroEstimado,
                dadosJson: dadosJson,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String tipo,
                required String dataInicio,
                required String dataFim,
                Value<String?> filtroEcM = const Value.absent(),
                Value<double> receitaTotal = const Value.absent(),
                Value<int> totalPedidos = const Value.absent(),
                Value<int> produtosVendidos = const Value.absent(),
                Value<double> ticketMedio = const Value.absent(),
                Value<double> lucroEstimado = const Value.absent(),
                Value<String?> dadosJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => RelatoriosCompanion.insert(
                id: id,
                tipo: tipo,
                dataInicio: dataInicio,
                dataFim: dataFim,
                filtroEcM: filtroEcM,
                receitaTotal: receitaTotal,
                totalPedidos: totalPedidos,
                produtosVendidos: produtosVendidos,
                ticketMedio: ticketMedio,
                lucroEstimado: lucroEstimado,
                dadosJson: dadosJson,
                createdAt: createdAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RelatoriosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RelatoriosTable,
      Relatorio,
      $$RelatoriosTableFilterComposer,
      $$RelatoriosTableOrderingComposer,
      $$RelatoriosTableAnnotationComposer,
      $$RelatoriosTableCreateCompanionBuilder,
      $$RelatoriosTableUpdateCompanionBuilder,
      (Relatorio, BaseReferences<_$AppDatabase, $RelatoriosTable, Relatorio>),
      Relatorio,
      PrefetchHooks Function()
    >;
typedef $$ConfiguracoesTableCreateCompanionBuilder =
    ConfiguracoesCompanion Function({
      Value<int> id,
      required String chave,
      required String valor,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
    });
typedef $$ConfiguracoesTableUpdateCompanionBuilder =
    ConfiguracoesCompanion Function({
      Value<int> id,
      Value<String> chave,
      Value<String> valor,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
    });

class $$ConfiguracoesTableFilterComposer
    extends Composer<_$AppDatabase, $ConfiguracoesTable> {
  $$ConfiguracoesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chave => $composableBuilder(
    column: $table.chave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ConfiguracoesTableOrderingComposer
    extends Composer<_$AppDatabase, $ConfiguracoesTable> {
  $$ConfiguracoesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chave => $composableBuilder(
    column: $table.chave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConfiguracoesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConfiguracoesTable> {
  $$ConfiguracoesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get chave =>
      $composableBuilder(column: $table.chave, builder: (column) => column);

  GeneratedColumn<String> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ConfiguracoesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConfiguracoesTable,
          Configuracoe,
          $$ConfiguracoesTableFilterComposer,
          $$ConfiguracoesTableOrderingComposer,
          $$ConfiguracoesTableAnnotationComposer,
          $$ConfiguracoesTableCreateCompanionBuilder,
          $$ConfiguracoesTableUpdateCompanionBuilder,
          (
            Configuracoe,
            BaseReferences<_$AppDatabase, $ConfiguracoesTable, Configuracoe>,
          ),
          Configuracoe,
          PrefetchHooks Function()
        > {
  $$ConfiguracoesTableTableManager(_$AppDatabase db, $ConfiguracoesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$ConfiguracoesTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () =>
                  $$ConfiguracoesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$ConfiguracoesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> chave = const Value.absent(),
                Value<String> valor = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => ConfiguracoesCompanion(
                id: id,
                chave: chave,
                valor: valor,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String chave,
                required String valor,
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => ConfiguracoesCompanion.insert(
                id: id,
                chave: chave,
                valor: valor,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConfiguracoesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConfiguracoesTable,
      Configuracoe,
      $$ConfiguracoesTableFilterComposer,
      $$ConfiguracoesTableOrderingComposer,
      $$ConfiguracoesTableAnnotationComposer,
      $$ConfiguracoesTableCreateCompanionBuilder,
      $$ConfiguracoesTableUpdateCompanionBuilder,
      (
        Configuracoe,
        BaseReferences<_$AppDatabase, $ConfiguracoesTable, Configuracoe>,
      ),
      Configuracoe,
      PrefetchHooks Function()
    >;
typedef $$HistoricoTableCreateCompanionBuilder =
    HistoricoCompanion Function({
      Value<int> id,
      required String entidade,
      Value<int?> entidadeId,
      required String acao,
      Value<String?> dadosAnteriores,
      Value<String?> dadosNovos,
      Value<DateTime> createdAt,
    });
typedef $$HistoricoTableUpdateCompanionBuilder =
    HistoricoCompanion Function({
      Value<int> id,
      Value<String> entidade,
      Value<int?> entidadeId,
      Value<String> acao,
      Value<String?> dadosAnteriores,
      Value<String?> dadosNovos,
      Value<DateTime> createdAt,
    });

class $$HistoricoTableFilterComposer
    extends Composer<_$AppDatabase, $HistoricoTable> {
  $$HistoricoTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entidade => $composableBuilder(
    column: $table.entidade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get entidadeId => $composableBuilder(
    column: $table.entidadeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get acao => $composableBuilder(
    column: $table.acao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dadosAnteriores => $composableBuilder(
    column: $table.dadosAnteriores,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dadosNovos => $composableBuilder(
    column: $table.dadosNovos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HistoricoTableOrderingComposer
    extends Composer<_$AppDatabase, $HistoricoTable> {
  $$HistoricoTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entidade => $composableBuilder(
    column: $table.entidade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get entidadeId => $composableBuilder(
    column: $table.entidadeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get acao => $composableBuilder(
    column: $table.acao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dadosAnteriores => $composableBuilder(
    column: $table.dadosAnteriores,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dadosNovos => $composableBuilder(
    column: $table.dadosNovos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HistoricoTableAnnotationComposer
    extends Composer<_$AppDatabase, $HistoricoTable> {
  $$HistoricoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entidade =>
      $composableBuilder(column: $table.entidade, builder: (column) => column);

  GeneratedColumn<int> get entidadeId => $composableBuilder(
    column: $table.entidadeId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get acao =>
      $composableBuilder(column: $table.acao, builder: (column) => column);

  GeneratedColumn<String> get dadosAnteriores => $composableBuilder(
    column: $table.dadosAnteriores,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dadosNovos => $composableBuilder(
    column: $table.dadosNovos,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$HistoricoTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HistoricoTable,
          HistoricoData,
          $$HistoricoTableFilterComposer,
          $$HistoricoTableOrderingComposer,
          $$HistoricoTableAnnotationComposer,
          $$HistoricoTableCreateCompanionBuilder,
          $$HistoricoTableUpdateCompanionBuilder,
          (
            HistoricoData,
            BaseReferences<_$AppDatabase, $HistoricoTable, HistoricoData>,
          ),
          HistoricoData,
          PrefetchHooks Function()
        > {
  $$HistoricoTableTableManager(_$AppDatabase db, $HistoricoTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$HistoricoTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$HistoricoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$HistoricoTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> entidade = const Value.absent(),
                Value<int?> entidadeId = const Value.absent(),
                Value<String> acao = const Value.absent(),
                Value<String?> dadosAnteriores = const Value.absent(),
                Value<String?> dadosNovos = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => HistoricoCompanion(
                id: id,
                entidade: entidade,
                entidadeId: entidadeId,
                acao: acao,
                dadosAnteriores: dadosAnteriores,
                dadosNovos: dadosNovos,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String entidade,
                Value<int?> entidadeId = const Value.absent(),
                required String acao,
                Value<String?> dadosAnteriores = const Value.absent(),
                Value<String?> dadosNovos = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => HistoricoCompanion.insert(
                id: id,
                entidade: entidade,
                entidadeId: entidadeId,
                acao: acao,
                dadosAnteriores: dadosAnteriores,
                dadosNovos: dadosNovos,
                createdAt: createdAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HistoricoTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HistoricoTable,
      HistoricoData,
      $$HistoricoTableFilterComposer,
      $$HistoricoTableOrderingComposer,
      $$HistoricoTableAnnotationComposer,
      $$HistoricoTableCreateCompanionBuilder,
      $$HistoricoTableUpdateCompanionBuilder,
      (
        HistoricoData,
        BaseReferences<_$AppDatabase, $HistoricoTable, HistoricoData>,
      ),
      HistoricoData,
      PrefetchHooks Function()
    >;
typedef $$UsuariosTableCreateCompanionBuilder =
    UsuariosCompanion Function({
      Value<int> id,
      required String nome,
      Value<String?> email,
      Value<String?> senhaHash,
      Value<String> papel,
      Value<bool> ativo,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
    });
typedef $$UsuariosTableUpdateCompanionBuilder =
    UsuariosCompanion Function({
      Value<int> id,
      Value<String> nome,
      Value<String?> email,
      Value<String?> senhaHash,
      Value<String> papel,
      Value<bool> ativo,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
    });

class $$UsuariosTableFilterComposer
    extends Composer<_$AppDatabase, $UsuariosTable> {
  $$UsuariosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senhaHash => $composableBuilder(
    column: $table.senhaHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get papel => $composableBuilder(
    column: $table.papel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ativo => $composableBuilder(
    column: $table.ativo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UsuariosTableOrderingComposer
    extends Composer<_$AppDatabase, $UsuariosTable> {
  $$UsuariosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senhaHash => $composableBuilder(
    column: $table.senhaHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get papel => $composableBuilder(
    column: $table.papel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ativo => $composableBuilder(
    column: $table.ativo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsuariosTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsuariosTable> {
  $$UsuariosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get senhaHash =>
      $composableBuilder(column: $table.senhaHash, builder: (column) => column);

  GeneratedColumn<String> get papel =>
      $composableBuilder(column: $table.papel, builder: (column) => column);

  GeneratedColumn<bool> get ativo =>
      $composableBuilder(column: $table.ativo, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UsuariosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsuariosTable,
          Usuario,
          $$UsuariosTableFilterComposer,
          $$UsuariosTableOrderingComposer,
          $$UsuariosTableAnnotationComposer,
          $$UsuariosTableCreateCompanionBuilder,
          $$UsuariosTableUpdateCompanionBuilder,
          (Usuario, BaseReferences<_$AppDatabase, $UsuariosTable, Usuario>),
          Usuario,
          PrefetchHooks Function()
        > {
  $$UsuariosTableTableManager(_$AppDatabase db, $UsuariosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$UsuariosTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$UsuariosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$UsuariosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> senhaHash = const Value.absent(),
                Value<String> papel = const Value.absent(),
                Value<bool> ativo = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => UsuariosCompanion(
                id: id,
                nome: nome,
                email: email,
                senhaHash: senhaHash,
                papel: papel,
                ativo: ativo,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nome,
                Value<String?> email = const Value.absent(),
                Value<String?> senhaHash = const Value.absent(),
                Value<String> papel = const Value.absent(),
                Value<bool> ativo = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => UsuariosCompanion.insert(
                id: id,
                nome: nome,
                email: email,
                senhaHash: senhaHash,
                papel: papel,
                ativo: ativo,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UsuariosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsuariosTable,
      Usuario,
      $$UsuariosTableFilterComposer,
      $$UsuariosTableOrderingComposer,
      $$UsuariosTableAnnotationComposer,
      $$UsuariosTableCreateCompanionBuilder,
      $$UsuariosTableUpdateCompanionBuilder,
      (Usuario, BaseReferences<_$AppDatabase, $UsuariosTable, Usuario>),
      Usuario,
      PrefetchHooks Function()
    >;
typedef $$KPIsTableCreateCompanionBuilder =
    KPIsCompanion Function({
      Value<int> id,
      required String dataReferencia,
      required String tipo,
      Value<double> receitaEc,
      Value<double> receitaM,
      Value<double> receitaTotal,
      Value<int> totalPedidos,
      Value<double> ticketMedio,
      Value<int> produtosVendidos,
      Value<double> custoProdutos,
      Value<double> totalDespesas,
      Value<double> totalDescontos,
      Value<double> lucroEstimado,
      Value<DateTime> createdAt,
    });
typedef $$KPIsTableUpdateCompanionBuilder =
    KPIsCompanion Function({
      Value<int> id,
      Value<String> dataReferencia,
      Value<String> tipo,
      Value<double> receitaEc,
      Value<double> receitaM,
      Value<double> receitaTotal,
      Value<int> totalPedidos,
      Value<double> ticketMedio,
      Value<int> produtosVendidos,
      Value<double> custoProdutos,
      Value<double> totalDespesas,
      Value<double> totalDescontos,
      Value<double> lucroEstimado,
      Value<DateTime> createdAt,
    });

class $$KPIsTableFilterComposer extends Composer<_$AppDatabase, $KPIsTable> {
  $$KPIsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dataReferencia => $composableBuilder(
    column: $table.dataReferencia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get receitaEc => $composableBuilder(
    column: $table.receitaEc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get receitaM => $composableBuilder(
    column: $table.receitaM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get receitaTotal => $composableBuilder(
    column: $table.receitaTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalPedidos => $composableBuilder(
    column: $table.totalPedidos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ticketMedio => $composableBuilder(
    column: $table.ticketMedio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get produtosVendidos => $composableBuilder(
    column: $table.produtosVendidos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get custoProdutos => $composableBuilder(
    column: $table.custoProdutos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalDespesas => $composableBuilder(
    column: $table.totalDespesas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalDescontos => $composableBuilder(
    column: $table.totalDescontos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lucroEstimado => $composableBuilder(
    column: $table.lucroEstimado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KPIsTableOrderingComposer extends Composer<_$AppDatabase, $KPIsTable> {
  $$KPIsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dataReferencia => $composableBuilder(
    column: $table.dataReferencia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get receitaEc => $composableBuilder(
    column: $table.receitaEc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get receitaM => $composableBuilder(
    column: $table.receitaM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get receitaTotal => $composableBuilder(
    column: $table.receitaTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalPedidos => $composableBuilder(
    column: $table.totalPedidos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ticketMedio => $composableBuilder(
    column: $table.ticketMedio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get produtosVendidos => $composableBuilder(
    column: $table.produtosVendidos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get custoProdutos => $composableBuilder(
    column: $table.custoProdutos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalDespesas => $composableBuilder(
    column: $table.totalDespesas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalDescontos => $composableBuilder(
    column: $table.totalDescontos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lucroEstimado => $composableBuilder(
    column: $table.lucroEstimado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KPIsTableAnnotationComposer
    extends Composer<_$AppDatabase, $KPIsTable> {
  $$KPIsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dataReferencia => $composableBuilder(
    column: $table.dataReferencia,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<double> get receitaEc =>
      $composableBuilder(column: $table.receitaEc, builder: (column) => column);

  GeneratedColumn<double> get receitaM =>
      $composableBuilder(column: $table.receitaM, builder: (column) => column);

  GeneratedColumn<double> get receitaTotal => $composableBuilder(
    column: $table.receitaTotal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalPedidos => $composableBuilder(
    column: $table.totalPedidos,
    builder: (column) => column,
  );

  GeneratedColumn<double> get ticketMedio => $composableBuilder(
    column: $table.ticketMedio,
    builder: (column) => column,
  );

  GeneratedColumn<int> get produtosVendidos => $composableBuilder(
    column: $table.produtosVendidos,
    builder: (column) => column,
  );

  GeneratedColumn<double> get custoProdutos => $composableBuilder(
    column: $table.custoProdutos,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalDespesas => $composableBuilder(
    column: $table.totalDespesas,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalDescontos => $composableBuilder(
    column: $table.totalDescontos,
    builder: (column) => column,
  );

  GeneratedColumn<double> get lucroEstimado => $composableBuilder(
    column: $table.lucroEstimado,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$KPIsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KPIsTable,
          KPI,
          $$KPIsTableFilterComposer,
          $$KPIsTableOrderingComposer,
          $$KPIsTableAnnotationComposer,
          $$KPIsTableCreateCompanionBuilder,
          $$KPIsTableUpdateCompanionBuilder,
          (KPI, BaseReferences<_$AppDatabase, $KPIsTable, KPI>),
          KPI,
          PrefetchHooks Function()
        > {
  $$KPIsTableTableManager(_$AppDatabase db, $KPIsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$KPIsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$KPIsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$KPIsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> dataReferencia = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<double> receitaEc = const Value.absent(),
                Value<double> receitaM = const Value.absent(),
                Value<double> receitaTotal = const Value.absent(),
                Value<int> totalPedidos = const Value.absent(),
                Value<double> ticketMedio = const Value.absent(),
                Value<int> produtosVendidos = const Value.absent(),
                Value<double> custoProdutos = const Value.absent(),
                Value<double> totalDespesas = const Value.absent(),
                Value<double> totalDescontos = const Value.absent(),
                Value<double> lucroEstimado = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => KPIsCompanion(
                id: id,
                dataReferencia: dataReferencia,
                tipo: tipo,
                receitaEc: receitaEc,
                receitaM: receitaM,
                receitaTotal: receitaTotal,
                totalPedidos: totalPedidos,
                ticketMedio: ticketMedio,
                produtosVendidos: produtosVendidos,
                custoProdutos: custoProdutos,
                totalDespesas: totalDespesas,
                totalDescontos: totalDescontos,
                lucroEstimado: lucroEstimado,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String dataReferencia,
                required String tipo,
                Value<double> receitaEc = const Value.absent(),
                Value<double> receitaM = const Value.absent(),
                Value<double> receitaTotal = const Value.absent(),
                Value<int> totalPedidos = const Value.absent(),
                Value<double> ticketMedio = const Value.absent(),
                Value<int> produtosVendidos = const Value.absent(),
                Value<double> custoProdutos = const Value.absent(),
                Value<double> totalDespesas = const Value.absent(),
                Value<double> totalDescontos = const Value.absent(),
                Value<double> lucroEstimado = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => KPIsCompanion.insert(
                id: id,
                dataReferencia: dataReferencia,
                tipo: tipo,
                receitaEc: receitaEc,
                receitaM: receitaM,
                receitaTotal: receitaTotal,
                totalPedidos: totalPedidos,
                ticketMedio: ticketMedio,
                produtosVendidos: produtosVendidos,
                custoProdutos: custoProdutos,
                totalDespesas: totalDespesas,
                totalDescontos: totalDescontos,
                lucroEstimado: lucroEstimado,
                createdAt: createdAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KPIsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KPIsTable,
      KPI,
      $$KPIsTableFilterComposer,
      $$KPIsTableOrderingComposer,
      $$KPIsTableAnnotationComposer,
      $$KPIsTableCreateCompanionBuilder,
      $$KPIsTableUpdateCompanionBuilder,
      (KPI, BaseReferences<_$AppDatabase, $KPIsTable, KPI>),
      KPI,
      PrefetchHooks Function()
    >;
typedef $$InsumosTableCreateCompanionBuilder =
    InsumosCompanion Function({
      Value<int> id,
      required String nome,
      required String unidade,
      Value<double> precoAtual,
      Value<String?> descricao,
      Value<String> responsavel,
      Value<bool> ativo,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
    });
typedef $$InsumosTableUpdateCompanionBuilder =
    InsumosCompanion Function({
      Value<int> id,
      Value<String> nome,
      Value<String> unidade,
      Value<double> precoAtual,
      Value<String?> descricao,
      Value<String> responsavel,
      Value<bool> ativo,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
    });

final class $$InsumosTableReferences
    extends BaseReferences<_$AppDatabase, $InsumosTable, Insumo> {
  $$InsumosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ComprasInsumosTable, List<ComprasInsumo>>
  _comprasInsumosRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.comprasInsumos,
    aliasName: $_aliasNameGenerator(db.insumos.id, db.comprasInsumos.insumoId),
  );

  $$ComprasInsumosTableProcessedTableManager get comprasInsumosRefs {
    final manager = $$ComprasInsumosTableTableManager(
      $_db,
      $_db.comprasInsumos,
    ).filter((f) => f.insumoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_comprasInsumosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ProdutoInsumosTable, List<ProdutoInsumo>>
  _produtoInsumosRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.produtoInsumos,
    aliasName: $_aliasNameGenerator(db.insumos.id, db.produtoInsumos.insumoId),
  );

  $$ProdutoInsumosTableProcessedTableManager get produtoInsumosRefs {
    final manager = $$ProdutoInsumosTableTableManager(
      $_db,
      $_db.produtoInsumos,
    ).filter((f) => f.insumoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_produtoInsumosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DespesasTable, List<Despesa>> _despesasRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.despesas,
    aliasName: $_aliasNameGenerator(db.insumos.id, db.despesas.insumoId),
  );

  $$DespesasTableProcessedTableManager get despesasRefs {
    final manager = $$DespesasTableTableManager(
      $_db,
      $_db.despesas,
    ).filter((f) => f.insumoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_despesasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$InsumosTableFilterComposer
    extends Composer<_$AppDatabase, $InsumosTable> {
  $$InsumosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unidade => $composableBuilder(
    column: $table.unidade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get precoAtual => $composableBuilder(
    column: $table.precoAtual,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get responsavel => $composableBuilder(
    column: $table.responsavel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ativo => $composableBuilder(
    column: $table.ativo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> comprasInsumosRefs(
    Expression<bool> Function($$ComprasInsumosTableFilterComposer f) f,
  ) {
    final $$ComprasInsumosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.comprasInsumos,
      getReferencedColumn: (t) => t.insumoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComprasInsumosTableFilterComposer(
            $db: $db,
            $table: $db.comprasInsumos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> produtoInsumosRefs(
    Expression<bool> Function($$ProdutoInsumosTableFilterComposer f) f,
  ) {
    final $$ProdutoInsumosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.produtoInsumos,
      getReferencedColumn: (t) => t.insumoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutoInsumosTableFilterComposer(
            $db: $db,
            $table: $db.produtoInsumos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> despesasRefs(
    Expression<bool> Function($$DespesasTableFilterComposer f) f,
  ) {
    final $$DespesasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.despesas,
      getReferencedColumn: (t) => t.insumoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DespesasTableFilterComposer(
            $db: $db,
            $table: $db.despesas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$InsumosTableOrderingComposer
    extends Composer<_$AppDatabase, $InsumosTable> {
  $$InsumosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unidade => $composableBuilder(
    column: $table.unidade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get precoAtual => $composableBuilder(
    column: $table.precoAtual,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get responsavel => $composableBuilder(
    column: $table.responsavel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ativo => $composableBuilder(
    column: $table.ativo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InsumosTableAnnotationComposer
    extends Composer<_$AppDatabase, $InsumosTable> {
  $$InsumosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get unidade =>
      $composableBuilder(column: $table.unidade, builder: (column) => column);

  GeneratedColumn<double> get precoAtual => $composableBuilder(
    column: $table.precoAtual,
    builder: (column) => column,
  );

  GeneratedColumn<String> get descricao =>
      $composableBuilder(column: $table.descricao, builder: (column) => column);

  GeneratedColumn<String> get responsavel => $composableBuilder(
    column: $table.responsavel,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get ativo =>
      $composableBuilder(column: $table.ativo, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> comprasInsumosRefs<T extends Object>(
    Expression<T> Function($$ComprasInsumosTableAnnotationComposer a) f,
  ) {
    final $$ComprasInsumosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.comprasInsumos,
      getReferencedColumn: (t) => t.insumoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComprasInsumosTableAnnotationComposer(
            $db: $db,
            $table: $db.comprasInsumos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> produtoInsumosRefs<T extends Object>(
    Expression<T> Function($$ProdutoInsumosTableAnnotationComposer a) f,
  ) {
    final $$ProdutoInsumosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.produtoInsumos,
      getReferencedColumn: (t) => t.insumoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutoInsumosTableAnnotationComposer(
            $db: $db,
            $table: $db.produtoInsumos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> despesasRefs<T extends Object>(
    Expression<T> Function($$DespesasTableAnnotationComposer a) f,
  ) {
    final $$DespesasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.despesas,
      getReferencedColumn: (t) => t.insumoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DespesasTableAnnotationComposer(
            $db: $db,
            $table: $db.despesas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$InsumosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InsumosTable,
          Insumo,
          $$InsumosTableFilterComposer,
          $$InsumosTableOrderingComposer,
          $$InsumosTableAnnotationComposer,
          $$InsumosTableCreateCompanionBuilder,
          $$InsumosTableUpdateCompanionBuilder,
          (Insumo, $$InsumosTableReferences),
          Insumo,
          PrefetchHooks Function({
            bool comprasInsumosRefs,
            bool produtoInsumosRefs,
            bool despesasRefs,
          })
        > {
  $$InsumosTableTableManager(_$AppDatabase db, $InsumosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$InsumosTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$InsumosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$InsumosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String> unidade = const Value.absent(),
                Value<double> precoAtual = const Value.absent(),
                Value<String?> descricao = const Value.absent(),
                Value<String> responsavel = const Value.absent(),
                Value<bool> ativo = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => InsumosCompanion(
                id: id,
                nome: nome,
                unidade: unidade,
                precoAtual: precoAtual,
                descricao: descricao,
                responsavel: responsavel,
                ativo: ativo,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nome,
                required String unidade,
                Value<double> precoAtual = const Value.absent(),
                Value<String?> descricao = const Value.absent(),
                Value<String> responsavel = const Value.absent(),
                Value<bool> ativo = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => InsumosCompanion.insert(
                id: id,
                nome: nome,
                unidade: unidade,
                precoAtual: precoAtual,
                descricao: descricao,
                responsavel: responsavel,
                ativo: ativo,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          $$InsumosTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({
            comprasInsumosRefs = false,
            produtoInsumosRefs = false,
            despesasRefs = false,
          }) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (comprasInsumosRefs) db.comprasInsumos,
                if (produtoInsumosRefs) db.produtoInsumos,
                if (despesasRefs) db.despesas,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (comprasInsumosRefs)
                    await $_getPrefetchedData<
                      Insumo,
                      $InsumosTable,
                      ComprasInsumo
                    >(
                      currentTable: table,
                      referencedTable: $$InsumosTableReferences
                          ._comprasInsumosRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$InsumosTableReferences(
                                db,
                                table,
                                p0,
                              ).comprasInsumosRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.insumoId == item.id,
                          ),
                      typedResults: items,
                    ),
                  if (produtoInsumosRefs)
                    await $_getPrefetchedData<
                      Insumo,
                      $InsumosTable,
                      ProdutoInsumo
                    >(
                      currentTable: table,
                      referencedTable: $$InsumosTableReferences
                          ._produtoInsumosRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$InsumosTableReferences(
                                db,
                                table,
                                p0,
                              ).produtoInsumosRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.insumoId == item.id,
                          ),
                      typedResults: items,
                    ),
                  if (despesasRefs)
                    await $_getPrefetchedData<Insumo, $InsumosTable, Despesa>(
                      currentTable: table,
                      referencedTable: $$InsumosTableReferences
                          ._despesasRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$InsumosTableReferences(
                                db,
                                table,
                                p0,
                              ).despesasRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.insumoId == item.id,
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

typedef $$InsumosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InsumosTable,
      Insumo,
      $$InsumosTableFilterComposer,
      $$InsumosTableOrderingComposer,
      $$InsumosTableAnnotationComposer,
      $$InsumosTableCreateCompanionBuilder,
      $$InsumosTableUpdateCompanionBuilder,
      (Insumo, $$InsumosTableReferences),
      Insumo,
      PrefetchHooks Function({
        bool comprasInsumosRefs,
        bool produtoInsumosRefs,
        bool despesasRefs,
      })
    >;
typedef $$ComprasInsumosTableCreateCompanionBuilder =
    ComprasInsumosCompanion Function({
      Value<int> id,
      required int insumoId,
      required double quantidadeCompra,
      required String unidadeCompra,
      required double valorTotal,
      required double quantidadeBase,
      required double custoUnitarioBase,
      required DateTime dataCompra,
      Value<String?> observacoes,
      Value<DateTime> createdAt,
    });
typedef $$ComprasInsumosTableUpdateCompanionBuilder =
    ComprasInsumosCompanion Function({
      Value<int> id,
      Value<int> insumoId,
      Value<double> quantidadeCompra,
      Value<String> unidadeCompra,
      Value<double> valorTotal,
      Value<double> quantidadeBase,
      Value<double> custoUnitarioBase,
      Value<DateTime> dataCompra,
      Value<String?> observacoes,
      Value<DateTime> createdAt,
    });

final class $$ComprasInsumosTableReferences
    extends BaseReferences<_$AppDatabase, $ComprasInsumosTable, ComprasInsumo> {
  $$ComprasInsumosTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $InsumosTable _insumoIdTable(_$AppDatabase db) =>
      db.insumos.createAlias(
        $_aliasNameGenerator(db.comprasInsumos.insumoId, db.insumos.id),
      );

  $$InsumosTableProcessedTableManager get insumoId {
    final $_column = $_itemColumn<int>('insumo_id')!;

    final manager = $$InsumosTableTableManager(
      $_db,
      $_db.insumos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_insumoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ComprasInsumosTableFilterComposer
    extends Composer<_$AppDatabase, $ComprasInsumosTable> {
  $$ComprasInsumosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantidadeCompra => $composableBuilder(
    column: $table.quantidadeCompra,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unidadeCompra => $composableBuilder(
    column: $table.unidadeCompra,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get valorTotal => $composableBuilder(
    column: $table.valorTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantidadeBase => $composableBuilder(
    column: $table.quantidadeBase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get custoUnitarioBase => $composableBuilder(
    column: $table.custoUnitarioBase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dataCompra => $composableBuilder(
    column: $table.dataCompra,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get observacoes => $composableBuilder(
    column: $table.observacoes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$InsumosTableFilterComposer get insumoId {
    final $$InsumosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.insumoId,
      referencedTable: $db.insumos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InsumosTableFilterComposer(
            $db: $db,
            $table: $db.insumos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ComprasInsumosTableOrderingComposer
    extends Composer<_$AppDatabase, $ComprasInsumosTable> {
  $$ComprasInsumosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantidadeCompra => $composableBuilder(
    column: $table.quantidadeCompra,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unidadeCompra => $composableBuilder(
    column: $table.unidadeCompra,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get valorTotal => $composableBuilder(
    column: $table.valorTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantidadeBase => $composableBuilder(
    column: $table.quantidadeBase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get custoUnitarioBase => $composableBuilder(
    column: $table.custoUnitarioBase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dataCompra => $composableBuilder(
    column: $table.dataCompra,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get observacoes => $composableBuilder(
    column: $table.observacoes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$InsumosTableOrderingComposer get insumoId {
    final $$InsumosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.insumoId,
      referencedTable: $db.insumos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InsumosTableOrderingComposer(
            $db: $db,
            $table: $db.insumos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ComprasInsumosTableAnnotationComposer
    extends Composer<_$AppDatabase, $ComprasInsumosTable> {
  $$ComprasInsumosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get quantidadeCompra => $composableBuilder(
    column: $table.quantidadeCompra,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unidadeCompra => $composableBuilder(
    column: $table.unidadeCompra,
    builder: (column) => column,
  );

  GeneratedColumn<double> get valorTotal => $composableBuilder(
    column: $table.valorTotal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get quantidadeBase => $composableBuilder(
    column: $table.quantidadeBase,
    builder: (column) => column,
  );

  GeneratedColumn<double> get custoUnitarioBase => $composableBuilder(
    column: $table.custoUnitarioBase,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dataCompra => $composableBuilder(
    column: $table.dataCompra,
    builder: (column) => column,
  );

  GeneratedColumn<String> get observacoes => $composableBuilder(
    column: $table.observacoes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$InsumosTableAnnotationComposer get insumoId {
    final $$InsumosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.insumoId,
      referencedTable: $db.insumos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InsumosTableAnnotationComposer(
            $db: $db,
            $table: $db.insumos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ComprasInsumosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ComprasInsumosTable,
          ComprasInsumo,
          $$ComprasInsumosTableFilterComposer,
          $$ComprasInsumosTableOrderingComposer,
          $$ComprasInsumosTableAnnotationComposer,
          $$ComprasInsumosTableCreateCompanionBuilder,
          $$ComprasInsumosTableUpdateCompanionBuilder,
          (ComprasInsumo, $$ComprasInsumosTableReferences),
          ComprasInsumo,
          PrefetchHooks Function({bool insumoId})
        > {
  $$ComprasInsumosTableTableManager(
    _$AppDatabase db,
    $ComprasInsumosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$ComprasInsumosTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () =>
                  $$ComprasInsumosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$ComprasInsumosTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> insumoId = const Value.absent(),
                Value<double> quantidadeCompra = const Value.absent(),
                Value<String> unidadeCompra = const Value.absent(),
                Value<double> valorTotal = const Value.absent(),
                Value<double> quantidadeBase = const Value.absent(),
                Value<double> custoUnitarioBase = const Value.absent(),
                Value<DateTime> dataCompra = const Value.absent(),
                Value<String?> observacoes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ComprasInsumosCompanion(
                id: id,
                insumoId: insumoId,
                quantidadeCompra: quantidadeCompra,
                unidadeCompra: unidadeCompra,
                valorTotal: valorTotal,
                quantidadeBase: quantidadeBase,
                custoUnitarioBase: custoUnitarioBase,
                dataCompra: dataCompra,
                observacoes: observacoes,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int insumoId,
                required double quantidadeCompra,
                required String unidadeCompra,
                required double valorTotal,
                required double quantidadeBase,
                required double custoUnitarioBase,
                required DateTime dataCompra,
                Value<String?> observacoes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ComprasInsumosCompanion.insert(
                id: id,
                insumoId: insumoId,
                quantidadeCompra: quantidadeCompra,
                unidadeCompra: unidadeCompra,
                valorTotal: valorTotal,
                quantidadeBase: quantidadeBase,
                custoUnitarioBase: custoUnitarioBase,
                dataCompra: dataCompra,
                observacoes: observacoes,
                createdAt: createdAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          $$ComprasInsumosTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({insumoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                if (insumoId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.insumoId,
                            referencedTable: $$ComprasInsumosTableReferences
                                ._insumoIdTable(db),
                            referencedColumn:
                                $$ComprasInsumosTableReferences
                                    ._insumoIdTable(db)
                                    .id,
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

typedef $$ComprasInsumosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ComprasInsumosTable,
      ComprasInsumo,
      $$ComprasInsumosTableFilterComposer,
      $$ComprasInsumosTableOrderingComposer,
      $$ComprasInsumosTableAnnotationComposer,
      $$ComprasInsumosTableCreateCompanionBuilder,
      $$ComprasInsumosTableUpdateCompanionBuilder,
      (ComprasInsumo, $$ComprasInsumosTableReferences),
      ComprasInsumo,
      PrefetchHooks Function({bool insumoId})
    >;
typedef $$ProdutoInsumosTableCreateCompanionBuilder =
    ProdutoInsumosCompanion Function({
      Value<int> id,
      required int produtoId,
      required int insumoId,
      required double quantidade,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
    });
typedef $$ProdutoInsumosTableUpdateCompanionBuilder =
    ProdutoInsumosCompanion Function({
      Value<int> id,
      Value<int> produtoId,
      Value<int> insumoId,
      Value<double> quantidade,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
    });

final class $$ProdutoInsumosTableReferences
    extends BaseReferences<_$AppDatabase, $ProdutoInsumosTable, ProdutoInsumo> {
  $$ProdutoInsumosTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProdutosTable _produtoIdTable(_$AppDatabase db) =>
      db.produtos.createAlias(
        $_aliasNameGenerator(db.produtoInsumos.produtoId, db.produtos.id),
      );

  $$ProdutosTableProcessedTableManager get produtoId {
    final $_column = $_itemColumn<int>('produto_id')!;

    final manager = $$ProdutosTableTableManager(
      $_db,
      $_db.produtos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_produtoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $InsumosTable _insumoIdTable(_$AppDatabase db) =>
      db.insumos.createAlias(
        $_aliasNameGenerator(db.produtoInsumos.insumoId, db.insumos.id),
      );

  $$InsumosTableProcessedTableManager get insumoId {
    final $_column = $_itemColumn<int>('insumo_id')!;

    final manager = $$InsumosTableTableManager(
      $_db,
      $_db.insumos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_insumoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProdutoInsumosTableFilterComposer
    extends Composer<_$AppDatabase, $ProdutoInsumosTable> {
  $$ProdutoInsumosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantidade => $composableBuilder(
    column: $table.quantidade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProdutosTableFilterComposer get produtoId {
    final $$ProdutosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produtoId,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableFilterComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InsumosTableFilterComposer get insumoId {
    final $$InsumosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.insumoId,
      referencedTable: $db.insumos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InsumosTableFilterComposer(
            $db: $db,
            $table: $db.insumos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProdutoInsumosTableOrderingComposer
    extends Composer<_$AppDatabase, $ProdutoInsumosTable> {
  $$ProdutoInsumosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantidade => $composableBuilder(
    column: $table.quantidade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProdutosTableOrderingComposer get produtoId {
    final $$ProdutosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produtoId,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableOrderingComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InsumosTableOrderingComposer get insumoId {
    final $$InsumosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.insumoId,
      referencedTable: $db.insumos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InsumosTableOrderingComposer(
            $db: $db,
            $table: $db.insumos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProdutoInsumosTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProdutoInsumosTable> {
  $$ProdutoInsumosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get quantidade => $composableBuilder(
    column: $table.quantidade,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ProdutosTableAnnotationComposer get produtoId {
    final $$ProdutosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produtoId,
      referencedTable: $db.produtos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProdutosTableAnnotationComposer(
            $db: $db,
            $table: $db.produtos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InsumosTableAnnotationComposer get insumoId {
    final $$InsumosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.insumoId,
      referencedTable: $db.insumos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InsumosTableAnnotationComposer(
            $db: $db,
            $table: $db.insumos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProdutoInsumosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProdutoInsumosTable,
          ProdutoInsumo,
          $$ProdutoInsumosTableFilterComposer,
          $$ProdutoInsumosTableOrderingComposer,
          $$ProdutoInsumosTableAnnotationComposer,
          $$ProdutoInsumosTableCreateCompanionBuilder,
          $$ProdutoInsumosTableUpdateCompanionBuilder,
          (ProdutoInsumo, $$ProdutoInsumosTableReferences),
          ProdutoInsumo,
          PrefetchHooks Function({bool produtoId, bool insumoId})
        > {
  $$ProdutoInsumosTableTableManager(
    _$AppDatabase db,
    $ProdutoInsumosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$ProdutoInsumosTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () =>
                  $$ProdutoInsumosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$ProdutoInsumosTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> produtoId = const Value.absent(),
                Value<int> insumoId = const Value.absent(),
                Value<double> quantidade = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => ProdutoInsumosCompanion(
                id: id,
                produtoId: produtoId,
                insumoId: insumoId,
                quantidade: quantidade,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int produtoId,
                required int insumoId,
                required double quantidade,
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => ProdutoInsumosCompanion.insert(
                id: id,
                produtoId: produtoId,
                insumoId: insumoId,
                quantidade: quantidade,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          $$ProdutoInsumosTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({produtoId = false, insumoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                if (produtoId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.produtoId,
                            referencedTable: $$ProdutoInsumosTableReferences
                                ._produtoIdTable(db),
                            referencedColumn:
                                $$ProdutoInsumosTableReferences
                                    ._produtoIdTable(db)
                                    .id,
                          )
                          as T;
                }
                if (insumoId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.insumoId,
                            referencedTable: $$ProdutoInsumosTableReferences
                                ._insumoIdTable(db),
                            referencedColumn:
                                $$ProdutoInsumosTableReferences
                                    ._insumoIdTable(db)
                                    .id,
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

typedef $$ProdutoInsumosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProdutoInsumosTable,
      ProdutoInsumo,
      $$ProdutoInsumosTableFilterComposer,
      $$ProdutoInsumosTableOrderingComposer,
      $$ProdutoInsumosTableAnnotationComposer,
      $$ProdutoInsumosTableCreateCompanionBuilder,
      $$ProdutoInsumosTableUpdateCompanionBuilder,
      (ProdutoInsumo, $$ProdutoInsumosTableReferences),
      ProdutoInsumo,
      PrefetchHooks Function({bool produtoId, bool insumoId})
    >;
typedef $$DespesasTableCreateCompanionBuilder =
    DespesasCompanion Function({
      Value<int> id,
      required String data,
      Value<String> diaOperacional,
      required String tipo,
      required String descricao,
      required double valor,
      Value<int?> insumoId,
      Value<String?> observacoes,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
    });
typedef $$DespesasTableUpdateCompanionBuilder =
    DespesasCompanion Function({
      Value<int> id,
      Value<String> data,
      Value<String> diaOperacional,
      Value<String> tipo,
      Value<String> descricao,
      Value<double> valor,
      Value<int?> insumoId,
      Value<String?> observacoes,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
    });

final class $$DespesasTableReferences
    extends BaseReferences<_$AppDatabase, $DespesasTable, Despesa> {
  $$DespesasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $InsumosTable _insumoIdTable(_$AppDatabase db) => db.insumos
      .createAlias($_aliasNameGenerator(db.despesas.insumoId, db.insumos.id));

  $$InsumosTableProcessedTableManager? get insumoId {
    final $_column = $_itemColumn<int>('insumo_id');
    if ($_column == null) return null;
    final manager = $$InsumosTableTableManager(
      $_db,
      $_db.insumos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_insumoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DespesasTableFilterComposer
    extends Composer<_$AppDatabase, $DespesasTable> {
  $$DespesasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get diaOperacional => $composableBuilder(
    column: $table.diaOperacional,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get observacoes => $composableBuilder(
    column: $table.observacoes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$InsumosTableFilterComposer get insumoId {
    final $$InsumosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.insumoId,
      referencedTable: $db.insumos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InsumosTableFilterComposer(
            $db: $db,
            $table: $db.insumos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DespesasTableOrderingComposer
    extends Composer<_$AppDatabase, $DespesasTable> {
  $$DespesasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get diaOperacional => $composableBuilder(
    column: $table.diaOperacional,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get observacoes => $composableBuilder(
    column: $table.observacoes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$InsumosTableOrderingComposer get insumoId {
    final $$InsumosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.insumoId,
      referencedTable: $db.insumos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InsumosTableOrderingComposer(
            $db: $db,
            $table: $db.insumos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DespesasTableAnnotationComposer
    extends Composer<_$AppDatabase, $DespesasTable> {
  $$DespesasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  GeneratedColumn<String> get diaOperacional => $composableBuilder(
    column: $table.diaOperacional,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get descricao =>
      $composableBuilder(column: $table.descricao, builder: (column) => column);

  GeneratedColumn<double> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);

  GeneratedColumn<String> get observacoes => $composableBuilder(
    column: $table.observacoes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$InsumosTableAnnotationComposer get insumoId {
    final $$InsumosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.insumoId,
      referencedTable: $db.insumos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InsumosTableAnnotationComposer(
            $db: $db,
            $table: $db.insumos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DespesasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DespesasTable,
          Despesa,
          $$DespesasTableFilterComposer,
          $$DespesasTableOrderingComposer,
          $$DespesasTableAnnotationComposer,
          $$DespesasTableCreateCompanionBuilder,
          $$DespesasTableUpdateCompanionBuilder,
          (Despesa, $$DespesasTableReferences),
          Despesa,
          PrefetchHooks Function({bool insumoId})
        > {
  $$DespesasTableTableManager(_$AppDatabase db, $DespesasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$DespesasTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$DespesasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$DespesasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> data = const Value.absent(),
                Value<String> diaOperacional = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<String> descricao = const Value.absent(),
                Value<double> valor = const Value.absent(),
                Value<int?> insumoId = const Value.absent(),
                Value<String?> observacoes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => DespesasCompanion(
                id: id,
                data: data,
                diaOperacional: diaOperacional,
                tipo: tipo,
                descricao: descricao,
                valor: valor,
                insumoId: insumoId,
                observacoes: observacoes,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String data,
                Value<String> diaOperacional = const Value.absent(),
                required String tipo,
                required String descricao,
                required double valor,
                Value<int?> insumoId = const Value.absent(),
                Value<String?> observacoes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => DespesasCompanion.insert(
                id: id,
                data: data,
                diaOperacional: diaOperacional,
                tipo: tipo,
                descricao: descricao,
                valor: valor,
                insumoId: insumoId,
                observacoes: observacoes,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          $$DespesasTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({insumoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                if (insumoId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.insumoId,
                            referencedTable: $$DespesasTableReferences
                                ._insumoIdTable(db),
                            referencedColumn:
                                $$DespesasTableReferences._insumoIdTable(db).id,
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

typedef $$DespesasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DespesasTable,
      Despesa,
      $$DespesasTableFilterComposer,
      $$DespesasTableOrderingComposer,
      $$DespesasTableAnnotationComposer,
      $$DespesasTableCreateCompanionBuilder,
      $$DespesasTableUpdateCompanionBuilder,
      (Despesa, $$DespesasTableReferences),
      Despesa,
      PrefetchHooks Function({bool insumoId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CategoriasTableTableManager get categorias =>
      $$CategoriasTableTableManager(_db, _db.categorias);
  $$ProdutosTableTableManager get produtos =>
      $$ProdutosTableTableManager(_db, _db.produtos);
  $$CardapiosTableTableManager get cardapios =>
      $$CardapiosTableTableManager(_db, _db.cardapios);
  $$ItensCardapioTableTableManager get itensCardapio =>
      $$ItensCardapioTableTableManager(_db, _db.itensCardapio);
  $$CaixaTableTableManager get caixa =>
      $$CaixaTableTableManager(_db, _db.caixa);
  $$PedidosTableTableManager get pedidos =>
      $$PedidosTableTableManager(_db, _db.pedidos);
  $$ItensPedidoTableTableManager get itensPedido =>
      $$ItensPedidoTableTableManager(_db, _db.itensPedido);
  $$EstoqueTableTableManager get estoque =>
      $$EstoqueTableTableManager(_db, _db.estoque);
  $$MovimentacoesEstoqueTableTableManager get movimentacoesEstoque =>
      $$MovimentacoesEstoqueTableTableManager(_db, _db.movimentacoesEstoque);
  $$LotesEstoqueTableTableManager get lotesEstoque =>
      $$LotesEstoqueTableTableManager(_db, _db.lotesEstoque);
  $$AlocacoesLotePedidoTableTableManager get alocacoesLotePedido =>
      $$AlocacoesLotePedidoTableTableManager(_db, _db.alocacoesLotePedido);
  $$FechamentosCaixaTableTableManager get fechamentosCaixa =>
      $$FechamentosCaixaTableTableManager(_db, _db.fechamentosCaixa);
  $$RelatoriosTableTableManager get relatorios =>
      $$RelatoriosTableTableManager(_db, _db.relatorios);
  $$ConfiguracoesTableTableManager get configuracoes =>
      $$ConfiguracoesTableTableManager(_db, _db.configuracoes);
  $$HistoricoTableTableManager get historico =>
      $$HistoricoTableTableManager(_db, _db.historico);
  $$UsuariosTableTableManager get usuarios =>
      $$UsuariosTableTableManager(_db, _db.usuarios);
  $$KPIsTableTableManager get kPIs => $$KPIsTableTableManager(_db, _db.kPIs);
  $$InsumosTableTableManager get insumos =>
      $$InsumosTableTableManager(_db, _db.insumos);
  $$ComprasInsumosTableTableManager get comprasInsumos =>
      $$ComprasInsumosTableTableManager(_db, _db.comprasInsumos);
  $$ProdutoInsumosTableTableManager get produtoInsumos =>
      $$ProdutoInsumosTableTableManager(_db, _db.produtoInsumos);
  $$DespesasTableTableManager get despesas =>
      $$DespesasTableTableManager(_db, _db.despesas);
}
