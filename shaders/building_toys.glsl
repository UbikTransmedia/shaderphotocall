void mainImage(out vec4 O, vec2 u){
    vec3  p, r = iResolution, C;
    float i, a, s, t = iTime * 2.;

    O *= a;
    while(i++ < 2e2){
        s = a + t;
        p = acos(cos(
            vec3((u + u - r.xy) / r.y * a / 4.
            * mat2(cos(vec4(0, 11, 33, 0) + t / 18.))
            + vec2(
            cos(t * .3) - cos(s * .3),
                   sin(t * .4) - sin(s * .4)
            ) * cos(t * .2) / 2., s
            )
        ));

        int j ;
        while(j++ < 2)
            p = abs(3. * p),
            p = p.x < p.y ? p.zxy : p.zyx,
            p -= vec3(3, 1, 2);

        C = .1 * cos(s * 3.14 / 8. + vec3(2, 4, 6));



        a += s = abs(length(p.xz) / 23. - .04) + 2e-5;

        O.rgb += C * C / exp(i * i / 24. * s);
    }
}


/*
 *     Damn, the code is short too !
 *                    -- msm01, 2025-09-02
 *
 */
