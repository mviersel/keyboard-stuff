// Bad Temper travel sandwich V1 (all dimensions in mm).
// Select part in Customizer or pass -D 'part="..."' to OpenSCAD.
// Keyboard thickness = bottom of case to tallest keycap.
include <profile.scad>
part = "frame_A";  // [case_A,case_B,frame_A,frame_B,outer_A,outer_B,spacer,rail_test]
keyboard_height = 24;
keycap_gap = 2;
case_height = 5;
rail_thickness = 2.4;
end_thickness = case_height-rail_thickness;
gap_total = 2*keyboard_height+keycap_gap;
spacer_height = gap_total-2*case_height;
opening_clearance = 1.2;
middle_clearance = 3.0;
$fn = 40;
origin_x = 73.86703;
origin_y = -18.337753;
case_width = 122.01230;
right_edge=113.96;
left_band_y=49;
right_band_y=61;
rail_projection=5;
band_width=9;
module body_profile(clearance=0) {
  offset(delta=clearance) polygon(profile);
}
module rounded_box_2d(x1,y1,x2,y2,r=1) {
  hull() for(x=[x1+r,x2-r]) for(y=[y1+r,y2-r])
    translate([x,y]) circle(r=r);
}
// The rail extends beyond case walls. Attachment overlaps the existing
// wall and floor; the rail does not extend into the existing PCB cavity.
module rails_2d() {
  difference() {
    union() {
      rounded_box_2d(-rail_projection,29,.65,69,.65);
      rounded_box_2d(right_edge-.65,45,right_edge+rail_projection,78,.65);
    }
    // Shallow locator grooves for 5–8 mm narrow elastic bands
    translate([-rail_projection-.1,left_band_y-band_width/2]) square([.55,band_width]);
    translate([right_edge+rail_projection-.45,right_band_y-band_width/2]) square([.55,band_width]);
  }
}
module case_A() {
  union() {
    translate([-origin_x,-origin_y,1]) import("Case_original.stl",convexity=10);
    linear_extrude(rail_thickness) rails_2d();
  }
}
module mirrored() {translate([case_width,0,0]) mirror([1,0,0]) children();}
module outer_outline() {
  difference() {
    rounded_box_2d(-8,-6,130,99.6,3);
    // Tapered exterior recesses keep the band paths close to anchor rails.
    polygon([[-12,left_band_y-13],[-8,left_band_y-13],[-6,left_band_y-8],
             [-6,left_band_y+8],[-8,left_band_y+13],[-12,left_band_y+13]]);
    polygon([[134,right_band_y-17],[130,right_band_y-17],[121,right_band_y-8],
             [121,right_band_y+8],[130,right_band_y+17],[134,right_band_y+17]]);
  }
}
module end_plate_2d() {
  difference(){
    outer_outline(); body_profile(opening_clearance);
    // Open side slots provide clearance under the flange tips for the bands.
    translate([-12,left_band_y-5.5]) square([8.75,11]);
    translate([right_edge+3.3,right_band_y-5.5]) square([20,11]);
  }
}
module mid_2d() {
  difference(){outer_outline();body_profile(middle_clearance);}
}
module end_plate(){linear_extrude(end_thickness) end_plate_2d();}
module spacer(h=spacer_height){linear_extrude(h) mid_2d();}
module frame_A(){
  // Print with the thin flanged end plate on the bed; no top overhang.
  union(){
    end_plate();
    translate([0,0,end_thickness-.02]) spacer(spacer_height/2+.02);
  }
}
module rail_test() {
  // Cut out a 20 mm long section of the original case + rail to test band grip.
  intersection() {
    case_A();
    translate([-6,left_band_y-10,0]) cube([12,20,5]);
  }
}
if(part=="case_A") case_A();
if(part=="case_B") mirrored() case_A();
if(part=="frame_A") frame_A();
if(part=="frame_B") mirrored() frame_A();
if(part=="outer_A") end_plate();
if(part=="outer_B") mirrored() end_plate();
if(part=="spacer") spacer();
if(part=="rail_test") rail_test();
