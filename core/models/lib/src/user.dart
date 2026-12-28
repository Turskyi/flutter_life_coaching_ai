import 'package:equatable/equatable.dart';

class User extends Equatable {
  const User(this.id, {this.email = ''});

  final String id;
  final String email;

  @override
  List<Object> get props => <Object>[id, email];

  static const User anonymous = User('');

  bool get isAnonymous => this == anonymous || id.isEmpty;

  bool get isNotAnonymous => this != anonymous && id.isNotEmpty;
}
