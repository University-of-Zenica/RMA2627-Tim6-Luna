import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'postavke_provider.dart';

/// Svi tekstovi aplikacije na dva jezika. Ključ je isti, a tekst zavisi od jezika.
/// Ako tekst za neki jezik ne postoji, koristi se bosanski, a ako ni njega nema, sam ključ.
class Prevodi {
  Prevodi._();

  static String dohvati(LunaJezik jezik, String kljuc) {
    return _tekstovi[jezik.kod]?[kljuc] ?? _tekstovi['bs']?[kljuc] ?? kljuc;
  }

  static const Map<String, Map<String, String>> _tekstovi = {
    'bs': {
      // Opšte
      'postavke': 'Postavke',
      'o_aplikaciji': 'O aplikaciji',
      'email': 'Email',
      'lozinka': 'Lozinka',
      'ime': 'Ime',

      // Dobrodošlica i uvod
      'dobrodoslica_podnaslov': 'Tvoj ciklus, tvoj ritam',
      'zapocni': 'Započni',
      'vec_imam_racun': 'Već imam račun',
      'preskoci': 'Preskoči',
      'dalje': 'Dalje',
      'pocni': 'Počni',
      'slajd1_naslov': 'Prati svoj ciklus',
      'slajd1_opis':
          'Bilježi početak i kraj menstruacije i saznaj kada možeš očekivati sljedeću.',
      'slajd2_naslov': 'Razumij svoje tijelo',
      'slajd2_opis': 'Svakodnevno unosi simptome, raspoloženje, energiju i san.',
      'slajd3_naslov': 'Plodni dani i ovulacija',
      'slajd3_opis':
          'Procjena plodnog perioda na osnovu historije tvojih ciklusa.',
      'slajd4_naslov': 'Podsjetnici i izvještaji',
      'slajd4_opis': 'Obavijesti koje ne zaboravljaju i PDF izvještaj za ginekologa.',

      // Prijava i registracija
      'prijava': 'Prijava',
      'prijava_naslov': 'Dobro došla nazad',
      'prijavi_se': 'Prijavi se',
      'nemas_racun': 'Nemaš račun? Registruj se',
      'registracija': 'Registracija',
      'registracija_naslov': 'Napravi račun',
      'potvrdi_lozinku': 'Potvrdi lozinku',
      'registruj_se': 'Registruj se',
      'vec_imas_racun': 'Već imaš račun? Prijavi se',
      'lozinke_ne_poklapaju': 'Lozinke se ne poklapaju.',

      // Početna
      'zdravo': 'Zdravo',
      'odjavi_se': 'Odjavi se',

      // Postavke
      'jezik': 'Jezik',
      'pristupacnost': 'Pristupačnost',
      'velicina_teksta': 'Veličina teksta',
      'font_mali': 'Mali',
      'font_normalan': 'Normalan',
      'font_veliki': 'Veliki',
      'font_najveci': 'Najveći',
      'visoki_kontrast': 'Visoki kontrast',
      'visoki_kontrast_opis':
          'Jače boje teksta i dugmadi radi bolje čitljivosti',
      'izgled_tema': 'Izgled i tema',
            // Dashboard
      'dash_prazno_naslov': 'Dobrodošla u Lunu',
      'dash_prazno_opis':
          'Zabilježi početak posljednje menstruacije u kalendaru da bismo mogli procijeniti tvoj ciklus.',
      'dash_unesi': 'Otvori kalendar',
      'dash_faza': 'Trenutna faza',
      'dash_dan_ciklusa': 'Dan ciklusa',
      'dash_dana_do': 'Dana do sljedeće menstruacije',
      'dash_danas': 'Menstruacija se očekuje danas',
      'dash_kasni': 'Dana od procijenjenog početka menstruacije',
      'dash_plodni_prozor': 'Plodni prozor',
      'dash_plodni_sada': 'Danas si u plodnom prozoru',
      'dash_plodni_uskoro': 'Plodni prozor tek dolazi',
      'dash_plodni_proslo': 'Plodni prozor je prošao',
      'dash_ovulacija': 'Procijenjena ovulacija',
      'dash_procjena':
          'Ovo su procjene na osnovu tvojih unosa. Ne koristi ih kao jedinu metodu kontracepcije.',
      'dash_kalendar': 'Kalendar',
      'dash_obavijesti': 'Obavijesti',
      'dash_profil': 'Profil',
      'faza_menstrualna': 'Menstrualna',
      'faza_folikularna': 'Folikularna',
      'faza_ovulacija': 'Ovulacija',
      'faza_lutealna': 'Lutealna',

            // Analitika
      'an_naslov': 'Analitika',
      'an_prosjek': 'Prosječna dužina ciklusa',
      'an_najkraci': 'Najkraći ciklus',
      'an_najduzi': 'Najduži ciklus',
      'an_trajanje': 'Prosječno trajanje menstruacije',
      'an_dana': 'dana',
      'an_regularnost': 'Pravilnost ciklusa',
      'an_regularan': 'Ciklusi su prilično redovni',
      'an_regularan_opis': 'Dužine tvojih ciklusa se malo razlikuju.',
      'an_nepravilan': 'Primijećena su odstupanja',
      'an_nepravilan_opis':
          'Dužine ciklusa se značajno razlikuju ili su izvan uobičajenog raspona (21-35 dana). Ako te brine, razgovaraj s ginekologom.',
      'an_graf': 'Dužina ciklusa (dani)',
      'an_prazno':
          'Za analizu su potrebna bar dva zabilježena početka menstruacije. Unesi ih u kalendaru.',
      'an_procjena':
          'Ovo su statistike tvojih unosa i nisu medicinska dijagnoza.',
          // PDF izvještaj
      'iz_naslov': 'PDF izvještaj',
      'iz_opis':
          'Izvještaj sadrži sažetak tvojih ciklusa, procjenu sljedeće menstruacije i historiju ciklusa. Možeš ga pokazati ginekologu.',
      'iz_jezik': 'Izvještaj je uvijek na bosanskom jeziku.',
      'iz_pregled': 'Pregled i štampa',
      'iz_podijeli': 'Podijeli ili sačuvaj',
      'iz_prazno': 'Za izvještaj je potreban bar jedan zabilježen ciklus.',
      'iz_greska': 'Izvještaj nije moguće napraviti. Pokušaj ponovo.',
              // Članci
      'cl_naslov': 'Savjeti i članci',
      'cl_sve': 'Sve',
      'cl_prazno': 'Nema članaka za odabranu fazu.',
      'cl_min': 'min čitanja',
      'cl_offline': 'Nema veze sa serverom. Prikazani su sačuvani članci.',
            // Dashboard: simptomi i savjet dana
      'dash_simptomi_naslov': 'Kako se osjećaš danas?',
      'dash_simptomi_prazno': 'Unesi simptome i raspoloženje',
      'dash_simptomi_spremljeno': 'Današnji unos je spremljen',
      'dash_savjet_naslov': 'Savjet dana',
            // O aplikaciji
      'ab_verzija': 'Verzija',
      'ab_o_luni': 'O Luni',
      'ab_opis':
          'Luna ti pomaže da pratiš menstrualni ciklus, simptome i raspoloženje, da procijeniš plodne dane i ovulaciju, te da dobiješ podsjetnike, pregled statistike i izvještaj za ginekologa.',
      'ab_tim': 'Tim',
      'ab_predmet': 'Razvoj mobilnih aplikacija, UNZE, PTF, 2026/2027',
      'ab_napomena':
          'Luna ne zamjenjuje savjet ljekara. Predviđanja menstruacije, ovulacije i plodnih dana su samo procjene na osnovu tvojih unosa i ne smiju se koristiti kao jedina metoda kontracepcije ili dijagnostike. Za zdravstvene probleme obrati se ginekologu.',

    },
    'en': {
      // General
      'postavke': 'Settings',
      'o_aplikaciji': 'About',
      'email': 'Email',
      'lozinka': 'Password',
      'ime': 'Name',

      // Welcome and intro
      'dobrodoslica_podnaslov': 'Your cycle, your rhythm',
      'zapocni': 'Get started',
      'vec_imam_racun': 'I already have an account',
      'preskoci': 'Skip',
      'dalje': 'Next',
      'pocni': 'Start',
      'slajd1_naslov': 'Track your cycle',
      'slajd1_opis':
          'Log the start and end of your period and find out when to expect the next one.',
      'slajd2_naslov': 'Understand your body',
      'slajd2_opis': 'Log symptoms, mood, energy and sleep every day.',
      'slajd3_naslov': 'Fertile days and ovulation',
      'slajd3_opis':
          'Estimate your fertile window based on your cycle history.',
      'slajd4_naslov': 'Reminders and reports',
      'slajd4_opis':
          'Notifications that never forget and a PDF report for your gynecologist.',

      // Sign in and sign up
      'prijava': 'Sign in',
      'prijava_naslov': 'Welcome back',
      'prijavi_se': 'Sign in',
      'nemas_racun': "Don't have an account? Sign up",
      'registracija': 'Sign up',
      'registracija_naslov': 'Create an account',
      'potvrdi_lozinku': 'Confirm password',
      'registruj_se': 'Sign up',
      'vec_imas_racun': 'Already have an account? Sign in',
      'lozinke_ne_poklapaju': 'Passwords do not match.',

      // Home
      'zdravo': 'Hello',
      'odjavi_se': 'Sign out',

      // Settings
      'jezik': 'Language',
      'pristupacnost': 'Accessibility',
      'velicina_teksta': 'Text size',
      'font_mali': 'Small',
      'font_normalan': 'Normal',
      'font_veliki': 'Large',
      'font_najveci': 'Largest',
      'visoki_kontrast': 'High contrast',
      'visoki_kontrast_opis':
          'Stronger text and button colors for better readability',
      'izgled_tema': 'Appearance and theme',

            // Dashboard
      'dash_prazno_naslov': 'Welcome to Luna',
      'dash_prazno_opis':
          'Log the start of your last period in the calendar so we can estimate your cycle.',
      'dash_unesi': 'Open calendar',
      'dash_faza': 'Current phase',
      'dash_dan_ciklusa': 'Cycle day',
      'dash_dana_do': 'Days until your next period',
      'dash_danas': 'Your period is expected today',
      'dash_kasni': 'Days since your estimated period start',
      'dash_plodni_prozor': 'Fertile window',
      'dash_plodni_sada': 'You are in your fertile window today',
      'dash_plodni_uskoro': 'Your fertile window is coming up',
      'dash_plodni_proslo': 'Your fertile window has passed',
      'dash_ovulacija': 'Estimated ovulation',
      'dash_procjena':
          'These are estimates based on your entries. Do not rely on them as your only method of contraception.',
      'dash_kalendar': 'Calendar',
      'dash_obavijesti': 'Notifications',
      'dash_profil': 'Profile',
      'faza_menstrualna': 'Menstrual',
      'faza_folikularna': 'Follicular',
      'faza_ovulacija': 'Ovulation',
      'faza_lutealna': 'Luteal',

            // Analytics
      'an_naslov': 'Analytics',
      'an_prosjek': 'Average cycle length',
      'an_najkraci': 'Shortest cycle',
      'an_najduzi': 'Longest cycle',
      'an_trajanje': 'Average period length',
      'an_dana': 'days',
      'an_regularnost': 'Cycle regularity',
      'an_regularan': 'Your cycles are fairly regular',
      'an_regularan_opis': 'The length of your cycles varies only a little.',
      'an_nepravilan': 'Irregularities noticed',
      'an_nepravilan_opis':
          'Your cycle lengths differ a lot or fall outside the usual range (21-35 days). If you are concerned, talk to your gynecologist.',
      'an_graf': 'Cycle length (days)',
      'an_prazno':
          'At least two logged period starts are needed for analysis. Add them in the calendar.',
      'an_procjena':
          'These are statistics of your entries and not a medical diagnosis.',
                // PDF report
      'iz_naslov': 'PDF report',
      'iz_opis':
          'The report contains a summary of your cycles, an estimate of your next period and your cycle history. You can show it to your gynecologist.',
      'iz_jezik': 'The report is always in Bosnian.',
      'iz_pregled': 'Preview and print',
      'iz_podijeli': 'Share or save',
      'iz_prazno': 'At least one logged cycle is needed for the report.',
      'iz_greska': 'The report could not be created. Please try again.',
          // Articles
      'cl_naslov': 'Tips and articles',
      'cl_sve': 'All',
      'cl_prazno': 'No articles for the selected phase.',
      'cl_min': 'min read',
      'cl_offline': 'No connection to the server. Showing saved articles.',
            // Dashboard: symptoms and tip of the day
      'dash_simptomi_naslov': 'How do you feel today?',
      'dash_simptomi_prazno': 'Log your symptoms and mood',
      'dash_simptomi_spremljeno': "Today's entry is saved",
      'dash_savjet_naslov': 'Tip of the day',
            // About
      'ab_verzija': 'Version',
      'ab_o_luni': 'About Luna',
      'ab_opis':
          'Luna helps you track your menstrual cycle, symptoms and mood, estimate fertile days and ovulation, and get reminders, statistics and a report for your gynecologist.',
      'ab_tim': 'Team',
      'ab_predmet': 'Mobile Application Development, UNZE, PTF, 2026/2027',
      'ab_napomena':
          'Luna does not replace medical advice. Predictions of your period, ovulation and fertile days are only estimates based on your entries and must not be used as the only method of contraception or diagnosis. For health problems, see your gynecologist.',  
      
    },
  };
}

/// Skraćenica za prevod: context.t('kljuc').
/// Koristi se samo unutar build metode, jer osvježava ekran kad se jezik promijeni.
/// Za tekst unutar validatora ili klika prvo uzmi prevod na početku build metode.
extension PrevodiKontekst on BuildContext {
  String t(String kljuc) {
    final jezik = Provider.of<PostavkeProvider>(this).jezik;
    return Prevodi.dohvati(jezik, kljuc);
  }
}