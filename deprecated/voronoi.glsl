// Título: Voronoi
// Celdas: cada píxel toma el color del punto más cercano; la diferencia entre
// las dos distancias más cortas dibuja los bordes.

vec2 azar2(vec2 p) {
    return fract(sin(vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)))) * 43758.5453);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 p = fragCoord / iResolution.y * 5.0;
    vec2 celda = floor(p);
    vec2 f = fract(p);

    float d1 = 8.0;
    float d2 = 8.0;
    vec2 id = vec2(0.0);
    for (int j = -1; j <= 1; j++) {
        for (int i = -1; i <= 1; i++) {
            vec2 g = vec2(float(i), float(j));
            vec2 o = 0.5 + 0.5 * sin(iTime + 6.2831 * azar2(celda + g));
            float d = length(g + o - f);
            if (d < d1) { d2 = d1; d1 = d; id = celda + g; }
            else if (d < d2) { d2 = d; }
        }
    }

    vec3 col = 0.5 + 0.5 * cos(6.2831 * azar2(id).x + iTime * 0.2 + vec3(0.0, 1.0, 2.0));
    col *= 0.4 + 0.6 * smoothstep(0.0, 0.12, d2 - d1);
    col *= 1.0 - 0.4 * d1;

    fragColor = vec4(col, 1.0);
}
