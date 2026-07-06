// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'account.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$Account {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  AccountType get type => throw _privateConstructorUsedError;
  int get openingBalancePaise => throw _privateConstructorUsedError;
  DateTime? get openingBalanceAsOf => throw _privateConstructorUsedError;
  String get bankName => throw _privateConstructorUsedError;
  String get accountNumber => throw _privateConstructorUsedError;
  String get ifsc => throw _privateConstructorUsedError;
  String get upiId => throw _privateConstructorUsedError;
  int get currentBalancePaise =>
      throw _privateConstructorUsedError; // denormalized
  bool get isDeleted => throw _privateConstructorUsedError;

  /// Create a copy of Account
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AccountCopyWith<Account> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AccountCopyWith<$Res> {
  factory $AccountCopyWith(Account value, $Res Function(Account) then) =
      _$AccountCopyWithImpl<$Res, Account>;
  @useResult
  $Res call(
      {String id,
      String name,
      AccountType type,
      int openingBalancePaise,
      DateTime? openingBalanceAsOf,
      String bankName,
      String accountNumber,
      String ifsc,
      String upiId,
      int currentBalancePaise,
      bool isDeleted});
}

/// @nodoc
class _$AccountCopyWithImpl<$Res, $Val extends Account>
    implements $AccountCopyWith<$Res> {
  _$AccountCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Account
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? type = null,
    Object? openingBalancePaise = null,
    Object? openingBalanceAsOf = freezed,
    Object? bankName = null,
    Object? accountNumber = null,
    Object? ifsc = null,
    Object? upiId = null,
    Object? currentBalancePaise = null,
    Object? isDeleted = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as AccountType,
      openingBalancePaise: null == openingBalancePaise
          ? _value.openingBalancePaise
          : openingBalancePaise // ignore: cast_nullable_to_non_nullable
              as int,
      openingBalanceAsOf: freezed == openingBalanceAsOf
          ? _value.openingBalanceAsOf
          : openingBalanceAsOf // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      bankName: null == bankName
          ? _value.bankName
          : bankName // ignore: cast_nullable_to_non_nullable
              as String,
      accountNumber: null == accountNumber
          ? _value.accountNumber
          : accountNumber // ignore: cast_nullable_to_non_nullable
              as String,
      ifsc: null == ifsc
          ? _value.ifsc
          : ifsc // ignore: cast_nullable_to_non_nullable
              as String,
      upiId: null == upiId
          ? _value.upiId
          : upiId // ignore: cast_nullable_to_non_nullable
              as String,
      currentBalancePaise: null == currentBalancePaise
          ? _value.currentBalancePaise
          : currentBalancePaise // ignore: cast_nullable_to_non_nullable
              as int,
      isDeleted: null == isDeleted
          ? _value.isDeleted
          : isDeleted // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$AccountImplCopyWith<$Res> implements $AccountCopyWith<$Res> {
  factory _$$AccountImplCopyWith(
          _$AccountImpl value, $Res Function(_$AccountImpl) then) =
      __$$AccountImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      AccountType type,
      int openingBalancePaise,
      DateTime? openingBalanceAsOf,
      String bankName,
      String accountNumber,
      String ifsc,
      String upiId,
      int currentBalancePaise,
      bool isDeleted});
}

/// @nodoc
class __$$AccountImplCopyWithImpl<$Res>
    extends _$AccountCopyWithImpl<$Res, _$AccountImpl>
    implements _$$AccountImplCopyWith<$Res> {
  __$$AccountImplCopyWithImpl(
      _$AccountImpl _value, $Res Function(_$AccountImpl) _then)
      : super(_value, _then);

  /// Create a copy of Account
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? type = null,
    Object? openingBalancePaise = null,
    Object? openingBalanceAsOf = freezed,
    Object? bankName = null,
    Object? accountNumber = null,
    Object? ifsc = null,
    Object? upiId = null,
    Object? currentBalancePaise = null,
    Object? isDeleted = null,
  }) {
    return _then(_$AccountImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as AccountType,
      openingBalancePaise: null == openingBalancePaise
          ? _value.openingBalancePaise
          : openingBalancePaise // ignore: cast_nullable_to_non_nullable
              as int,
      openingBalanceAsOf: freezed == openingBalanceAsOf
          ? _value.openingBalanceAsOf
          : openingBalanceAsOf // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      bankName: null == bankName
          ? _value.bankName
          : bankName // ignore: cast_nullable_to_non_nullable
              as String,
      accountNumber: null == accountNumber
          ? _value.accountNumber
          : accountNumber // ignore: cast_nullable_to_non_nullable
              as String,
      ifsc: null == ifsc
          ? _value.ifsc
          : ifsc // ignore: cast_nullable_to_non_nullable
              as String,
      upiId: null == upiId
          ? _value.upiId
          : upiId // ignore: cast_nullable_to_non_nullable
              as String,
      currentBalancePaise: null == currentBalancePaise
          ? _value.currentBalancePaise
          : currentBalancePaise // ignore: cast_nullable_to_non_nullable
              as int,
      isDeleted: null == isDeleted
          ? _value.isDeleted
          : isDeleted // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _$AccountImpl extends _Account {
  const _$AccountImpl(
      {required this.id,
      required this.name,
      this.type = AccountType.cash,
      this.openingBalancePaise = 0,
      this.openingBalanceAsOf,
      this.bankName = '',
      this.accountNumber = '',
      this.ifsc = '',
      this.upiId = '',
      this.currentBalancePaise = 0,
      this.isDeleted = false})
      : super._();

  @override
  final String id;
  @override
  final String name;
  @override
  @JsonKey()
  final AccountType type;
  @override
  @JsonKey()
  final int openingBalancePaise;
  @override
  final DateTime? openingBalanceAsOf;
  @override
  @JsonKey()
  final String bankName;
  @override
  @JsonKey()
  final String accountNumber;
  @override
  @JsonKey()
  final String ifsc;
  @override
  @JsonKey()
  final String upiId;
  @override
  @JsonKey()
  final int currentBalancePaise;
// denormalized
  @override
  @JsonKey()
  final bool isDeleted;

  @override
  String toString() {
    return 'Account(id: $id, name: $name, type: $type, openingBalancePaise: $openingBalancePaise, openingBalanceAsOf: $openingBalanceAsOf, bankName: $bankName, accountNumber: $accountNumber, ifsc: $ifsc, upiId: $upiId, currentBalancePaise: $currentBalancePaise, isDeleted: $isDeleted)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AccountImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.openingBalancePaise, openingBalancePaise) ||
                other.openingBalancePaise == openingBalancePaise) &&
            (identical(other.openingBalanceAsOf, openingBalanceAsOf) ||
                other.openingBalanceAsOf == openingBalanceAsOf) &&
            (identical(other.bankName, bankName) ||
                other.bankName == bankName) &&
            (identical(other.accountNumber, accountNumber) ||
                other.accountNumber == accountNumber) &&
            (identical(other.ifsc, ifsc) || other.ifsc == ifsc) &&
            (identical(other.upiId, upiId) || other.upiId == upiId) &&
            (identical(other.currentBalancePaise, currentBalancePaise) ||
                other.currentBalancePaise == currentBalancePaise) &&
            (identical(other.isDeleted, isDeleted) ||
                other.isDeleted == isDeleted));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      name,
      type,
      openingBalancePaise,
      openingBalanceAsOf,
      bankName,
      accountNumber,
      ifsc,
      upiId,
      currentBalancePaise,
      isDeleted);

  /// Create a copy of Account
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AccountImplCopyWith<_$AccountImpl> get copyWith =>
      __$$AccountImplCopyWithImpl<_$AccountImpl>(this, _$identity);
}

abstract class _Account extends Account {
  const factory _Account(
      {required final String id,
      required final String name,
      final AccountType type,
      final int openingBalancePaise,
      final DateTime? openingBalanceAsOf,
      final String bankName,
      final String accountNumber,
      final String ifsc,
      final String upiId,
      final int currentBalancePaise,
      final bool isDeleted}) = _$AccountImpl;
  const _Account._() : super._();

  @override
  String get id;
  @override
  String get name;
  @override
  AccountType get type;
  @override
  int get openingBalancePaise;
  @override
  DateTime? get openingBalanceAsOf;
  @override
  String get bankName;
  @override
  String get accountNumber;
  @override
  String get ifsc;
  @override
  String get upiId;
  @override
  int get currentBalancePaise; // denormalized
  @override
  bool get isDeleted;

  /// Create a copy of Account
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AccountImplCopyWith<_$AccountImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
