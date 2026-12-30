// Título: Truchet
// Cada baldosa lleva dos cuartos de círculo y se voltea al azar: salen caminos sin fin.

float azar(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 p = fragCoord / iResolution.y * 8.0 + iTime * vec2(0.4, 0.25);
    vec2 id = floor(p);
    vec2 f = fract(p);
    if (azar(id) > 0.5) f.x = 1.0 - f.x;

    float d = min(abs(length(f) - 0.5), abs(length(f - 1.0) - 0.5));
    float linea = 1.0 - smoothstep(0.08, 0.11, d);

    vec3 tinte = 0.5 + 0.5 * cos(0.4 * (p.x + p.y) + iTime + vec3(0.0, 2.0, 4.0));
    vec3 col = mix(vec3(0.07, 0.07, 0.1), tinte, linea);

    fragColor = vec4(col, 1.0);
}
