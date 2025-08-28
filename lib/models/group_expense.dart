import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import 'package:vietqr_gen/vietqr_generator.dart';

@HiveType(typeId: 0)
class GroupExpense {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final double totalAmount;

  @HiveField(3)
  final List<GroupMember> members;

  @HiveField(4)
  final DateTime createdAt;

  @HiveField(5)
  final String description;

  GroupExpense({
    String? id,
    required this.title,
    required this.totalAmount,
    required this.members,
    required this.description,
  })  : id = id ?? const Uuid().v4(),
        createdAt = DateTime.now();

  double getAmountPerPerson() {
    return totalAmount / members.length;
  }

  bool isSettled() {
    return members.every((member) => member.hasPaid);
  }
}

@HiveType(typeId: 1)
class GroupMember {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  bool hasPaid;

  @HiveField(3)
  final String? bankAccount;

  @HiveField(4)
  final Bank? bank;

  GroupMember({
    String? id,
    required this.name,
    this.hasPaid = false,
    this.bankAccount,
    this.bank,
  }) : id = id ?? const Uuid().v4();
}
