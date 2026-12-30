// Título: Caleidoscopio
// El ángulo se pliega en ocho sectores espejados y dentro se itera un pliegue fractal.

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 p = (2.0 * fragCoord - iResolution.xy) / iResolution.y;

    float r = length(p);
    float sector = 6.28318 / 8.0;
    float a = atan(p.y, p.x) + iTime * 0.1;
    a = abs(mod(a, sector) - sector * 0.5);
    p = r * vec2(cos(a), sin(a));

    vec2 desvio = vec2(0.9 + 0.2 * sin(iTime * 0.30), 0.6 + 0.2 * cos(iTime * 0.23));
    vec3 col = vec3(0.0);
    for (int i = 0; i < 5; i++) {
        p = abs(p) / max(dot(p, p), 1e-4) - desvio;
        vec3 tinte = 0.5 + 0.5 * cos(float(i) * 1.2 + iTime * 0.5 + vec3(0.0, 2.0, 4.0));
        col += tinte * 0.015 / (abs(p.y) + 0.01);
    }

    fragColor = vec4(1.0 - exp(-col), 1.0);
}
