// Título: Metabolas
// Cada bola aporta 1/distancia² a un campo; donde el campo pasa de 1, hay materia.

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 p = (2.0 * fragCoord - iResolution.xy) / iResolution.y;

    float campo = 0.0;
    for (int i = 0; i < 7; i++) {
        float f = float(i);
        vec2 c = vec2(sin(iTime * (0.30 + 0.11 * f) + f * 1.7),
                      cos(iTime * (0.40 + 0.07 * f) + f * 2.3)) * vec2(1.2, 0.7);
        vec2 d = p - c;
        campo += 0.035 / max(dot(d, d), 1e-4);
    }

    float dentro = smoothstep(0.95, 1.0, campo);
    vec3 relleno = 0.5 + 0.5 * cos(campo * 2.0 + iTime + vec3(0.0, 2.0, 4.0));
    vec3 col = mix(vec3(0.02, 0.0, 0.08), relleno, dentro);
    col += 0.25 * vec3(0.2, 0.5, 1.0) * smoothstep(0.3, 1.0, campo) * (1.0 - dentro);   // halo

    fragColor = vec4(col, 1.0);
}
