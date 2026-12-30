// Título: Nubes
// Ruido fractal deformado por sí mismo dos veces (domain warping).

float azar(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float ruido(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(azar(i), azar(i + vec2(1.0, 0.0)), f.x),
               mix(azar(i + vec2(0.0, 1.0)), azar(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
    float v = 0.0;
    float amp = 0.5;
    for (int i = 0; i < 6; i++) {
        v += amp * ruido(p);
        p = mat2(1.6, 1.2, -1.2, 1.6) * p;
        amp *= 0.5;
    }
    return v;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 p = fragCoord / iResolution.y * 3.0;

    vec2 q = vec2(fbm(p + 0.10 * iTime),
                  fbm(p + vec2(5.2, 1.3) - 0.12 * iTime));
    vec2 r = vec2(fbm(p + 4.0 * q + vec2(1.7, 9.2) + 0.150 * iTime),
                  fbm(p + 4.0 * q + vec2(8.3, 2.8) - 0.126 * iTime));
    float f = fbm(p + 4.0 * r);

    vec3 col = mix(vec3(0.1, 0.12, 0.3), vec3(0.9, 0.5, 0.2), clamp(f * f * 4.0, 0.0, 1.0));
    col = mix(col, vec3(0.0, 0.2, 0.4), clamp(length(q), 0.0, 1.0));
    col = mix(col, vec3(1.0, 0.95, 0.8), clamp(r.x * r.x, 0.0, 1.0));
    col *= (f * f * f + 0.6 * f * f + 0.5 * f) * 1.8;

    fragColor = vec4(col, 1.0);
}
