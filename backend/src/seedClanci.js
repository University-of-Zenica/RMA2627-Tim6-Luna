const baza = require('./baza');

const pocetniClanci = [
    {
        naslov: 'Kako ublažiti simptome PMS-a',
        faza: 'lutealna',
        kategorija: 'PMS',
        vrijeme_citanja: 4,
        sadrzaj:
            'Predmenstrualni sindrom (PMS) javlja se u lutealnoj fazi ciklusa. Redovna lagana fizička aktivnost, dovoljan unos vode, smanjenje soli i kofeina te kvalitetan san mogu značajno ublažiti nadutost, umor i promjene raspoloženja.'
    },
    {
        naslov: 'Osnove sindroma policističnih jajnika (PCOS)',
        faza: 'folikularna',
        kategorija: 'PCOS',
        vrijeme_citanja: 5,
        sadrzaj:
            'PCOS je čest hormonski poremećaj koji može uzrokovati neredovne cikluse, akne ili promjene tjelesne težine. Praćenje ciklusa u aplikaciji pomaže u prepoznavanju obrazaca koje je korisno podijeliti sa ginekologom.'
    },
    {
        naslov: 'Intimna higijena tokom menstruacije',
        faza: 'menstrualna',
        kategorija: 'Higijena',
        vrijeme_citanja: 3,
        sadrzaj:
            'Tokom menstruacije preporučuje se mijenjanje uložaka ili tampona svaka 4 do 6 sati, nošenje pamučnog veša i pranje toplom vodom bez agresivnih parfemiranih sapuna kako bi se očuvala prirodna ravnoteža.'
    },
    {
        naslov: 'Šta je endometrioza i kada se javiti ljekaru',
        faza: 'menstrualna',
        kategorija: 'Endometrioza',
        vrijeme_citanja: 5,
        sadrzaj:
            'Endometrioza je stanje u kojem tkivo slično sluznici maternice raste izvan nje. Izrazito bolne menstruacije koje ometaju svakodnevne aktivnosti nisu nešto što treba trpjeti — bilježenje jačine bola pomaže ljekaru u dijagnostici.'
    },
    {
        naslov: 'Perimenopauza: promjene koje treba znati',
        faza: 'ovulacija',
        kategorija: 'Perimenopauza',
        vrijeme_citanja: 4,
        sadrzaj:
            'Perimenopauza je prelazni period prije menopauze tokom kojeg nivo estrogena varira. Najčešći znakovi su neredovniji ciklusi, valunzi i poremećaji sna. Kontinuirano praćenje ciklusa pomaže u boljem razumijevanju promjena.'
    }
];

function ubaciClanke() {
    const { broj } = baza.prepare('SELECT COUNT(*) AS broj FROM clanci').get();
    if (broj > 0) return;

    const insert = baza.prepare(
        `INSERT INTO clanci (naslov, faza, kategorija, sadrzaj, vrijeme_citanja)
     VALUES (?, ?, ?, ?, ?)`
    );

    for (const clanak of pocetniClanci) {
        insert.run(
            clanak.naslov,
            clanak.faza,
            clanak.kategorija,
            clanak.sadrzaj,
            clanak.vrijeme_citanja
        );
    }

    console.log(`Ubačeno ${pocetniClanci.length} edukativnih članaka.`);
}

module.exports = ubaciClanke;