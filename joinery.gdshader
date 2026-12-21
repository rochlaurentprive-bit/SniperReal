shader_type spatial;

uniform sampler2D boards : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D stucco : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D sky_map : source_color, repeat_enable, filter_linear_mipmap;
uniform float sky_angle;
uniform vec4 paint : source_color;
uniform float region;
uniform vec2 lit;
uniform bool simple;
uniform int dark_rooms = 0;
varying vec3 pos;
varying vec3 normal_local;
varying vec3 eye;
varying float seed;
varying float warmth;
varying float variation;
varying float finish;

void vertex() {
	pos = VERTEX;
	eye = CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz;
	normal_local = NORMAL;
	seed = fract(dot(MODEL_MATRIX[3].xz,vec2(.837,.377)));
	// High bits identify a window and all its trim. Work out the lamp
	// state once per vertex, including the sill and the inside of the jamb.
	int opening = int(UV2.x+.5) >> 4;
	finish = UV2.x - 16.*float(opening);
	warmth = 0.;
	variation = seed;
	if (opening>0) {
		bool side = abs(pos.x)>3.85;
		float level = pos.y-UV.y;
		float x = (side ? -sign(pos.x)*pos.z : sign(pos.z)*pos.x) - UV.x;
		variation = fract(seed+x*.27+level*.412);
		if (level<2. && x>2. && !side){
			warmth = pos.z>0. ? lit.x : lit.y;
		}
		if (region>2.5 && (level>2. || side) && variation>.787) {
			warmth=1.;
		}
		if ((dark_rooms & (1 << (opening-1))) != 0) { warmth=0.; }
	}
}

float edge(float width,float x){
	return 1.-smoothstep(width,width+.012,abs(x));
}

// A recessed room behind all six panes. Intersect the view ray with a
// 3.2 m deep box, then project fabric and a suspended lamp at two depths.
vec3 room(vec2 p,vec2 ray,float lamp,float offset_value){
	vec2 limit = (vec2(1.68,1.47)-sign(ray)*p)/max(abs(ray),vec2(.001));
	float depth = min(3.2,min(limit.x,limit.y));
	vec2 wall = p+ray*depth;
	float side = step(limit.x,3.19)*step(limit.x,limit.y);
	float horizontal = mix(wall.x,depth,side);
	float stripe = .84+.14*smoothstep(.41,.5,abs(fract(horizontal*5.)-.5));
	float border = smoothstep(-.56,-.51,wall.y);
	float corner = .55+.45*smoothstep(0.,.61,abs(3.2-min(limit.x,limit.y)));
	float base = mix(.19,.68*stripe,border)*corner*(1.-.35*side);
	base *= 1.-.66*smoothstep(1.43,1.468,abs(wall.y));
	vec2 q = p+ray*1.12-vec2((offset_value-.5)*.85,.32);
	float shade = edge(.205-.43*q.y,q.x)*edge(.117,q.y);
	float wire = edge(.007,q.x)*step(.12,q.y);
	float halo = 1./(1.+9.*dot(q,q));
	base *= 1.-.87*wire;
	base += lamp*(.86*halo+shade*1.32+edge(.042,length(q+vec2(0.,.134))));
	vec2 cloth = p+ray*.145;
	float fold = .58+.19*sin(cloth.x*94.+cloth.y*.93)+.14*cos(cloth.x*53.);
	float drape = smoothstep(.29,.311,abs(cloth.x)+.17*pow(abs(cloth.y+.19),2.)+.074*offset_value);
	base = mix(base,fold*.94,drape);
	return mix(vec3(.118,.136,.153),vec3(1.06,.527,.155),lamp)*base;
}

void fragment(){
	vec3 n = normalize(normal_local);
	float id = finish;
	vec2 grain_uv = vec2(pos.x+pos.z*.94,-pos.y-pos.z*.24);
	vec3 base = vec3(.4,.267,.169);
	vec3 glow = vec3(0.);
	float rough = .86;
	float metal = 0.;
	float exposure = UV2.y;
	float tone = .82+.28*seed;
	vec3 grain = texture(boards,grain_uv*vec2(1.42,.57)).rgb;
	if (id>2.5 && id<3.5){
		vec3 look = normalize(eye-pos);
		vec3 tangent = cross(vec3(0.,1.,0.),n);
		vec2 ray = -vec2(dot(look,tangent),look.y)/max(.16,dot(look,n));
		vec3 interior = mix(vec3(.038,.04,.041),vec3(.64,.307,.094),warmth);
		vec3 reflected = vec3(.38,.46,.54);
		if (!simple){
			interior = room(UV,ray,warmth,variation);
			vec3 r = reflect(-look,n);
			vec2 sphere=vec2(.5+(atan(r.x,-r.z)-sky_angle)/6.283185,acos(clamp(r.y,-1.,1.))/3.141593);
			reflected = textureLod(sky_map,sphere,2.38).rgb;
		}
		float fresnel = pow(1.-clamp(dot(look,n),0.,1.),3.);
		float frame = smoothstep(.002,.043,min(.25-abs(fract(UV.x*2.)-.5)*.5,.24-abs(fract(UV.y/.48+.5)-.5)*.48));
		float edge_light = (.76+.24*frame)*(.87+.16*grain.r);
		glow = (interior*(1.-.6*fresnel)+(reflected+vec3(.12,.158,.19))*(.214+.405*fresnel)*(.96+.56*UV.y))*edge_light;
		base = vec3(.029,.043,.052);
		// Partially worn paper tape on a few panes facing the front.
		if (region>1.5 && variation<.27 && !simple) {
			float strip = abs(abs(UV.x)-abs(UV.y)*.694);
			float tape = (1.-smoothstep(.016,.022,strip))*(.82+.16*grain.r);
			glow*=1.-.92*tape;
			base=mix(base,vec3(.68,.581,.405),tape);
		}
		rough = .26;
	} else if (id>.5 && id<1.5){
		metal=.42;
		rough=.56;
		base=vec3(.217,.214,.195)*(.76+.57*grain.r);
	} else if ((id>1.5 && id<2.5)||id>7.5){
		vec3 rock=texture(stucco,grain_uv*.58).rgb;
		base=mix(vec3(.675,.593,.485),vec3(.52,.362,.244),step(7.5,id))*(.26+rock*.9);
		if (region==3. && n.y>.8) {
			base=vec3(.93,.94,.99);
		}
	} else {
		if(id>3.5 && id<4.5){
			base=paint.rgb*tone;
			float rail = 1.-smoothstep(.178,.19,abs(abs(UV.x)-.856));
			float rib = fract(UV.y*13.);
			float wear = smoothstep(.61,.89,grain.r);
			if (region==1. || region==4.) {
				exposure *= 1.+rail*(smoothstep(.08,.94,rib)*.29-.13-.45*(1.-smoothstep(.03,.12,rib)));
			} else {
				exposure *= .69+.31*smoothstep(.01,.064,fract(UV.x*7.));
			}
			base=mix(base,vec3(.507,.344,.221),wear*.73);
		} else if(id>4.5 && id<5.5){
			base=vec3(.773,.699,.536);
		} else if(id>5.5 && id<6.5){
			exposure *= .54+.46*smoothstep(.01,.065,fract(UV.x*5.));
		} else if(id>6.5){
			base=vec3(.08,.052,.032);
		}
		base*=.58+grain*.85;
	}
	if (warmth>.5 && (id<2.5 || id>3.5)) {
		vec2 delta = max(abs(UV)-vec2(.49,.704),vec2(0.));
		float spill = 1./(1.+68.*dot(delta,delta));
		glow = vec3(.49,.189,.04)*spill*(.44+grain.r)*(.26+.64*abs(n.y)+.15*abs(n.x));
	}
	ALBEDO=base*exposure;
	ROUGHNESS=rough;
	METALLIC=metal;
	EMISSION=glow;
}
