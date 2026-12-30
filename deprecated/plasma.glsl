// Título: Plasma
// Suma de senos en varias direcciones, pasada por una paleta de cosenos.

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 p = (2.0 * fragCoord - iResolution.xy) / iResolution.y;
    float t = iTime * 0.6;

    float v = sin(p.x * 3.0 + t);
    v += sin(3.0 * (p.x * sin(t * 0.5) + p.y * cos(t * 0.33)) + t);
    vec2 c = p + vec2(sin(t * 0.2), cos(t * 0.3));
    v += sin(sqrt(dot(c, c) * 9.0 + 1.0) + t);

    vec3 col = 0.5 + 0.5 * cos(3.14159 * v + vec3(0.0, 2.1, 4.2));
    fragColor = vec4(col, 1.0);
}
