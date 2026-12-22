shader_type spatial;
render_mode cull_disabled, unshaded, fog_disabled;
uniform sampler2D surface_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D stamp : filter_linear, repeat_disable;
uniform bool form;
uniform bool wood;
uniform bool marked;
uniform vec2 pin;
uniform float warmth;
uniform float angle;
uniform float stroke;
uniform float lamp;
varying vec3 table_pos;

void vertex(){
    // Curled corners and a narrow crease along the folded telegram.
    if(form) {
        float edge = pow(abs(UV.x * 2.0 - 1.0), 6.0);
        VERTEX.y += (0.024 + 0.014 * sin(UV.y * 7.0)) * edge
                    + 0.012 * exp(-abs(UV.x - 0.475) * 55.0);
    }
    table_pos = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
}
mat2 turn(float t) {
    return mat2(vec2(cos(t),sin(t)),vec2(-sin(t),cos(t)));
}
float rect_dist(vec2 p,vec2 r){
    vec2 d=abs(p)-r;
    return length(max(d,vec2(0.0)))+min(max(d.x,d.y),0.0);
}
void fragment(){
    vec2 p=table_pos.xz;
    vec2 q=turn(angle)*(p-vec2(0.49,0.0));
    vec3 col=texture(surface_tex,UV).rgb;
    float shade=1.0;
    if(form){
        vec2 local=turn(-0.115)*(q-vec2(.91,.62));
        vec2 uv=local/vec2(.94,.335)+vec2(.5);
        float ink=texture(stamp,uv).r;
        if(marked) col=mix(col,vec3(.49,.028,.016),ink*.95);
        shade-=.52*stroke*exp(-max(0.0,rect_dist(local,vec2(.49,.18)))*8.0);
        shade-=.10*(1.0-smoothstep(.0,.055,min(UV.x,1.0-UV.x)));
    } else {
        // Shadows are attached to the paper, compass and pin, not the camera.
        if(wood) col*=vec3(.56,.38,.24);
        vec2 pencil=turn(-.26)*(p-vec2(2.43,.37));
        shade*=1.-.67*exp(-max(0.,rect_dist(pencil,vec2(.066,1.15)))*18.);
        vec2 tube=turn(.27)*(p-vec2(-.69,1.41));
        shade*=1.-.62*exp(-max(0.,rect_dist(tube,vec2(.41,.09)))*16.);
        float paper=rect_dist(q-vec2(-.02,.03),vec2(1.59,1.0));
        shade*=1.0-.74*exp(-max(0.0,paper)*20.0);
        shade*=1.0-.76*exp(-max(0.0,length(p-vec2(-2.03,.735))-.55)*11.0);
        vec2 dp=p-pin;
        float ring=length(dp)+.008*sin(dp.x*39.)+.007*cos(dp.y*47.);
        float line=abs(ring-.29);
        col=mix(col,vec3(.45,.025,.02),.76*(1.0-smoothstep(.008,.015,line)));
        shade*=1.0-.72*exp(-length(dp)*19.0);
        shade*=1.0-.52*exp(-length(dp+vec2(.071,-.05))*11.0);
    }
    float l=dot(p,vec2(.46,.88));
    float slat=.54+.46*smoothstep(.035,.23,abs(sin(l*2.1+.51)));
    float edge=1.0-smoothstep(1.18,4.6,length(p-vec2(.5,0.)));
    vec3 ambient=mix(vec3(.38,.45,.51),vec3(.55,.45,.37),warmth);
    vec3 key=vec3(1.04,.84,.62)*slat*edge*lamp;
    ALBEDO=col*(ambient*.55+key)*shade;
}
