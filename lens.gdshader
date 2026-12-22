shader_type spatial;

// One forward draw per rigid assembly. The glove carries finger IDs in
// UV2.y. Keep finish coordinates in bind space so the grain bends with it.
uniform sampler2D sky_map : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform sampler2D steel : filter_linear_mipmap, repeat_enable;
#include "res://panorama.gdshaderinc"
uniform mat3 cuff;
uniform vec3 joint;
uniform float roll_left=0.;
uniform float release_left = 0.;
uniform vec4 flex = vec4(0.);
uniform bool simple = false;
varying vec3 pos;
varying vec3 local_n;
varying vec3 local_eye;

vec2 turn(vec2 v, float t) {
	float c=cos(t),s=sin(t);
	return vec2(c*v.x-s*v.y,s*v.x+c*v.y);
}

void vertex() {
	pos = VERTEX;
	local_n = NORMAL;
	local_eye = transpose(mat3(MODEL_MATRIX))*(CAMERA_POSITION_WORLD-MODEL_MATRIX[3].xyz);
	// The left glove slides clear before the wrist turns towards the eye.
	if(release_left>0. && UV.x<.5){
		float tip = smoothstep(-.067,-.017,pos.y);
		float a = release_left * tip * (pos.x>0. ? -.78 : .32);
		vec2 pivot = vec2(pos.x>0. ? .028 : -.041,-.066);
		VERTEX.xy = pivot+turn(pos.xy-pivot,a);
		NORMAL.xy = turn(NORMAL.xy,a);
	}
	if(roll_left>0. && UV.x<.5){
		// The cuff mask keeps the strap and folds fixed as the glove closes.
		float thumb = (1.-smoothstep(-.038,-.023,pos.x))*smoothstep(-.061,-.012,pos.y);
		VERTEX.x += .042*thumb*roll_left;
		VERTEX.y -= .010*thumb*roll_left;
		vec3 arm = transpose(cuff)*(VERTEX-joint);
		vec3 axis = transpose(cuff)*NORMAL;
		float twist = -2.70*roll_left;
		arm.xy = turn(arm.xy,twist);
		axis.xy = turn(axis.xy,twist);
		VERTEX = joint + cuff * arm;
		NORMAL = cuff * axis;
	}
	float finger = UV2.y;
	if(finger>.5 && finger<4.5){
		float side = finger-2.5;
		float release = flex.x + flex.y * (finger<2.5 ? .09 : .42);
		float swing = release * (.49-side*.027) + (finger<1.5 ? flex.w*.22 : .0);
		// Separate knuckle and middle joints, softened at the two creases.
		float tip = UV.y;
		float base = UV.x;
		vec2 pip = vec2(.014,-.031);
		vec2 mcp = vec2(.022,.006);
		VERTEX.yz = pip+turn(VERTEX.yz-pip,swing*1.12*tip);
		VERTEX.yz = mcp+turn(VERTEX.yz-mcp,swing*base);
		NORMAL.yz = turn(NORMAL.yz,swing*(base+1.12*tip));
		VERTEX.x += .0041*side*base*release;
	} else if(finger>4.5){
		float t=(1.-smoothstep(.005,.069,pos.z))*(flex.z*.58-flex.y*.18);
		vec2 pivot = vec2(-.025,.051);
		VERTEX.xz = pivot+turn(VERTEX.xz-pivot,-t);
		NORMAL.xz = turn(NORMAL.xz,-t);
		VERTEX.y-=.012*flex.z*(1.-smoothstep(.0,.060,pos.z));
	}
}

vec3 panorama(vec3 r,float blur) {
	vec2 uv=panorama_uv(r);
	return textureLod(sky_map,uv,blur).rgb;
}

vec3 ocular(vec3 look, mat3 axis_to_world) {
	vec2 p=(pos.xy-vec2(0.,.082))/.028;
	float r=length(p);
	// A convex front coating and a recessed, off-axis exit pupil.
	vec3 curve=normalize(vec3(p*.61,1.));
	vec3 reflected=axis_to_world*reflect(-look,curve);
	vec3 sky=panorama(reflected,1.4);
	vec2 axis=look.xy/max(.26,look.z);
	vec2 pupil=p-axis*1.12;
	float stop=1.-smoothstep(.68,.98,length(pupil));
	vec3 glint=mix(vec3(.075,.139,.165),vec3(.26,.33,.45),smoothstep(-.41,.66,p.y));
	float band=exp(-13.*abs(p.y+.23*p.x+.36*axis.y-.45));
	float rim=exp(-48.*abs(r-.852));
	vec3 ret=vec3(.016,.028,.036)+sky*glint*1.65;
	ret+=vec3(.14,.161,.124)*band+vec3(.1,.177,.21)*rim;
	ret+=vec3(.168,.215,.198)*stop*(1.-.8*length(pupil));
	ret+=vec3(.61,.7,.76)*exp(-39.*dot(p+vec2(.39,-.52)+axis*.71,p+vec2(.39,-.52)+axis*.71));
	ret+=vec3(.134,.082,.042)*exp(-19.*length(p-axis*.48-vec2(.24,-.41)));
	// The head blocks the sky when the eye reaches the exit pupil.
	// Let the etched wires resolve on the glass before the optical view.
	float near_eye = 1.-smoothstep(.15,.245,local_eye.z);
	float wires = 1.-smoothstep(.002,.009,min(abs(p.x),abs(p.y)));
	ret *= (1.-.72*near_eye)*(1.-.91*near_eye*wires);
	return ret*(1.-.9*smoothstep(.75,1.01,r));
}

void fragment(){
	float id=UV2.x;
	vec3 n=normalize(local_n);
	vec3 look=normalize(local_eye-pos);
	vec2 flat_uv=vec2(pos.x+.77*pos.y,pos.z+.22*pos.y);
	float wear=texture(steel,flat_uv*6.2).g;
	float edge=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	vec3 base=vec3(.18);
	vec3 glow=vec3(.0);
	float metal=0.;
	float rough=.66;
	if(id>9.5 && id<10.5){
		base=vec3(0.);
		rough=1.;
		glow=ocular(look,mat3(MODEL_MATRIX));
	} else if(id>2.5 && id<3.5) {
		vec2 uv=vec2((pos.x*.6+pos.y)*6.2,pos.z*1.65);
		float fibre=texture(grain,uv).r;
		float pore=texture(grain,uv*vec2(4.,2.)).r;
		base=mix(vec3(.23,.09,.047),vec3(.564,.307,.146),smoothstep(.13,.91,fibre));
		base*=.78+.43*pore;
		glow=base*(.12+.24*edge);
		rough=.52+.21*pore;
	} else if((id>3.5 && id<6.5)||(id>10.5 && id<12.5)) {
		vec2 uv=vec2(pos.x+pos.y*.68,pos.z+pos.y*.4);
		float noise=texture(grain,uv*6.3).b;
		float pore=texture(grain,uv*18.).b;
		if(id>5.5 && id<6.5){
			float threads=sin(uv.x*3150.)*sin(uv.y*3350.);
			float weave=1.+.13*threads*(1.-smoothstep(.00035,.0013,length(fwidth(uv))));
			float fold=.89+.11*sin(uv.y*205.+sin(uv.x*66.)*1.63);
			base=vec3(.4,.416,.305)*weave*fold*(.62+.61*noise);
			rough=.94;
			base*=.81+.36*pore;
		} else {
			base=vec3(.327,.197,.117);
			if(id>4.5 && id<5.5) base=vec3(.61,.434,.272);
			if(id>10.5) base=vec3(.255,.14,.075);
			if(id>11.5) base=vec3(.436,.296,.186);
			float crease=1.-.27*exp(-24.*abs(sin(uv.y*222.+1.56*sin(uv.x*74.)+noise*.8)));
			base*=crease*(.57+.54*noise+.32*pore);
			rough=.684+.226*noise;
		}
		glow=base*(.132+.31*edge);
	} else if(id>7.5 && id<8.5) {
		base=vec3(.032,.038,.045);
	} else {
		base=vec3(.255,.29,.322);
		if(id>.5 && id<1.5) base=vec3(.555,.568,.55);
		if(id>1.5) base=vec3(.131,.158,.181);
		if(id>6.5 && id<7.5) base=vec3(.79,.593,.329);
		if(id>8.5 && id<9.5) base=vec3(.953,.683,.303);
		if(id>12.5 && id<13.5) base=vec3(.781,.374,.202);
		if(id>13.5) {
			float a=atan(pos.x,pos.y-.082)*7.63944;
			float tick=1.-smoothstep(.04,.1,abs(fract(a)-.5));
			base=mix(base,vec3(.855,.73,.501),tick*step(pos.z,.012+.002*cos(2.0944*a)));
		}
		float patina = texture(grain,flat_uv*vec2(5.7,4.2)).g;
		float line = smoothstep(.71,.96,patina)*smoothstep(.131,.24,wear);
		base=mix(base*(.41+.93*wear+.4*patina),vec3(.61,.592,.529),line*.66);
		vec3 r=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
		vec3 sky=simple ? vec3(.42,.495,.535) : panorama(r,3.45);
		if(id<.5 && abs(n.x)>.65 && pos.z<-.183 && pos.z>-.271 && abs(pos.y-.082)<.014){
			vec2 serial=vec2(.5-sign(n.x)*(pos.z+.227)/.088,.5-(pos.y-.082)/.028);
			float stamp=texture(grain,serial).a;
			base=mix(base,vec3(.693,.61,.456),stamp*.94);
		}
		metal=.54;
		rough=.27+.21*patina;
		glow=base*(.187+.23*edge)+(sky+.11)*(.049+.23*edge)*(.37+.84*base);
	}
	ALBEDO=base;
	METALLIC=metal;
	ROUGHNESS=rough;
	EMISSION=glow;
}
