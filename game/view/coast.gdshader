shader_type sky;
void sky() {
	vec3 ray=EYEDIR;
	float h=max(0.0,ray.y);
	vec3 col=mix(vec3(1.0,0.59,0.32),vec3(0.95,0.39,0.30),smoothstep(0.,0.19,h));
	col=mix(col,vec3(0.14,0.27,0.53),pow(smoothstep(0.03,0.69,h),0.62));
	vec3 sun=normalize(vec3(0.31,0.15,-1.0));
	float dist=distance(ray,sun);
	col+=vec3(0.8,0.46,0.14)*exp(-dist*6.0);
	col=mix(col,vec3(1.,0.98,0.76),1.0-smoothstep(0.061,0.063,dist));
	float stripe=sin(38.*ray.x+7.*sin(ray.z*15.)+38.*h)*0.012;
	float w=sin(h*130.+stripe*54.+sin(ray.x*7.0)*1.4);
	col+=vec3(0.22,0.12,0.08)*smoothstep(0.84,1.,w)*smoothstep(0.5,1.,sin(ray.x*22.+ray.z*13.+h*27.))*0.42*smoothstep(0.03,0.21,h)*(1.-smoothstep(0.29,0.65,h));
	COLOR=col;
}

