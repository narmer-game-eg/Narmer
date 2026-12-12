shader_type spatial;
render_mode specular_disabled, cull_back;

// A carved-relief pass: one key light quantised into three hard tones, with
// shallow grooves cut across every surface so the forms read as cut stone.
uniform vec4 base_col : source_color = vec4(0.8, 0.75, 0.62, 1.0);
uniform float step_hi = 0.50;
uniform float step_lo = 0.10;
uniform float hi_amt = 1.0;
uniform float mid_amt = 0.50;
uniform float lo_amt = 0.09;
uniform float hatch_scale = 7.0;
uniform float hatch_amt = 0.30;
uniform float hatch_axis = 0.0;

varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// the grooves run along the ground plane, so every form is cut the same way
	float coord = mix(wp.y, wp.x, hatch_axis);
	// a wide cut and a thin one, so the surface reads as chiselled stone
	float g = fract(coord * hatch_scale);
	float cut = 0.0;
	if (g > 0.38 && g < 0.52) {
		cut = 1.0;
	} else if (g > 0.72 && g < 0.77) {
		cut = 0.55;
	}
	ALBEDO = base_col.rgb * mix(1.0, 1.0 - hatch_amt, cut);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	float ndl = dot(normalize(NORMAL), normalize(LIGHT));
	float q = lo_amt;
	if (ndl > step_hi) {
		q = hi_amt;
	} else if (ndl > step_lo) {
		q = mid_amt;
	}
	DIFFUSE_LIGHT += q * ATTENUATION * LIGHT_COLOR / PI;
}
