/*
 *      Merry Christmas!     by @kishimisu (2023)
 */

#define s smoothstep(.3, 1., M.y

void mainImage( out vec4 E, vec2 F ) {

    vec2   X         = iResolution.xy,
    M       = (F+F-X) / X.y / .45,
                     A     ; float
                     S   = length(M),

                     T         = iTime * .5,
                     R       ;
                     for (      E     *= R, M.x = abs(M.x); R++ < 8.;
                          E   += .004/abs(sin(length( A = fract((M-vec2(0,1))*(1.5 + R*.1)
                          * mat2(cos(vec4(0,33,11,0) - T*.05))) -.5 )
                          * exp(length(A)*1.5 - S) * 7. + sin(T)*.05) / 8.
                          - .3 * s*.6 + M.x + 1.4 + sin(M.y*13.+3.)*.1 - 2.*s + 2.2)))
* (1. + cos(R*.5 + S*5. -T*4. + vec4(0,1,2,0))));
}
