shader_type spatial;
render_mode cull_disabled;
uniform sampler2D earth: source_color,filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D track: source_color,filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tint:source_color;
varying vec3 wp;
void vertex(){ wp=VERTEX; }
void fragment(){
 vec2 uv=wp.xz;
 vec3 grass=texture(earth,uv/5.).rgb;
 vec3 broad=texture(earth,uv/32.).rgb;
 vec3 road=texture(track,uv/4.).rgb;
 vec2 d=abs(mod(uv+60.,120.)-60.+sin(uv.yx*.055)*2.1);
 float w=min(d.x,d.y);
 float r=1.-smoothstep(2.1,3.8,w+grass.r*1.6);
 float rut=1.-smoothstep(.15,.55,abs(w-1.1));
 ALBEDO=mix(grass*(.64+broad*1.05)*tint,road*(1.-rut*.29),r)*(.88+.12*sin(uv.x*.3+uv.y*.16));
 ROUGHNESS=.95;
}
