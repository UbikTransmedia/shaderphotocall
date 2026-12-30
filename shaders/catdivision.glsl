// Author: bitless
// Title: Cat Division
// Thanks to Patricio Gonzalez Vivo & Jen Lowe for "The Book of Shaders" https://thebookofshaders.com/
// and Inigo Quilez (iq) for  https://iquilezles.org/www/index.htm
// and Fabrice Neyret (FabriceNeyret2) for https://shadertoyunofficial.wordpress.com/
// and whole Shadertoy community for the fun, knowledge, and inspiration.

float line;
float yP;

float TimeCicle = 10.;
vec3 pos;
vec3 size;

// Multi-Wave by  SnoopethDuckDuck
// https://www.shadertoy.com/view/mlyGWt
#define thc(a,b) tanh(a*cos(b))/tanh(a)


// Hash without Sin by Dave_Hoskins
// https://www.shadertoy.com/view/4djSRW
float hash11(float p)
{

    p = fract(p * .1031);
    p *= p + 33.33;
    p *= p + p;
    return fract(p);
}

vec2 hash22(vec2 p)
{
    vec3 p3 = fract(vec3(p.xyx) * vec3(.1031, .1030, .0973));
    p3 += dot(p3, p3.yzx+33.33);
    return fract((p3.xx+p3.yz)*p3.zy);
}


float noise( in vec2 p ) //gradient noise
{
    vec2    i = floor( p )
    ,   f = fract( p )
    ,   u = f*f*(3.-2.*f);

    return mix( mix( dot( hash22( i+vec2(0,0) ), f-vec2(0,0) ),
                     dot( hash22( i+vec2(1,0) ), f-vec2(1,0) ), u.x),
                mix( dot( hash22( i+vec2(0,1) ), f-vec2(0,1) ),
                     dot( hash22( i+vec2(1,1) ), f-vec2(1,1) ), u.x), u.y);
}



// Inigo Quilez article "Smooth minimum"
// https://iquilezles.org/articles/smin/
float smin( float a, float b, float k )
{
    k *= 4.;
    float h = max( k-abs(a-b), 0. )/k;
    return min(a,b) - h*h*k*(1./4.);
}


// Inigo Quilez article "2D distance function"
// https://iquilezles.org/articles/distfunctions2d/
float sdParabola( in vec2 pos, in float k )
{
    pos.x = abs(pos.x);

    float   p = (pos.y*k - .5)/3.
    ,   q = pos.x*k/4.
    ,   h = q*q - p*p*p
    ,   x;

    if( h>0. ) {
        float r = pow(q+sqrt(h),1./3.);
        x = r + p/r;
    }
    else    {
        float r = sqrt(p);
        x = 2.*r*cos(acos(q/(p*r))/3.);
    }

    vec2 d = pos - vec2(x,x*x)/k;
    return length(d) * sign(d.x);
}



float cat (vec2 p) //draws a cat
{
    p.y += yP;

    float   x = 0. + mix(pos.x,pos.y,pos.z)*20.
    ,   y = -4.+size.x
    ,   k = (-.5-yP)*.3;

    x += x*k; //scale on show/hide
    p.x += p.x*k;
    k = 2.;
    p.x += mix(0.,pos.x-pos.y,.5-abs(pos.z-.5))*p.y*1.5; //scew

    return -smin(-sdParabola (-p-vec2(x,y),k+size.y)
    , sdParabola(p+vec2(x,-1.5-size.z),k+size.y*.5)
    ,.01);
}

float f(vec2 p, float s) //draws a curve and a cat
{
    p*=2.;
    line = p.y
    - noise(vec2(p.x*.2+sin(iTime*.4+s)*.5,iTime*.6+s*.5))*8.*smoothstep (15.,0.,abs(p.x))
    + noise(vec2(p.x,iTime+s))*.5;
    return smin(line
    ,cat(p+vec2(0.,line*.25))
    ,.1);
}

float catEyes (vec2 p) //draws cat eyes and a nose
{

    p += vec2(
        mix(pos.x,pos.y,pos.z)*10. //cat position
        + mix(0.,pos.x-pos.y,.5-abs(pos.z-.5))*p.y*1.5 //skew
        ,yP-.3+size.z*2. + line*.2);
    p.x *=  1. + size.z;


    float f = length( //eyes
    abs(p+vec2(sin(iTime*2.)*.2,0))
    +vec2(-.3,0.+abs(sin(iTime*2.)*.05)))-.1;

    p += vec2(sin(iTime*2.)*.3,0.2); // nose positon

    float k = sin(atan(p.x,p.y)-1.6)/3.12415*12.; //nose form
    return min(f,length(p)-.15+size.z*.2+sin(k)*.025);
}


void mainImage( out vec4 O, in vec2 g)
{
    vec2  r = iResolution.xy
    , p = (g+g-r)/min(r.x,r.y)*8.;



    O=vec4(0.);


    if (max(abs(p.x),abs(p.y))<8.) {

        float ms = 25./min(r.x,r.y);

        for (float i = 4.; i > -4.; i--)
        {
            float nl = floor(p.y)+i*.5;
            float lT = iTime + hash11(nl)*1e3;

            float n = hash11(floor(lT/TimeCicle));

            pos = vec3(     n-.5
            ,   hash11(floor(lT/TimeCicle+1.))-.5
            ,   smoothstep(.4,.6,mod(lT,TimeCicle)/TimeCicle));

            yP = (1.-thc(5.,(lT+TimeCicle/2.)/TimeCicle*2.*3.1415))*4.-.5;
            size  = vec3(hash11(n)-1.5,hash11(n+.1)-.5,hash11(n+.2)*.25);

            vec2 lc = vec2(p.x,fract(p.y) - i*.5);
            float k = f(lc, nl);

            O = mix(O,vec4(0),step(k,0.)); //mask
            O = mix(O,vec4(1),smoothstep (ms,-ms,abs(k)-max(ms,.05))); //cat and line
            O = mix(O,vec4(1),smoothstep (ms,-ms,catEyes(lc))); //cat eyes
        }
    }
}
