// ==========================================
// Legrand kabelakna - SAROKMEREVITETT FRONT FEDEL
// - Hatlap (mar a falon): 200 x 50 x 115 mm
// - Fedlap belso nyilasa valtozatlan (200 mm belso szelesseghez illesztve)
// - Belso 45°-os sarokmerevito bordakkal a tores ellen
// ==========================================

akna_szelesseg = 200;
akna_melyseg   = 50;
akna_magassag  = 115;

fedel_magassag = 115;   // Allitsd 95-re, ha csak az also stiftet hasznalod
fedel_melyseg  = 65;

alap_falvast   = 2.6;   // A mar fent levo hatlap falvastagsaga (ne modositsd!)
fedel_oldal_v  = 3.4;   // Vastagabb oldalfal kifele novekedve
front_lap_vast = 3.2;
jatek          = 0.4;

sin_szel         = 10;
sin_perem        = 4;
oldal_nyil_meret = 5.5;
sarok_merevites  = 5.0; // 45°-os belso sarokmerevito merete (mm)

resz_valaszto = 2;      // 2 = STL export (lefektetve)

rogz_z = [14, akna_magassag - 14];

module negyzetes_nyilas_x(x_pos, y_center, z_center, h_x, oldal) {
    translate([x_pos, y_center - oldal / 2, z_center - oldal / 2])
        cube([h_x, oldal, oldal]);
}

module sarok_ek(meret, magassag) {
    linear_extrude(height = magassag)
        polygon(points = [[0, 0], [meret, 0], [0, meret]]);
}

module front_fedel() {
    sin_melyseg   = akna_melyseg - 3.0 - jatek; // 46.6 mm (a mar fent levo hatlap alapjan)
    nyil_y_center = alap_falvast + sin_melyseg / 2;

    perem_y_start = alap_falvast + sin_melyseg + 0.2;
    perem_x_hossz = sin_perem + jatek;

    // A belso szabad szelesseg marad 200 - 2*2.6 = 194.8 mm,
    // az extra falvastagsag kifele (-X es +X) epul
    extra_fal = fedel_oldal_v - alap_falvast;
    teljes_szel = akna_szelesseg + 2 * extra_fal;

    translate([-extra_fal, 0, 0]) {
        difference() {
            union() {
                // Front elolap
                translate([0, fedel_melyseg - front_lap_vast, 0])
                    cube([teljes_szel, front_lap_vast, fedel_magassag]);

                // Bal oldalfal
                cube([fedel_oldal_v, fedel_melyseg, fedel_magassag]);

                // Jobb oldalfal
                translate([teljes_szel - fedel_oldal_v, 0, 0])
                    cube([fedel_oldal_v, fedel_melyseg, fedel_magassag]);

                // Bal belso tartoperem
                translate([fedel_oldal_v, perem_y_start, 0])
                    cube([perem_x_hossz, alap_falvast, fedel_magassag]);

                // Jobb belso tartoperem
                translate([teljes_szel - fedel_oldal_v - perem_x_hossz, perem_y_start, 0])
                    cube([perem_x_hossz, alap_falvast, fedel_magassag]);

                // Bal belso 45°-os sarokmerevito (y = 56.8 .. 61.8, bosegesen a sin elott)
                translate([fedel_oldal_v, fedel_melyseg - front_lap_vast, 0])
                    scale([1, -1, 1])
                    sarok_ek(sarok_merevites, fedel_magassag);

                // Jobb belso 45°-os sarokmerevito
                translate([teljes_szel - fedel_oldal_v, fedel_melyseg - front_lap_vast, 0])
                    scale([-1, -1, 1])
                    sarok_ek(sarok_merevites, fedel_magassag);
            }

            // Negyzetes nyilasok a bal es jobb oldalfalon
            for (z = rogz_z) {
                negyzetes_nyilas_x(-1, nyil_y_center, z, fedel_oldal_v + 2, oldal_nyil_meret);
                negyzetes_nyilas_x(teljes_szel - fedel_oldal_v - 1, nyil_y_center, z, fedel_oldal_v + 2, oldal_nyil_meret);
            }
        }
    }
}

if (resz_valaszto == 2) {
    translate([0, fedel_melyseg, 0])
        rotate([90, 0, 0])
        front_fedel();
} else {
    front_fedel();
}
