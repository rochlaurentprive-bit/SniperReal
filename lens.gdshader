shader_type spatial;
render_mode unshaded, fog_disabled;
varying vec2 disc;

void vertex() {
	disc = (VERTEX.xy - vec2(0., 0.082)) / 0.028;
}

void fragment() {
	vec2 p = disc + (VIEW_MATRIX * MODEL_MATRIX)[2].xy * 0.47;
	float r = length(disc);
	float horizon = smoothstep(-0.12, 0.57, p.y + 0.22*p.x);
	vec3 glass = mix(vec3(0.015,0.036,0.043), vec3(0.13,0.29,0.34),horizon);
	glass += vec3(0.13,0.08,0.034)*exp(-8.0*abs(p.y+0.14*p.x-0.26));
	glass += vec3(0.08,0.16,0.25)*exp(-25.0*abs(length(p+vec2(0.13,-0.05))-0.86));
	glass += vec3(0.42,0.51,0.54)*smoothstep(0.0,1.0,1.0-5.0*length((p-vec2(-0.41,0.54))*vec2(0.5,1.9)));
	ALBEDO = glass*(1.0-0.8*smoothstep(0.66,1.0,r));
}
