shader_type spatial;
render_mode cull_disabled;
#include "res://cloud_layer.gdshaderinc"

// Both tiling layers use the same world coordinates as the road furniture.
uniform sampler2D earth : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D track : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D field_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D road_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D contact : filter_linear_mipmap, repeat_disable;
uniform sampler2D parcels : filter_linear_mipmap, repeat_disable;
uniform vec3 tint : source_color;
uniform vec3 wheel_colour : source_color;
uniform float wet;
uniform float scale;
uniform float phase;
uniform float curves;
uniform bool economy;
uniform vec2 observer;
uniform vec2 morph = vec2(2000.0, 2100.0);
varying vec3 wp;

void vertex() {
	VERTEX.y += UV.x * smoothstep(morph.x, morph.y, length(VERTEX.xz - observer));
	wp = VERTEX;
}

void fragment() {
	vec2 uv = wp.xz;
	vec2 dirt_uv = uv * 0.24;
	vec2 field_uv = uv / scale;
	vec3 grass = texture(earth, field_uv).rgb;
	vec3 broad = texture(earth, vec2(uv.x-uv.y, uv.x+uv.y)/55.0).rgb;
	vec3 mud = texture(track, dirt_uv).rgb;
	vec2 lane = abs(mod(uv+60.,120.)-60. + sin(uv.yx*.055)*2.1
		+ curves * sin(uv.yx*.104+phase));
	float distance_to_road = min(lane.x,lane.y);
	float irregular = 0.55*grass.r + 0.62*mud.g + 0.4*broad.r;
	float road = 1.-smoothstep(1.92,3.17,distance_to_road+irregular);
	vec2 ruts = 1.0 - smoothstep(vec2(.075),vec2(.32),abs(lane-1.01+(mud.g-.32)*.12));
	float tyre = max(ruts.x,ruts.y);
	float pools = smoothstep(.06,.44, .6*broad.g+.45*mud.g+.12*grass.r);
	// The tracks stop at the edge of the playable valley.
	road *= 1.-smoothstep(193.,226.,max(abs(uv.x),abs(uv.y)));
	float moisture = wet * road * smoothstep(.15,.84,tyre+.4*broad.g) * pools;
	vec3 vegetation = grass*tint*(.70+1.22*broad);
	// Field-scale colour lives beneath the existing grass and mud. Fade
	// toward the natural rock rim and keep road shoulders clear.
	vec3 crop = texture(parcels,uv/512.+.5).rgb;
	float border = max(abs(uv.x),abs(uv.y));
	float ploughed = (1.-smoothstep(174.,229.,border))*smoothstep(2.,8.,distance_to_road);
	float snow = 1.-step(.25,abs(phase-3.));
	vec3 clover = mix(vec3(.49,.69,.48),vec3(.97,.91,.73),crop.r);
	vec3 soil = mix(clover,vec3(.75,.62,.44),smoothstep(.79,.95,crop.r));
	float rows = .65+.41*crop.g;
	vec3 patch = mix(soil,vec3(.97,.98,1.),snow*.88)*rows;
	patch *= mix(.29+.36*snow,1.04,crop.b);
	vegetation *= mix(vec3(1.),patch,ploughed);
	// Darken the shaded forest floor on the outer slope only.
	float wood = smoothstep(202.,278.,border + 18.*(broad.g-.5));
	vegetation *= mix(vec3(1.),mix(vec3(.45,.54,.49),vec3(.78,.81,.86),snow),wood);
	vec3 path = mud*mix(vec3(1.),wheel_colour,tyre*.85);
	// Light occlusion baked from the actual foundations and tree footprints.
	float exposure = texture(contact, wp.xz/512.+.5).r;
	if (!economy) {
		float density = texture(cloud_map, intercept(wp, solar)).r;
		exposure *= 1.-deck.w*coverage(density);
	}
	ALBEDO = mix(vegetation,path,road) * exposure * (1.-.23*moisture);
	ROUGHNESS = mix(.94,.45,moisture);
	SPECULAR = .2 + moisture*.13;
	if (!economy && length(VERTEX)<65.) {
		vec2 a = texture(field_normal,field_uv).rg*2.-1.;
		vec2 b = texture(road_normal,dirt_uv).rg*2.-1.;
		float fade = 1.-smoothstep(24.,65.,length(VERTEX));
		vec2 detail = mix(a,b,road)*fade*(.87-.33*moisture);
		NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX)*vec3(detail.x,0.,-detail.y));
	}
}
