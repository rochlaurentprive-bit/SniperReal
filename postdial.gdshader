shader_type spatial;
render_mode unshaded, fog_disabled;
uniform sampler2D rose : source_color, filter_linear_mipmap_anisotropic;
varying vec2 coord;
void vertex(){
    // The disc is baked into the compass assembly. A cylinder UV atlas
    // would only use a quadrant of the dial for its top.
    coord=VERTEX.xz/.944;
}
void fragment(){
    vec3 face=texture(rose,coord+.5).rgb;
    float edge=length(coord);
    float bevel=1.0-smoothstep(.37,.52,edge);
    vec2 light=vec2(dot(VIEW,vec3(1.,0.,0.)),dot(VIEW,vec3(0.,1.,0.)));
    float ray=dot(coord+light*1.1,vec2(.87,-.49));
    float glare=.14*exp(-abs(ray+.24)*4.)+.18*smoothstep(.13,.15,ray)*(1.-smoothstep(.23,.26,ray));
    ALBEDO=face*vec3(.86,.78,.61)*(.32+.68*bevel)+vec3(.58,.81,.92)*glare;
}
