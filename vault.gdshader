shader_type sky;
#include "res://cloud_layer.gdshaderinc"

uniform sampler2D panorama : source_color, filter_linear_mipmap, repeat_enable;
#include "res://panorama.gdshaderinc"
uniform vec3 horizon : source_color;
uniform vec3 warm : source_color;
uniform vec3 shadow_tone : source_color;
uniform float glow;
uniform bool economy;
global uniform float front_height;

void sky() {
	vec3 ray = normalize(EYEDIR);
	float along = max(0., dot(ray, solar));
	vec2 uv = panorama_uv(ray);
	vec3 base = textureLod(panorama,uv,0.).rgb;
	float air = 1.-smoothstep(.0,.31,ray.y);
	vec3 tint = mix(base,horizon,air*.34);
	float obstruction = 0.;
	if (!AT_CUBEMAP_PASS && ray.y > .025) {
		vec2 q = intercept(vec3(front_motion.z, front_height, front_motion.w), ray);
		float fill = texture(cloud_map,q).r;
		float light = texture(cloud_map,q+.009*solar.xz).r;
		if (!economy) {
			float detail = texture(cloud_map, q*3. + vec2(.23,.57)).r;
			fill += .16 * (detail-.5);
		}
		float edge = coverage(fill);
		float silver = clamp(.32 + (fill-light)*1.85 + (.53-fill)*.85,0.,1.);
		vec3 cloud = mix(shadow_tone, mix(warm, vec3(1.), .33), silver);
		cloud += warm * (1.-edge) * .42 * pow(along,8.);
		obstruction = edge * smoothstep(.025,.15,ray.y);
		tint = mix(tint,cloud,obstruction*.85);
	}
	// Forward scattering and a half-degree solar disc, both behind the cloud layer.
	float radius = length(ray-solar);
	float disc = 1.-smoothstep(.004,.006,radius);
	float scatter = .32*exp(-radius*4.) + .72*exp(-radius*20.);
	vec3 beam = warm * scatter + vec3(.94,.86,.69) * (disc*2. + exp(-radius*85.));
	COLOR = tint + glow*beam*(1.-.87*obstruction);
}
