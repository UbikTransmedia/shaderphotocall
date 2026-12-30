// Título: Ondas
// Cinco emisores en círculo; sus ondas se suman y dibujan la interferencia.

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 p = (2.0 * fragCoord - iResolution.xy) / iResolution.y;

    float v = 0.0;
    for (int i = 0; i < 5; i++) {
        float a = float(i) * 1.25664 + iTime * 0.2;
        vec2 foco = 0.8 * vec2(cos(a), sin(a));
        v += sin(length(p - foco) * 28.0 - iTime * 4.0);
    }
    v /= 5.0;

    vec3 col = mix(vec3(0.0, 0.05, 0.15), vec3(0.3, 0.9, 1.0), smoothstep(-0.6, 0.6, v));
    col += 0.4 * smoothstep(0.6, 1.0, v);   // crestas

    fragColor = vec4(col, 1.0);
}
