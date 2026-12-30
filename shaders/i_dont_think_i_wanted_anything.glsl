#define myTime iTime
vec2 one = vec2(1.0, 0.0);

float distance2(vec2 a, vec2 b){
    return dot(a-b, a-b);
}

float length2(vec4 a){
    return dot(a, a);
}

float rnd(vec2 uv) {
    return fract(sin(dot(mod(uv,153.789),vec2(12.9898,78.233)))*43758.5453);
}

vec4 rnd24(vec2 uv) {
    return vec4(rnd(uv),
                rnd(uv+17.2),
                rnd(uv+120.134),
                0.0);
}

vec4 rand24l(vec2 uv, float l) {
    vec2 samplePos0 = uv/l;
    vec2 sp0 = floor(samplePos0);
    vec2 sp1 = sp0 + one.xy;
    vec2 sp2 = sp0 + one.yx;
    vec2 sp3 = sp0 + one.xx;
    float w0 = smoothstep(0.0, 1.0, 1.0-distance2(samplePos0, sp0));
    float w1 = smoothstep(0.0, 1.0, 1.0-distance2(samplePos0, sp1));
    float w2 = smoothstep(0.0, 1.0, 1.0-distance2(samplePos0, sp2));
    float w3 = smoothstep(0.0, 1.0, 1.0-distance2(samplePos0, sp3));
    return (
    w0 * rnd24(sp0)
    + w1 * rnd24(sp1)
    + w2 * rnd24(sp2)
    + w3 * rnd24(sp3)
    ) /(w0+w1+w2+w3);
}

vec4 perlin(vec2 uv, int iterations, vec2 center){
    vec4 v = vec4(0.0);
    float l = 1.0;
    float lm = 0.62;
    float mv = 1.0;
    float mm = 0.617;
    float t=myTime*0.0005;
    for (int i=1; i<iterations; i++){
        v += mv*(rand24l(uv+float(i)*0.1+center*0.2, l)-0.34);
        uv -= center;
        float a = t+float(i)*0.2+smoothstep(0.0, 4.0, 4.0-length(uv))*sin(t*100.0)*0.1;

        uv*=mat2(cos(a),sin(a),-sin(a),cos(a));
        uv += center;
        mv *= mm;
        l *= lm;
    }
    return v;
}

float avg3(vec4 v) {
    return (v.x+v.y+v.z)/3.0;
}

#define EPS 0.0005
vec2 curl(vec2 uv, int iterations, vec2 center) {
    vec2 eps = vec2(EPS,0.0);
    return vec2(
        (avg3(perlin(uv-eps.yx, iterations, center)) - avg3(perlin(uv+eps.yx, iterations, center))),
                -(avg3(perlin(uv-eps.xy, iterations, center)) - avg3(perlin(uv+eps.xy, iterations, center)))
    )/(2.0*EPS);
}

void mainImage( out vec4 fragColor, in vec2 fragCoord )
{
    vec2 center = vec2(myTime*0.025,0.0);
    vec2 suv = 4.50*(fragCoord-iResolution.xy*0.5)/iResolution.yy + myTime*0.0;
    suv *= 1.2*mat2(cos(myTime*0.02), sin(myTime*0.05), -sin(myTime*0.05), cos(myTime*0.02));
    vec2 uv = suv+center;

    vec2 crl = curl(uv, 12, center);
    vec4 p = perlin(uv, 8, center);
    float c = smoothstep(0.0, 6.0, length(crl));

    float r = length(suv);

    vec4 color = mix(p.xyzw*0.65, p*1.7+0.1, c);

    float saturation = 1.0-smoothstep(1.7, 3.0, r);
    saturation += (length(color)+c)*0.4*(1.0-smoothstep(1.7, 5.0, r));

    fragColor = mix(vec4(avg3(color)*vec4(0.75,1.0,0.75,0.0)),
                    color,
                    saturation)
    * smoothstep(0.25, 0.7, r + r*length(crl)*0.1);

    fragColor = mix(vec4(0.01,0.025,0.045,0.0),
                    fragColor,
                    smoothstep(0.0, 0.12, avg3(fragColor)));
}
