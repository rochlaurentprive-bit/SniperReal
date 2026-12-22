shader_type canvas_item;
render_mode unshaded;

// One pass for the existing film grain, peripheral injury and the sight.
// All optical distances are fractions of the viewport height.
uniform vec2 rotation_cs = vec2(1.,0.);
uniform float turn = 0.;
uniform float hurt = 0.;
uniform float aspect = 1.;
uniform float aperture = 0.;
uniform float approach = 0.;
uniform vec2 eye = vec2(0.);
uniform vec2 light_axis = vec2(0.,-1.);
uniform vec3 daylight = vec3(1.);
uniform sampler2D wear : filter_linear, repeat_enable;
uniform bool simple = false;

float ridge(float d, float centre, float width) {
	return 1.-smoothstep(0.,width,abs(d-centre));
}

vec3 bezel(vec2 p, float r, float d, float noise) {
	vec2 dir = p/r;
	float facing = dot(dir,light_axis);
	float shine = smoothstep(.53,1.,facing);
	float bounce = smoothstep(.7,1.,-facing);
	vec3 sky = mix(vec3(.37,.48,.61),daylight,shine);
	vec3 edge = sky*(.09+.48*shine+.25*bounce);
	float mottling = .79 + .28*noise;
	float grooves = .0;
	if (!simple) {
		mottling *= .45+texture(wear,mat2(rotation_cs*vec2(1.,-1.),rotation_cs.yx)*p*3.1).g;
		// The same 64 ribs as the rear ring on the 3D model.
		grooves = .5+.5*cos(64.*(atan(p.y,p.x)-turn));
	}
	float shoulder = smoothstep(.018,.025,d)*(1.-smoothstep(.051,.054,d));
	float teeth = smoothstep(.055,.06,d)*(1.-smoothstep(.069,.074,d));
	float polish = ridge(d,.002,.003)+.41*ridge(d,.013,.002)
		+.64*ridge(d,.025,.004)+.83*ridge(d,.051,.003);
	float steel = shoulder*(.14+.16*smoothstep(.033,.051,d)) + .13*ridge(d,.008,.006);
	steel += teeth*(.09+.44*grooves);
	vec3 body = vec3(.014,.019,.023)+vec3(.025,.028,.031)*shoulder;
	return body + (steel+.69*polish)*edge*mottling;
}

void fragment() {
	vec2 uv = UV-.5;
	float v = smoothstep(.15,.78,length(uv));
	float n = fract(sin(dot(floor(FRAGCOORD.xy),vec2(12.9898,78.233)))*43758.5453);
	vec4 film = vec4(.02+hurt,.04,.055,clamp(v*(.66+hurt*.35)+n*.06,0.,.98));
	vec2 p = uv*vec2(aspect,1.);
	float r = length(p);
	if (aperture > 0.) {
		float d = r-aperture;
		if (d > .075) {
			film = vec4(.014,.019,.023,1.);
		} else {
			// Only the shadow of the exit pupil moves. Scene and reticle
			// stay on the camera axis, including during a rapid pan.
			float pupil = length(p-eye)/aperture;
			float shade = .22*smoothstep(.59,1.,pupil)+.76*smoothstep(.89,1.05,pupil);
			float rim = ridge(d,-.006,.006);
			film.a = min(.99,film.a + (1.-film.a)*shade + approach*.27);
			film.rgb += rim*vec3(.047,.099,.115);
			if (d > -.0015) {
				vec3 metal = bezel(p,r,d,n);
				film = mix(film,vec4(metal,1.),smoothstep(-.0015,.0015,d));
			}
		}
	} else if (approach > 0.) {
		film.a = mix(film.a,.98,approach*smoothstep(.16,.43,r));
	}
	COLOR = film;
}
