// Título: Estrellas
// Varias capas de una rejilla con una estrella por celda; cada capa se acerca y vuelve a empezar.

float azar(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;

    vec3 col = vec3(0.0);
    for (int i = 0; i < 6; i++) {
        float capa = float(i) / 6.0;
        float prof = fract(capa + iTime * 0.15);          // 0 lejos, 1 encima
        float escala = mix(18.0, 0.5, prof);
        float brillo = prof * (1.0 - smoothstep(0.9, 1.0, prof));

        vec2 p = uv * escala + capa * 37.0;
        vec2 id = floor(p);
        vec2 f = fract(p) - 0.5;
        float a = azar(id);
        vec2 sitio = (vec2(a, fract(a * 34.0)) - 0.5) * 0.7;

        float d = length(f - sitio);
        float estrella = 0.02 / max(d, 1e-3) * (1.0 - smoothstep(0.03, 0.15, d));
        col += estrella * brillo * (0.6 + 0.4 * cos(a * 40.0 + vec3(0.0, 1.0, 2.0)));
    }

    fragColor = vec4(col, 1.0);
}
