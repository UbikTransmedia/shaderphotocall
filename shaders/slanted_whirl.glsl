// https://www.shadertoy.com/view/4djSRW
float h11(float p)
{
    p = fract(p * .1031);
    p *= p + 33.33;
    p *= p + p;
    return fract(p);
}

// https://www.shadertoy.com/view/MsXGDj
float catrom(float t)
{
    float f = floor(t),
    x = t - f;
    float v0 = h11(f), v1 = h11(f+1.), v2 = h11(f+2.), v3 = h11(f+3.);
    float c2 = -.5 * v0	+ 0.5*v2;
    float c3 = v0		- 2.5*v1 + 2.0*v2 - 0.5*v3;
    float c4 = -.5 * v0	+ 1.5*v1 - 1.5*v2 + 0.5*v3;
    return(((c4 * x + c3) * x + c2) * x + v1);
}

// from iq
float seg( in vec2 p, in vec2 a, in vec2 b )
{
    vec2 pa = p-a, ba = b-a;
    float h = clamp( dot(pa,ba)/dot(ba,ba), 0.0, 1.0 );
    return length( pa - ba*h );
}

#define cro(a,b) ( (a).x*(b).y - (a).y*(b).x )
vec2 intersect(vec2 a0, vec2 a1, vec2 b0, vec2 b1)
{
    return b0 - (b1-b0) * cro(b0-a0,a1-a0) / cro(b1-b0,a1-a0);
}

void mainImage( out vec4 o, vec2 u )
{
    o *= 0.;
    vec2 R = iResolution.xy;
    u /= R.y;

    // quad corners
    vec2 TL = vec2(0, 1);
    vec2 TR = vec2(R.x/R.y, 1);
    vec2 BL = vec2(0,0);
    vec2 BR = vec2(R.x/R.y,0);

    float id;
    float t = iTime/2.;

    // try i < 2. to see how it works
    bool shade = true;
    for (float i=1.; i < 9.; i++)
    {
        t += 8.*h11(id);

        float E = 5.;
        float e = .4*(h11(id)-.5);
        float c = 6.*catrom(t-100.);
        #define f(x) clamp(.51*tanh(c*catrom(t+x)),0.,.5)
        float mtl = f(0.*E);
        float mbl = f(0.*E+e);
        float mtr = f(1.*E);
        float mbr = f(1.*E+e);
        float mlt = f(2.*E);
        float mrt = f(2.*E+e);
        float mlb = f(3.*E);
        float mrb = f(3.*E+e);

        // 8 points, one on each half-edge of quad
        vec2 tl = mix(TL, TR, mtl);
        vec2 bl = mix(BL, BR, mbl);
        vec2 tr = mix(TR, TL, mtr);
        vec2 br = mix(BR, BL, mbr);
        vec2 lt = mix(TL, BL, mlt);
        vec2 rt = mix(TR, BR, mrt);
        vec2 lb = mix(BL, TL, mlb);
        vec2 rb = mix(BR, TR, mrb);

        // find intersections to get corners of middle quad
        vec2 ptl = intersect(tl,bl,lt,rt);
        vec2 ptr = intersect(tr,br,lt,rt);
        vec2 pbl = intersect(tl,bl,lb,rb);
        vec2 pbr = intersect(tr,br,lb,rb);

        // get corners of quad containing u
        float j;
        if (cro(u-br,tr-br)>0. && cro(u-pbr,pbr-rb)>0.)
        {
            TL = tr; TR = TR; BL = pbr; BR = rb; j = 1.;
        }
        else if (cro(u-lt,rt-lt)<0.)
        {
            TL = TL; TR = tr; BL = lt; BR = ptr; j = 2.;
        }
        else if (cro(u-bl,tl-bl)<0.)
        {
            TL = lt; TR = ptl; BL = BL; BR = bl; j = 3.;
        }
        else if (cro(u-rb,lb-rb)<0.)
        {
            TL = pbl; TR = rb; BL = bl; BR = BR; j = 4.;
        }
        else
        {
            TL = ptl; TR = ptr; BL = pbl; BR = pbr; j = 5.;
        }

        id += j/i;

        if (i>=3. && h11(id) < .16) shade = false;
        if (i>=7. && h11(id) < .5) break;
    }
    float a = ((TL.y*TR.x+TR.y*BR.x+BR.y*BL.x+BL.y*TL.x)
    -(TL.x*TR.y+TR.x*BR.y+BR.x*BL.y+BL.x*TL.y))/2.;
    a = min(sqrt(a),
            min(length((TL+TR)/2.-(BL+BR)/2.),
                length((TL+BL)/2.-(TR+BR)/2.)));

    o = mix(vec4(1,0,0,0),vec4(1),.5+.5*cos(h11(id)*2.));
    o.gb = pow(o.gb,vec2(.6,1.8));

    float d = min(min(seg(u,TL,TR), seg(u,TR,BR)),
                  min(seg(u,BR,BL), seg(u,BL,TL)));

    float e = 1./R.y;
    float k = e/4.;
    float d2 = min(min(seg(u-k,TL,TR), seg(u-k,TR,BR)),
                   min(seg(u-k,BR,BL), seg(u-k,BL,TL)));

    d = abs(d-1.3*e);
    o = mix(o,vec4(.1,.2,.35,0), smoothstep(-e,e,d-1.3*e));
    o = mix(o, vec4(.2), .2*smoothstep(e,-e,abs(d2)-e));
    o = .2+pow(o,vec4(1.3,1.6,1.5,0));
    o = mix(o,.18*o, exp(-125.*a));
    if (h11(id+1.)<.2) o=o.grba;//
    if (!shade) o = vec4(o.r+o.g+o.b)/5.;
}
