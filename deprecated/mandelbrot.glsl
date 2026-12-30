// Título: Mandelbrot
// Viaje de ida y vuelta hacia un punto del borde, con coloreado suave.

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 p = (2.0 * fragCoord - iResolution.xy) / iResolution.y;
    float zoom = pow(0.5, 1.0 + 6.5 * (0.5 - 0.5 * cos(iTime * 0.15)));
    vec2 c = vec2(-0.74364, 0.13183) + p * zoom * 1.5;

    vec2 z = vec2(0.0);
    float n = 0.0;
    for (int i = 0; i < 200; i++) {
        z = vec2(z.x * z.x - z.y * z.y, 2.0 * z.x * z.y) + c;
        if (dot(z, z) > 256.0) break;
        n += 1.0;
    }

    vec3 col = vec3(0.0);
    if (n < 199.5) {
        // Restar log2(log2|z|²) quita los escalones entre iteraciones.
        float s = n - log2(log2(dot(z, z))) + 4.0;
        col = 0.5 + 0.5 * cos(3.0 + s * 0.12 + vec3(0.0, 0.6, 1.0));
    }
    fragColor = vec4(col, 1.0);
}
