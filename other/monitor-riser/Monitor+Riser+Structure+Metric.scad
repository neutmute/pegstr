// =======================
// Parametric stand/frame with adjustable top slot
// =======================

slot_width = 200;         // Breedte bovenste sleuf
slot_height = 18;       // Hoogte bovenste sleuf

overall_height = 160;     // Totale hoogte
frame_width = 9;          // Dikte geraamte / ribbreedte
model_thickness = 30;     // Dikte van het 3D model

corner_radius = 8;        // Afronding buitenhoeken
inner_radius = 3;         // Afronding binnenhoeken (niet voor de bovensleuf)

// ---------- Derived values ----------
overall_width = slot_width + 2 * frame_width;

junction_x = overall_width / 2;
junction_y = overall_height * 0.62;

slot_x = frame_width;
slot_y = overall_height - frame_width - slot_height;

lower_bar_y = slot_y - frame_width;

// diagonaal startpunten onder
diag_left_x = frame_width + frame_width * 2.5;
diag_right_x = overall_width - frame_width - frame_width * 2.5;
diag_bottom_y = frame_width;

diag_overlap = frame_width * 0.8;

// ---------- Helpers ----------
module bar_rect(x, y, w, h) {
    translate([x, y]) square([w, h]);
}

// Balk tussen 2 punten met vlakke uiteinden
module flat_diag_bar(x1, y1, x2, y2, w, start_overlap=0, end_overlap=0) {
    dx = x2 - x1;
    dy = y2 - y1;
    len = sqrt(dx*dx + dy*dy);

    ux = dx / len;
    uy = dy / len;

    sx = x1 - ux * start_overlap;
    sy = y1 - uy * start_overlap;
    ex = x2 + ux * end_overlap;
    ey = y2 + uy * end_overlap;

    px = -uy * w / 2;
    py =  ux * w / 2;

    polygon(points=[
        [sx + px, sy + py],
        [sx - px, sy - py],
        [ex - px, ey - py],
        [ex + px, ey + py]
    ]);
}

// Alleen de buitenvorm afronden
module outer_shape_rounded() {
    offset(r = corner_radius)
        offset(delta = -corner_radius)
            square([overall_width, overall_height]);
}

// Grote binnenopening afronden, alleen onder de sleuf
module inner_cutout_rounded() {
    cutout_height = lower_bar_y - frame_width;

    if (cutout_height > 0)
        translate([frame_width, frame_width])
            offset(r = inner_radius)
                offset(delta = -inner_radius)
                    square([slot_width, cutout_height]);
}

// ---------- 2D frame ----------
module stand_2d() {
    intersection() {
        outer_shape_rounded();

        union() {
            // Basisframe = buitenvorm minus afgeronde binnenopening
            difference() {
                square([overall_width, overall_height]);
                inner_cutout_rounded();
            }

            // Horizontale balk onder sleuf
            bar_rect(frame_width, lower_bar_y, slot_width, frame_width);

            // Middenstijl
            bar_rect(junction_x - frame_width/2, junction_y, frame_width, lower_bar_y - junction_y);

            // Linker diagonaal
            flat_diag_bar(
                diag_left_x, diag_bottom_y,
                junction_x, junction_y,
                frame_width,
                start_overlap = diag_overlap,
                end_overlap   = 0
            );

            // Rechter diagonaal
            flat_diag_bar(
                diag_right_x, diag_bottom_y,
                junction_x, junction_y,
                frame_width,
                start_overlap = diag_overlap,
                end_overlap   = 0
            );
        }
    }
}

// ---------- Final 3D model ----------
translate([-overall_width/2, -overall_height/2, 0])
    linear_extrude(height = model_thickness)
        difference() {
            stand_2d();

            // Bovenste sleuf blijft rechthoekig
            translate([slot_x, slot_y])
                square([slot_width, slot_height]);
        }