// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recurring.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$RecurringInvoice {
  String get id => throw _privateConstructorUsedError;
  Map<String, dynamic> get templateTxn => throw _privateConstructorUsedError;
  String get partyName => throw _privateConstructorUsedError;
  RecurringFrequency get frequency => throw _privateConstructorUsedError;
  DateTime get nextRunDate => throw _privateConstructorUsedError;
  DateTime? get endDate => throw _privateConstructorUsedError;
  bool get active => throw _privateConstructorUsedError;

  /// Create a copy of RecurringInvoice
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RecurringInvoiceCopyWith<RecurringInvoice> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RecurringInvoiceCopyWith<$Res> {
  factory $RecurringInvoiceCopyWith(
          RecurringInvoice value, $Res Function(RecurringInvoice) then) =
      _$RecurringInvoiceCopyWithImpl<$Res, RecurringInvoice>;
  @useResult
  $Res call(
      {String id,
      Map<String, dynamic> templateTxn,
      String partyName,
      RecurringFrequency frequency,
      DateTime nextRunDate,
      DateTime? endDate,
      bool active});
}

/// @nodoc
class _$RecurringInvoiceCopyWithImpl<$Res, $Val extends RecurringInvoice>
    implements $RecurringInvoiceCopyWith<$Res> {
  _$RecurringInvoiceCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RecurringInvoice
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? templateTxn = null,
    Object? partyName = null,
    Object? frequency = null,
    Object? nextRunDate = null,
    Object? endDate = freezed,
    Object? active = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      templateTxn: null == templateTxn
          ? _value.templateTxn
          : templateTxn // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      partyName: null == partyName
          ? _value.partyName
          : partyName // ignore: cast_nullable_to_non_nullable
              as String,
      frequency: null == frequency
          ? _value.frequency
          : frequency // ignore: cast_nullable_to_non_nullable
              as RecurringFrequency,
      nextRunDate: null == nextRunDate
          ? _value.nextRunDate
          : nextRunDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endDate: freezed == endDate
          ? _value.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      active: null == active
          ? _value.active
          : active // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$RecurringInvoiceImplCopyWith<$Res>
    implements $RecurringInvoiceCopyWith<$Res> {
  factory _$$RecurringInvoiceImplCopyWith(_$RecurringInvoiceImpl value,
          $Res Function(_$RecurringInvoiceImpl) then) =
      __$$RecurringInvoiceImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      Map<String, dynamic> templateTxn,
      String partyName,
      RecurringFrequency frequency,
      DateTime nextRunDate,
      DateTime? endDate,
      bool active});
}

/// @nodoc
class __$$RecurringInvoiceImplCopyWithImpl<$Res>
    extends _$RecurringInvoiceCopyWithImpl<$Res, _$RecurringInvoiceImpl>
    implements _$$RecurringInvoiceImplCopyWith<$Res> {
  __$$RecurringInvoiceImplCopyWithImpl(_$RecurringInvoiceImpl _value,
      $Res Function(_$RecurringInvoiceImpl) _then)
      : super(_value, _then);

  /// Create a copy of RecurringInvoice
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? templateTxn = null,
    Object? partyName = null,
    Object? frequency = null,
    Object? nextRunDate = null,
    Object? endDate = freezed,
    Object? active = null,
  }) {
    return _then(_$RecurringInvoiceImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      templateTxn: null == templateTxn
          ? _value._templateTxn
          : templateTxn // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      partyName: null == partyName
          ? _value.partyName
          : partyName // ignore: cast_nullable_to_non_nullable
              as String,
      frequency: null == frequency
          ? _value.frequency
          : frequency // ignore: cast_nullable_to_non_nullable
              as RecurringFrequency,
      nextRunDate: null == nextRunDate
          ? _value.nextRunDate
          : nextRunDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endDate: freezed == endDate
          ? _value.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      active: null == active
          ? _value.active
          : active // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _$RecurringInvoiceImpl extends _RecurringInvoice {
  const _$RecurringInvoiceImpl(
      {required this.id,
      required final Map<String, dynamic> templateTxn,
      this.partyName = '',
      this.frequency = RecurringFrequency.monthly,
      required this.nextRunDate,
      this.endDate,
      this.active = true})
      : _templateTxn = templateTxn,
        super._();

  @override
  final String id;
  final Map<String, dynamic> _templateTxn;
  @override
  Map<String, dynamic> get templateTxn {
    if (_templateTxn is EqualUnmodifiableMapView) return _templateTxn;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_templateTxn);
  }

  @override
  @JsonKey()
  final String partyName;
  @override
  @JsonKey()
  final RecurringFrequency frequency;
  @override
  final DateTime nextRunDate;
  @override
  final DateTime? endDate;
  @override
  @JsonKey()
  final bool active;

  @override
  String toString() {
    return 'RecurringInvoice(id: $id, templateTxn: $templateTxn, partyName: $partyName, frequency: $frequency, nextRunDate: $nextRunDate, endDate: $endDate, active: $active)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RecurringInvoiceImpl &&
            (identical(other.id, id) || other.id == id) &&
            const DeepCollectionEquality()
                .equals(other._templateTxn, _templateTxn) &&
            (identical(other.partyName, partyName) ||
                other.partyName == partyName) &&
            (identical(other.frequency, frequency) ||
                other.frequency == frequency) &&
            (identical(other.nextRunDate, nextRunDate) ||
                other.nextRunDate == nextRunDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate) &&
            (identical(other.active, active) || other.active == active));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      const DeepCollectionEquality().hash(_templateTxn),
      partyName,
      frequency,
      nextRunDate,
      endDate,
      active);

  /// Create a copy of RecurringInvoice
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RecurringInvoiceImplCopyWith<_$RecurringInvoiceImpl> get copyWith =>
      __$$RecurringInvoiceImplCopyWithImpl<_$RecurringInvoiceImpl>(
          this, _$identity);
}

abstract class _RecurringInvoice extends RecurringInvoice {
  const factory _RecurringInvoice(
      {required final String id,
      required final Map<String, dynamic> templateTxn,
      final String partyName,
      final RecurringFrequency frequency,
      required final DateTime nextRunDate,
      final DateTime? endDate,
      final bool active}) = _$RecurringInvoiceImpl;
  const _RecurringInvoice._() : super._();

  @override
  String get id;
  @override
  Map<String, dynamic> get templateTxn;
  @override
  String get partyName;
  @override
  RecurringFrequency get frequency;
  @override
  DateTime get nextRunDate;
  @override
  DateTime? get endDate;
  @override
  bool get active;

  /// Create a copy of RecurringInvoice
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RecurringInvoiceImplCopyWith<_$RecurringInvoiceImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
