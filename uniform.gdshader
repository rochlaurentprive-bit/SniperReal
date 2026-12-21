shader_type spatial;
// UV is generated in joint space. Dirt and fibres follow the fabric in motion.
uniform sampler2D pattern : filter_linear_mipmap, repeat_enable;
void fragment() {
	vec2 cloth = texture(pattern, UV).rg - vec2(0.5);
	float wear = clamp(cloth.x * 0.66 + cloth.y * 0.44, -0.41, 0.34);
	vec3 tint = COLOR.rgb * (1.0 + wear * UV2.x);
	ALBEDO = mix(tint, vec3(.37,.305,.202), max(0.,cloth.x-.10)*.56*UV2.x);
	ROUGHNESS = clamp(.91 - .48*UV2.y + cloth.x*.18,.24,1.);
	METALLIC = UV2.y*.42;
	SPECULAR = .25 + UV2.y*.28;
}
