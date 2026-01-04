import 'package:equatable/equatable.dart';

class LeadType extends Equatable {
  final int id;
  final String name;
  const LeadType({required this.id, required this.name});
  @override
  List<Object?> get props => [id];
}
