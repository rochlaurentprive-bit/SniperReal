shader_type spatial;
render_mode cull_disabled,world_vertex_coords;
global uniform vec4 front_wind;
global uniform vec4 front_motion;
uniform vec4 blade : source_color;
uniform vec4 grain : source_color;
uniform bool snow;
varying vec3 light_color;
void vertex(){
	vec3 root = MODEL_MATRIX[3].xyz;
	float h = max(0.,VERTEX.y-root.y);
	float phase = dot(root.xz, front_wind.xy)*.69;
	float t = front_wind.z;
	float gust = .65*sin(t*2.-phase)+.35*sin(t*3.-phase*1.42);
	vec2 away = root.xz-front_motion.zw;
	float push = 1.-smoothstep(.25,1.38,length(away));
	VERTEX.xz += h*h*(.10*front_wind.xy*front_wind.w*gust + .30*push*away/max(.01,length(away)));
	VERTEX.y -= h*push*.53;
	VERTEX.y -= h*smoothstep(80.,94.,length(away));
	vec3 rgb = mix(blade.rgb,grain.rgb,UV.y);
	rgb = mix(rgb,grain.rgb,.20*h);
	rgb *= COLOR.r * mix(.28,1.19,smoothstep(.02,1.06,h));
	if(snow){ rgb = mix(rgb,vec3(.68,.74,.81),.72*smoothstep(.44,.94,h)); }
	light_color = rgb * (1.-UV.y*.24*abs(sin(COLOR.g*22.)));
	NORMAL = normalize(NORMAL+vec3(0.,.65,0.));
}
void fragment(){
	float spine = (1.-smoothstep(0.,.1,abs(UV.x)))*.23;
	ALBEDO = light_color * (.93-.24*abs(UV.x)+spine+.065*sin(32.*UV.x));
	EMISSION = light_color*.115;
	ROUGHNESS = .95;
	SPECULAR = .12;
}
