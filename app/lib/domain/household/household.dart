import '../standards/country_standard.dart';

/// Haushaltsprofil: wer versorgt werden muss und für wie lange.
class Household {
  const Household({
    this.adults = 2,
    this.children = 0,
    this.babies = 0,
    this.pets = const {},
    this.targetDays = 10,
  }) : assert(adults >= 0 && children >= 0 && babies >= 0),
       assert(targetDays > 0);

  final int adults;
  final int children;
  final int babies;
  final Map<PetType, int> pets;
  final int targetDays;

  int get people => adults + children + babies;

  int countOf(MemberType type) => switch (type) {
    MemberType.adult => adults,
    MemberType.child => children,
    MemberType.baby => babies,
  };

  Household copyWith({
    int? adults,
    int? children,
    int? babies,
    Map<PetType, int>? pets,
    int? targetDays,
  }) => Household(
    adults: adults ?? this.adults,
    children: children ?? this.children,
    babies: babies ?? this.babies,
    pets: pets ?? this.pets,
    targetDays: targetDays ?? this.targetDays,
  );
}
