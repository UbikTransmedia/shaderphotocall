// Título: Esferas
// Trazado de rayos por pasos (raymarching) sobre una rejilla infinita de bolas.

float escena(vec3 p) {
    vec2 id = floor((p.xz + 2.0) / 4.0);
    vec3 q = p;
    q.xz = mod(p.xz + 2.0, 4.0) - 2.0;
    q.y -= 0.3 * sin(iTime + id.x + id.y * 1.7);
    float bola = length(q) - 1.0;
    float suelo = p.y + 1.3;
    return min(bola, suelo);
}

vec3 normal(vec3 p) {
    vec2 e = vec2(0.001, 0.0);
    return normalize(vec3(escena(p + e.xyy) - escena(p - e.xyy),
                          escena(p + e.yxy) - escena(p - e.yxy),
                          escena(p + e.yyx) - escena(p - e.yyx)));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = (2.0 * fragCoord - iResolution.xy) / iResolution.y;

    vec3 ojo = vec3(2.0 * sin(iTime * 0.2), 1.6, iTime * 1.5);
    vec3 rayo = normalize(vec3(uv, 1.5));
    float a = -0.3;   // la cámara mira un poco hacia abajo
    rayo.yz = mat2(cos(a), -sin(a), sin(a), cos(a)) * rayo.yz;

    float t = 0.0;
    for (int i = 0; i < 90; i++) {
        float d = escena(ojo + rayo * t);
        if (d < 0.001 || t > 60.0) break;
        t += d;
    }

    vec3 cielo = vec3(0.6, 0.75, 0.95) - 0.4 * rayo.y;
    vec3 col = cielo;
    if (t < 60.0) {
        vec3 p = ojo + rayo * t;
        vec3 n = normal(p);
        vec3 luz = normalize(vec3(0.6, 0.8, -0.4));

        vec3 base;
        if (p.y < -1.29) {
            base = vec3(0.9) * (0.6 + 0.4 * mod(floor(p.x) + floor(p.z), 2.0));
        } else {
            vec2 id = floor((p.xz + 2.0) / 4.0);
            base = 0.5 + 0.5 * cos(id.x * 1.3 + id.y * 2.1 + vec3(0.0, 2.0, 4.0));
        }

        // Sombra blanda: otro recorrido, esta vez hacia la luz.
        float sombra = 1.0;
        float ts = 0.05;
        for (int i = 0; i < 40; i++) {
            float h = escena(p + luz * ts);
            sombra = min(sombra, 8.0 * h / ts);
            ts += clamp(h, 0.02, 0.5);
            if (h < 0.001 || ts > 20.0) break;
        }
        sombra = clamp(sombra, 0.0, 1.0);

        float difusa = max(dot(n, luz), 0.0);
        vec3 c = base * (0.25 + 0.75 * difusa * sombra);
        c += 0.5 * sombra * pow(max(dot(reflect(rayo, n), luz), 0.0), 32.0);
        col = mix(c, cielo, 1.0 - exp(-0.0015 * t * t));   // niebla
    }

    fragColor = vec4(sqrt(clamp(col, 0.0, 1.0)), 1.0);
}
