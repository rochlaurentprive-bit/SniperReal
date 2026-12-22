shader_type spatial;
uniform sampler2D sky_map : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform sampler2D card : source_color, filter_linear_mipmap, repeat_disable;
#include "res://panorama.gdshaderinc"
uniform vec3 angles;
uniform bool simple;
varying vec3 p;

void vertex(){
	p=VERTEX;
}

void fragment(){
	float id=UV2.x;
	vec3 refl=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
	float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	float noise=texture(grain,(p.xz+p.y*.54)*14.).b;
	vec3 tint;
	vec3 glow;
	float metal=.0;
	float rough=.58;
	if(id<.5){
		// Clockwise bearings in UV space. The card rotates below a fixed
		// lubber line. A separate amber triangle follows the selected leg.
		float c=cos(angles.x),s=sin(angles.x);
		vec2 q=vec2(c*UV.x-s*UV.y,s*UV.x+c*UV.y);
		float r=length(UV);
		vec3 paper=texture(card,.5+.5*q).rgb;
		paper*= (.81+.28*noise)*(1.-.68*smoothstep(.76,1.,r));
		vec2 target=vec2(sin(angles.y),-cos(angles.y));
		float tip=dot(target,UV);
		float cross_track=abs(dot(vec2(-target.y,target.x),UV));
		float arrow=(1.-smoothstep(.0,.014,cross_track-.54*(.555-tip)))*smoothstep(.33,.36,tip)*(1.-smoothstep(.55,.565,tip));
		paper=mix(paper,vec3(1.,.31,.018),arrow*smoothstep(.4,.9,angles.z));
		vec3 ray=normalize(refl+mat3(MODEL_MATRIX)*vec3(-UV.y,0.,-UV.x)*.42);
		vec3 sky=simple ? vec3(.31,.39,.47) : textureLod(sky_map,panorama_uv(ray),1.55).rgb;
		float glint=exp(-13.*abs(UV.y+.45*UV.x+.53+refl.y*.42));
		tint=paper*.21;
		glow=paper*.82+sky*(.112+.19*rim)+vec3(.12,.15,.185)*glint;
		rough=.33;
	} else if(id<1.5){
		float edge=abs(UV.y-99.);
		float seam=1.-smoothstep(.24,.8,abs(edge-17.8));
		float stitch=smoothstep(.2,.6,cos(82.*UV.x));
		float groove=1.-smoothstep(.0,1.1,abs(edge-15.7));
		tint=mix(vec3(.23,.098,.047)*(.59+.81*noise)*(1.-.61*groove),vec3(.76,.56,.32),stitch*seam);
		glow=tint*(.35+rim*.37);
	} else {
		float ridge=id>4.5 ? .72+.28*sin(atan(UV.y,UV.x)*96.) : 1.;
		vec3 brass=id<2.5 ? vec3(.099,.084,.055) : (id<3.5 ? vec3(.53,.365,.162) : vec3(.872,.673,.351));
		float mark=(1.-smoothstep(.006,.025,abs(UV.x)))*step(UV.y,-.99);
		tint=mix(brass*(.58+noise*.74)*ridge,vec3(.98,.94,.64),mark);
		vec3 sky=simple ? vec3(.42,.49,.52) : textureLod(sky_map,panorama_uv(refl),3.).rgb;
		glow=tint*(.37+.46*rim+.77*sky)+vec3(.42,.27,.11)*mark;
		rough=.22+.24*noise;
		metal=.61;
	}
	ALBEDO=tint;
	EMISSION=glow;
	METALLIC=metal;
	ROUGHNESS=rough;
}
