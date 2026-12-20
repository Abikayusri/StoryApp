// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'result_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ResultState<T> {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ResultState<T>);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ResultState<$T>()';
}


}

/// @nodoc
class $ResultStateCopyWith<T,$Res>  {
$ResultStateCopyWith(ResultState<T> _, $Res Function(ResultState<T>) __);
}


/// Adds pattern-matching-related methods to [ResultState].
extension ResultStatePatterns<T> on ResultState<T> {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ResultInitial<T> value)?  initial,TResult Function( ResultLoading<T> value)?  loading,TResult Function( ResultLoaded<T> value)?  loaded,TResult Function( ResultError<T> value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ResultInitial() when initial != null:
return initial(_that);case ResultLoading() when loading != null:
return loading(_that);case ResultLoaded() when loaded != null:
return loaded(_that);case ResultError() when error != null:
return error(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ResultInitial<T> value)  initial,required TResult Function( ResultLoading<T> value)  loading,required TResult Function( ResultLoaded<T> value)  loaded,required TResult Function( ResultError<T> value)  error,}){
final _that = this;
switch (_that) {
case ResultInitial():
return initial(_that);case ResultLoading():
return loading(_that);case ResultLoaded():
return loaded(_that);case ResultError():
return error(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ResultInitial<T> value)?  initial,TResult? Function( ResultLoading<T> value)?  loading,TResult? Function( ResultLoaded<T> value)?  loaded,TResult? Function( ResultError<T> value)?  error,}){
final _that = this;
switch (_that) {
case ResultInitial() when initial != null:
return initial(_that);case ResultLoading() when loading != null:
return loading(_that);case ResultLoaded() when loaded != null:
return loaded(_that);case ResultError() when error != null:
return error(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( T data)?  loaded,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ResultInitial() when initial != null:
return initial();case ResultLoading() when loading != null:
return loading();case ResultLoaded() when loaded != null:
return loaded(_that.data);case ResultError() when error != null:
return error(_that.message);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( T data)  loaded,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case ResultInitial():
return initial();case ResultLoading():
return loading();case ResultLoaded():
return loaded(_that.data);case ResultError():
return error(_that.message);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( T data)?  loaded,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case ResultInitial() when initial != null:
return initial();case ResultLoading() when loading != null:
return loading();case ResultLoaded() when loaded != null:
return loaded(_that.data);case ResultError() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class ResultInitial<T> implements ResultState<T> {
  const ResultInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ResultInitial<T>);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ResultState<$T>.initial()';
}


}




/// @nodoc


class ResultLoading<T> implements ResultState<T> {
  const ResultLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ResultLoading<T>);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ResultState<$T>.loading()';
}


}




/// @nodoc


class ResultLoaded<T> implements ResultState<T> {
  const ResultLoaded(this.data);
  

 final  T data;

/// Create a copy of ResultState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ResultLoadedCopyWith<T, ResultLoaded<T>> get copyWith => _$ResultLoadedCopyWithImpl<T, ResultLoaded<T>>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ResultLoaded<T>&&const DeepCollectionEquality().equals(other.data, data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(data));
}

@override
String toString() {
    return 'ResultState<$T>.loaded(data: $data)';
}


}

/// @nodoc
abstract mixin class $ResultLoadedCopyWith<T,$Res> implements $ResultStateCopyWith<T, $Res> {
  factory $ResultLoadedCopyWith(ResultLoaded<T> value, $Res Function(ResultLoaded<T>) _then) = _$ResultLoadedCopyWithImpl;
@useResult
$Res call({
 T data
});




}
/// @nodoc
class _$ResultLoadedCopyWithImpl<T,$Res>
    implements $ResultLoadedCopyWith<T, $Res> {
  _$ResultLoadedCopyWithImpl(this._self, this._then);

  final ResultLoaded<T> _self;
  final $Res Function(ResultLoaded<T>) _then;

/// Create a copy of ResultState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? data = freezed,}) {
  return _then(ResultLoaded<T>(
freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as T,
  ));
}


}

/// @nodoc


class ResultError<T> implements ResultState<T> {
  const ResultError(this.message);
  

 final  String message;

/// Create a copy of ResultState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ResultErrorCopyWith<T, ResultError<T>> get copyWith => _$ResultErrorCopyWithImpl<T, ResultError<T>>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ResultError<T>&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'ResultState<$T>.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $ResultErrorCopyWith<T,$Res> implements $ResultStateCopyWith<T, $Res> {
  factory $ResultErrorCopyWith(ResultError<T> value, $Res Function(ResultError<T>) _then) = _$ResultErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$ResultErrorCopyWithImpl<T,$Res>
    implements $ResultErrorCopyWith<T, $Res> {
  _$ResultErrorCopyWithImpl(this._self, this._then);

  final ResultError<T> _self;
  final $Res Function(ResultError<T>) _then;

/// Create a copy of ResultState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(ResultError<T>(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
