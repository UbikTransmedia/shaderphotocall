// Título: Túnel
// Coordenadas polares: 1/radio hace de profundidad y el ángulo de contorno.

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 p = (2.0 * fragCoord - iResolution.xy) / iResolution.y;
    p += 0.3 * vec2(sin(iTime * 0.7), cos(iTime * 0.5));

    float r = length(p);
    float a = atan(p.y, p.x);
    float fondo = 0.4 / max(r, 1e-3) + iTime * 0.8;

    float cuadros = step(0.0, sin(fondo * 8.0) * sin(a * 6.0));
    vec3 col = mix(vec3(0.05, 0.1, 0.3), vec3(1.0, 0.6, 0.2), cuadros);
    col *= smoothstep(0.0, 0.8, r);   // el fondo se pierde en la oscuridad

    fragColor = vec4(col, 1.0);
}
