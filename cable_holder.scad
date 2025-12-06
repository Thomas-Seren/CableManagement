/**
 * Cable Holder
 *
 * Copyright (c) 2023, YAMAMOTO, N.
 * BSD 2-Clause License
 */

// Cable Diameter
cable_d = [1,2,3,4,10]; // 

// Height
body_h = max(cable_d)*4; // [1:30]

// Thickness
body_t = 3; // [0.5:0.5:10]

// Hole Diameter
// hole_d = 8; // [1:0.1:20]

// Slit
// slit_w(hole_d) = hole_d *.9; // [1:0.1:20]

// Side Slit
// side_slit_w(hole_d) = 5; // [1:0.1:20]

// Number of Units
units = len(cable_d); // [1:24]

/* [Details] */
// Spacing
spacing = 0; // [30]

// Slit Offset
slit_offset = 0; // [0:0.1:10]

/* [Screw] */
// Outsizde Screw Hole Diameter (experimental)
outside_screw_hole = 0; // [0:0.1:10]

// Screw Hole Type (experimental)
screw_hole_type = "C"; // [H: Hole, C:Hole with Countersunk]

// Screw Hole Margin (experimental)
screw_hole_margin = 1; // [0:0.5:10]

// Overhung Type (experimental)
screw_overhung_type = "B"; // [O: Overhung, B: Bridge]

// Spacing Screw Hole Diameters (experimental)
spacing_holes = [];

// Inside Screw Hole Diameters (experimental)
inside_holes = [];

/* [Misc] */
// Carve Size Signature
carve_size_signature = false;

// Screw Hole Max Overhung
max_overhung = 60;

// render $fn
render_fn = 32;

// preview $fn
preview_fn = 16;

/* [Hidden] */
// Slit Resolution
slit_resolution = 10;

$fn = $preview ? preview_fn : render_fn;
// backplate_position = backplate_position(base = -unit_w(hole_d) / 2);

function slit_w(hole_d) = 0.9 * hole_d;
function side_slit_w(hole_d) = 0.6 * hole_d;
function unit_w(hole_d) = hole_d + 2 * body_t;


unit(10,4);

// difference() {
//   union() {
//     for (pos = backplate_position) {
//       translate([ pos[0] - unit_w(hole_d) / 2, 0, 0 ]) unit(10,4);
//     }

//     back_plate();
//     outside_backplate();
//   }

//   screw_holes();

//   if (carve_size_signature)
//     size_signature();
// }

function backplate_position(idx = 0, base = 0) =
    let(body = hole_d + body_t * 2,
        hole = (idx < len(spacing_holes))
                   ? (spacing_holes[idx] * (screw_hole_type == "C" ? 2 : 1))
                   : 0,
        plate_width = max(spacing, (hole > 0) ? hole + screw_hole_margin * 2
                                              : 0))(idx < units - 1)
        ? concat([[base + body, plate_width]],
                 backplate_position(idx + 1, base + body + plate_width))
        : [[base + body, 0]];

module screw_holes() {
  function orelse(v, els) = (v == undef) ? els : v;

  for (i = [0:len(backplate_position) - 1]) {
    pos = backplate_position[i];
    ih = orelse(inside_holes[i], 0);
    sh = orelse(spacing_holes[i], 0);

    if (ih > 0)
      translate([ pos[0] - unit_w(hole_d) / 2, 0, 0 ]) screw_hole_unit(ih);
    if (sh > 0)
      translate([ pos[0] + pos[1] / 2, 0, 0 ]) screw_hole_unit(sh);
  }
}

module screw_hole_unit(d) {
  translate([ 0, hole_d / 2, 0 ]) rotate([ -90, 0, 0 ]) {
    translate([ 0, 0, -hole_d / 2 ])
        cylinder(h = body_t + hole_d / 2 + 0.2, d = d);
    if (screw_overhung_type == "B") {
      w = cos(max_overhung) * d;
      translate([ -w / 2, -d / 2, 0 ]) cube([ w, d, body_t + 0.2 ]);
    }
    if (screw_hole_type == "C") {
      cylinder(h = d, d1 = d * 2, d2 = 0);
      translate([ 0, 0, -hole_d / 2 ])
          cylinder(h = hole_d / 2 + 0.01, d = d * 2);
    }
  }
}

module outside_backplate() if (outside_screw_hole > 0) {
  translate([ backplate_position[0][0] - unit_w, 0, 0 ]) rotate([ 0, 180, 0 ])
      outside_backplate_unit();
  translate([ backplate_position[len(backplate_position) - 1][0], 0, 0 ])
      outside_backplate_unit();
}

module outside_backplate_unit() {
  w = (screw_hole_type == "C" ? outside_screw_hole * 2 : outside_screw_hole) +
      screw_hole_margin * 2;
  fr = outside_screw_hole / 2;

  difference() {
    translate([ 0, hole_d / 2, body_h / 2 ]) rotate([ -90, 0, 0 ])
        linear_extrude(height = body_t) hull() {
      translate([ -0.1, 0, 0 ])
          square(size = [ w / 2 + 0.1, body_h ], center = false);
      translate(v = [ w - fr, fr ]) circle(r = fr);
      translate(v = [ w - fr, body_h - fr ]) circle(r = fr);
    }
    translate([ w / 2, 0, 0 ]) screw_hole_unit(outside_screw_hole);
  }
}

module size_signature() {
  h = (body_h - 1) / 3.0;
  translate([ -hole_d / 2 - body_t + 0.2, hole_d / 2 + body_t - 0.3, 0 ])
      rotate([ 90, 0, 180 ]) linear_extrude(height = 1) {
    translate([ 0, h * 0.5, 0 ])
        text(str(body_h, ",", body_t), size = h - 0.1, halign = "right");
    translate([ 0, -h * 0.5, 0 ])
        text(str(hole_d, ",", slit_w, ",", side_slit_w), size = h - 0.1,
             halign = "right");
    translate([ 0, -h * 1.5, 0 ])
        text(str(spacing, ",", slit_offset), size = h - 0.1, halign = "right");
  }
}

module back_plate() {
  translate([ -unit_w(hole_d) / 2, hole_d / 2, -body_h / 2 ]) cube(
      [ backplate_position[len(backplate_position) - 1][0], body_t, body_h ]);
}

module unit(hole_d, body_t) {
  half_unit(hole_d, body_t);
  rotate([ 0, 180, 0 ]) half_unit(hole_d, body_t);
}

module half_unit(hole_d, body_t) {
  difference() {
    base_shape(hole_d, body_t);
    slit(hole_d, body_t);
    side_slit(hole_d, body_t);
  }
}

module side_slit(hole_d, body_t) {
  // edge circle center X
  x = (hole_d + body_t) / 2 - side_slit_w(hole_d);
  rad = x / (hole_d + body_t) * 2;

  difference() {
    translate([
      hole_d * (hole_d + body_t - 2 * side_slit_w(hole_d)) / (hole_d + body_t) / 2,
      -unit_w(hole_d) / 2 - 0.1, 0
    ]) cube([ unit_w(hole_d) / 2, unit_w(hole_d) / 2, body_h / 2 + 0.1 ]);
    for (z = [0.1:slit_w(hole_d) - 0.1:body_h / 2 + slit_w(hole_d) / 2])
      translate([ 0, 0.1, -z ]) slit(hole_d, body_t);
    translate([ x, -sqrt(pow((hole_d + body_t) / 2, 2) - pow(x, 2)), 0 ])
        rotate([ 0, 0, asin(rad) ]) {
      cylinder(h = body_h, d = body_t + 0.01);
      translate([ -body_t, -body_t / 2, 0 ]) cube([ body_t, body_t, body_h ]);
    }
  }
}

module base_shape(hole_d, body_t) {
  difference() {
    union() {
      cylinder(h = body_h / 2, d = hole_d + body_t * 2);
      translate([ -(hole_d / 2 + body_t), 0, 0 ])
          cube([ hole_d + body_t * 2, hole_d / 2 + body_t, body_h / 2 ]);
    }
    translate([ 0, 0, -1 ]) cylinder(h = body_h + 2, d = hole_d);
  }
}

module slit_base(i,hole_d, body_t) {
  translate([ 0, 0, (body_h - slit_offset) / 2 * i / slit_resolution ])
      rotate(180 * i / (slit_resolution * 2), [ 0, 0, 1 ]) slit_base_unit(hole_d, body_t);
}

module slit_base_unit(hole_d, body_t) {
  rotate(90, [ 1, 0, 0 ]) cylinder(h = hole_d / 2 + body_t + 0.1, d = slit_w(hole_d));
}

module slit(hole_d, body_t) {
  for (i = [-slit_resolution:slit_resolution]) {
    hull() {
      slit_base(i,hole_d, body_t);
      slit_base(i - 1,hole_d, body_t);
    }
  }

  hull() {
    slit_base(slit_resolution,hole_d, body_t);
    translate([ 0, 0, body_h / 2 ]) rotate([ 0, 0, 90 ]) slit_base_unit(hole_d, body_t);
  }
}
