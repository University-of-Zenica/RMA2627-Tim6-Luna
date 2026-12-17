/// Četiri faze menstrualnog ciklusa.
enum FazaCiklusa {
  menstrualna('Menstrualna'),
  folikularna('Folikularna'),
  ovulacija('Ovulacija'),
  lutealna('Lutealna');

  final String naziv; // za prikaz korisnici

  const FazaCiklusa(this.naziv);
}