shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;

// One instanced ground pass for the nearest patrols, even in economy mode.
void fragment() {
	vec2 uv = UV * 2.0 - 1.0;
	float edge = clamp(1.0 - dot(uv, uv), 0.0, 1.0);
	ALBEDO = vec3(.013,.016,.020);
	ALPHA = edge * edge * COLOR.a;
}
