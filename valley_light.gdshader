shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, fog_disabled, shadows_disabled;
#include "res://cloud_layer.gdshaderinc"
uniform highp sampler2D scene_depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler3D irradiance : repeat_disable, filter_linear;
uniform sampler2D mist : repeat_enable, filter_linear;
uniform vec3 day : source_color;
uniform vec3 shade : source_color;
uniform float strength;
uniform float focus;

void vertex() {
	POSITION = vec4(VERTEX.xy,1.,1.);
}

void fragment() {
	float depth = textureLod(scene_depth,SCREEN_UV,0.).r;
	// The Compatibility renderer uses OpenGL clip coordinates, including Z.
	vec4 position = INV_PROJECTION_MATRIX * vec4(vec3(SCREEN_UV,depth)*2.-1.,1.);
	vec3 local = position.xyz / max(.000001,position.w);
	float range_m = min(87.,length(local));
	vec3 ray = mat3(INV_VIEW_MATRIX)*normalize(local);
	vec3 eye = CAMERA_POSITION_WORLD;
	vec3 path = ray*range_m;
	float along = max(0.,dot(ray,solar));
	vec2 light = vec2(0.);
	if(range_m>1.5) {
		// Stratify the ray in screen space without a time-varying sparkle.
		float jitter = fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))));
		vec3 start = (eye.xzy+vec3(240.,240.,4.))/vec3(480.,480.,30.);
		vec3 step_uv = path.xzy / vec3(480.,480.,30.)*.1;
		vec3 q = start + (.22+.56*jitter)*step_uv;
		for(int i=0;i<10;i++) {
			float s = textureLod(irradiance,q,0.).r*2.-1.;
			float pool = 1.-smoothstep(.76,1.,q.z);
			light += max(vec2(s,-s),vec2(0.))*pool;
			q += step_uv;
		}
		light *= .1;
	}
	float height_mask = 1.-smoothstep(185.,236.,max(abs(eye.x),abs(eye.z)));
	float distance_mask = smoothstep(1.5,14.,range_m)*(1.-exp(-range_m*.027));
	vec3 mid = eye + path*.42;
	vec2 drift = front_motion.xy;
	vec2 uv = mid.xz*.019 + mid.y*vec2(.008,.051);
	float vapour = textureLod(mist,uv-5.*drift,0.).r;
	vapour += .35*textureLod(mist,uv*2.8-14.*drift,0.).r;
	float overcast = coverage(textureLod(cloud_map,intercept(mid,solar),0.).r);
	float forward = .44 + .80*pow(along,5.) + .49*pow(along,26.);
	float lit = light.x*forward*(1.-.53*overcast);
	float cool = light.y*1.08;
	float amount = strength*height_mask*distance_mask*(.41+.87*vapour)*(1.-.91*focus);
	ALBEDO = mix(shade,day*1.34,lit/max(.001,lit+cool));
	ALPHA = clamp(amount*(lit+cool),0.,.42);
}
