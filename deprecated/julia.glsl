// Título: Julia
// Ejemplo de la otra convención: void main() con u_time y u_resolution.

#ifdef GL_ES
precision highp float;
#endif

uniform vec2 u_resolution;
uniform float u_time;

void main() {
    vec2 z = (2.0 * gl_FragCoord.xy - u_resolution) / u_resolution.y * 1.4;
    vec2 c = 0.7885 * vec2(cos(u_time * 0.25), sin(u_time * 0.25));

    float n = 0.0;
    for (int i = 0; i < 120; i++) {
        z = vec2(z.x * z.x - z.y * z.y, 2.0 * z.x * z.y) + c;
        if (dot(z, z) > 64.0) break;
        n += 1.0;
    }

    vec3 col = vec3(0.0);
    if (n < 119.5) {
        float s = n - log2(log2(dot(z, z))) + 3.0;
        col = 0.5 + 0.5 * cos(s * 0.25 + vec3(4.0, 4.6, 5.3));
    }
    gl_FragColor = vec4(col, 1.0);
}
