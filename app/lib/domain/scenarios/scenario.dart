/// Szenario-Filter. Phase 0 rechnet Standard und Stromausfall;
/// Trinkwasserausfall und Evakuierung folgen in Phase 2.
enum Scenario {
  standard('Standard'),
  blackout('Stromausfall');

  const Scenario(this.label);
  final String label;
}
