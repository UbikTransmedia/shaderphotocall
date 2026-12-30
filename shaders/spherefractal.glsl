void mainImage(out vec4 o, vec2 u) {
    vec3 r = iResolution, O, p;
    float d, c = 1., i, f;
    for (O.z = .5 * iTime; i++ < 32. && c > 1e-3; d += c, O += c * normalize(vec3(u+u, r.y) - r))
        for (p = O, c = -i, f = 1.; f < 1e2; f += f) // metaglsl 279 -> 273
            c = max(c, (.5 - length(fract(p * f + .5) - .5)) / f),
            p.xy *= sqrt(.5) * mat2(1, -1, 1, 1);
        o = cos(8.*d+vec4(.4, .2, 0, 0));
}
