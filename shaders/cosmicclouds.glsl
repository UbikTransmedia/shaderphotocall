// Cosmic Clouds
// By Noztol assisted by Gemini 4.0 Carbon

#define PI 3.14159265359
#define SPEED 1.0   // Set to 0.0 for a static illustration

// --- Noise & Paper Grain ---
float hash21(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

float vnoise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash21(i),                  hash21(i + vec2(1.0, 0.0)), f.x),
               mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
    float v = 0.0;
    float a = 0.5;
    mat2 m = mat2(0.8, 0.6, -0.6, 0.8);
    for (int i = 0; i < 4; i++) {
        v += a * vnoise(p);
        p = m * p * 2.03;
        a *= 0.5;
    }
    return v;
}

vec3 paperTex(vec3 col, vec2 p, float amt) {
    float n1 = vnoise(p * 110.0);
    float n2 = fbm(p * 28.0);
    float grain = (n1 * 0.55 + n2 * 0.45) - 0.5;
    return clamp(col * (1.0 + amt * grain) + amt * 0.18 * grain, 0.0, 1.0);
}

// --- 2D SDF Primitives & Compositing ---
mat2 rot(float a) {
    float s = sin(a), c = cos(a);
    return mat2(c, -s, s, c);
}

float sdStar5(vec2 p, float r, float rf) {
    const vec2 k1 = vec2(0.809016994375, -0.587785252292);
    const vec2 k2 = vec2(-k1.x, k1.y);
    p.x = abs(p.x);
    p -= 2.0 * max(dot(k1, p), 0.0) * k1;
    p -= 2.0 * max(dot(k2, p), 0.0) * k2;
    p.x = abs(p.x);
    p.y -= r;
    vec2 ba = rf * vec2(-k1.y, k1.x) - vec2(0.0, 1.0);
    float h = clamp(dot(p, ba) / dot(ba, ba), 0.0, r);
    return length(p - ba * h) * sign(p.y * ba.x - p.x * ba.y);
}

// Two-pass paper shadow + subtle cut-edge bevel highlight
vec3 compositePaper(vec3 bg, float d, float ds, vec3 fillCol, float blur, float sBlur, float sDark) {
    bg = mix(bg, bg * (1.0 - sDark), smoothstep(sBlur, -sBlur, ds));
    vec3 rimCol = fillCol + 0.055 * smoothstep(blur * 3.5, 0.0, abs(d));
    return mix(bg, rimCol, smoothstep(blur, -blur, d));
}

// --- Scalloped Cloud-Hill SDF ---
float sdScallopHill(vec2 p, float ridgeY, float scale, float scroll, float variant) {
    vec2 op = vec2(p.x * scale + scroll, (p.y - ridgeY) * scale);

    float r1 = mix(0.41, 0.45, variant);
    float r2 = mix(0.35, 0.39, 1.0 - variant);

    float d1 = length(vec2(fract(op.x) - 0.5, op.y)) - r1;
    float d2 = length(vec2(fract(op.x + 0.5) - 0.5, op.y + 0.05)) - r2;
    float d3 = length(vec2((fract(op.x * 0.5 + 0.25) - 0.5) * 2.0, op.y + 0.16)) - 0.57;

    float puffs = min(min(d1, d2), d3);
    float solidBelow = op.y + 0.05;
    return min(puffs, solidBelow) / scale;
}

vec3 drawHillLayer(vec2 p, vec3 c, float ridgeY, float scale, float scroll, float variant, vec3 paperColor) {
    float t = iTime * SPEED;
    vec2 shOff = vec2(-0.006, 0.014);
    float d  = sdScallopHill(p, ridgeY, scale, scroll + t * 0.08, variant);
    float ds = sdScallopHill(p - shOff, ridgeY, scale, scroll + t * 0.08, variant);

    vec3 col = paperColor * (0.85 + 0.22 * clamp((p.y - ridgeY) * 3.0 + 0.7, 0.0, 1.2));
    col = paperTex(col, p + vec2(variant * 3.1, scroll * 0.2), 0.16);
    return compositePaper(c, d, ds, col, 0.0025, 0.024, 0.48);
}

// --- Celestial Elements ---
vec3 drawSky(vec2 p, vec2 fragCoord) {
    vec3 col = mix(vec3(0.035, 0.035, 0.09), vec3(0.06, 0.045, 0.13), smoothstep(0.2, 1.0, p.y));

    // Diagonal Milky Way nebula band
    vec2 nebUV = rot(-0.55) * (p - vec2(0.82, 0.78));
    float band = exp(-nebUV.x * nebUV.x * 16.0) * smoothstep(0.35, 1.0, p.y);
    float dust = fbm(p * 5.5 + vec2(1.2, 3.4));
    col += vec3(0.11, 0.16, 0.34) * band * dust * 1.4;
    col += vec3(0.22, 0.08, 0.24) * fbm(p * 4.0 + 5.0) * smoothstep(0.3, 0.85, p.y) * 0.45;

    // Distant tiny warm spiral galaxy
    vec2 gq = rot(0.6) * (p - vec2(0.62, 0.77)) * vec2(1.0, 2.4);
    float gr = length(gq);
    col += vec3(0.85, 0.45, 0.35) * exp(-gr * 48.0) * 0.7;

    // Multi-layer starfield
    vec2 sg = floor(fragCoord * 0.5);
    float h = hash21(sg);
    if (h > 0.988) {
        vec2 f = fract(fragCoord * 0.5) - 0.5;
        float twinkle = 0.65 + 0.35 * sin(iTime * SPEED * 2.5 + h * 100.0);
        float star = smoothstep(0.45, 0.0, length(f)) * twinkle;
        vec3 sCol = mix(vec3(0.8, 0.88, 1.0), vec3(1.0, 0.85, 0.65), fract(h * 73.1));
        col += sCol * star * smoothstep(0.25, 0.55, p.y);
    }

    // Larger crisp 4-point glint stars
    vec2 bgGrid = floor(p * 18.0);
    float bh = hash21(bgGrid + 19.7);
    if (bh > 0.93 && p.y > 0.42) {
        vec2 gv = fract(p * 18.0) - 0.5 - 0.25 * (vec2(hash21(bgGrid), hash21(bgGrid + 4.2)) - 0.5);
        float glint = exp(-length(gv) * 18.0) + 0.5 * exp(-abs(gv.x) * 45.0 - abs(gv.y) * 8.0)
        + 0.5 * exp(-abs(gv.y) * 45.0 - abs(gv.x) * 8.0);
        col += vec3(1.0, 0.96, 0.85) * clamp(glint, 0.0, 1.0) * 0.75;
    }
    return col;
}

vec3 drawSmallSphere(vec2 p, vec3 c, vec2 pos, float rad, vec3 baseCol) {
    vec2 sh = vec2(0.008, -0.012);
    float d  = length(p - pos) - rad;
    float ds = length(p - pos - sh) - rad;
    vec2 q = (p - pos) / rad;
    float light = clamp(0.65 - 0.35 * q.x + 0.35 * q.y, 0.25, 1.15);
    vec3 col = paperTex(baseCol * light, p * 1.6, 0.22);
    return compositePaper(c, d, ds, col, 0.002, 0.018, 0.45);
}

vec3 drawVortexMoonStar(vec2 p, vec3 c) {
    float t = iTime * SPEED;
    vec2 center = vec2(0.365, 0.80);
    vec2 q = p - center;
    float r = length(q);
    float a = atan(q.y, q.x);

    // Dark concentric paper vortex
    float swirlWave = sin(r * 95.0 - a * 2.0 - t * 0.6);
    float dVortex = r - (0.215 + 0.004 * sin(a * 5.0 + r * 20.0));
    float dsVortex = length(q - vec2(0.012, -0.015)) - 0.215;

    vec3 vCol = mix(vec3(0.05, 0.08, 0.13), vec3(0.13, 0.20, 0.27), 0.5 + 0.5 * swirlWave);
    vCol *= smoothstep(0.01, 0.18, r) * 0.7 + 0.3;
    vCol = paperTex(vCol, p, 0.2);
    c = compositePaper(c, dVortex, dsVortex, vCol, 0.003, 0.025, 0.55);

    // Golden Crescent Moon
    vec2 mq = q - vec2(-0.025, -0.02);
    vec2 msh = vec2(0.008, -0.010);
    float dMoon  = max(length(mq) - 0.112, -(length(mq - vec2(0.036, 0.030)) - 0.096));
    float dsMoon = max(length(mq - msh) - 0.112, -(length(mq - msh - vec2(0.036, 0.030)) - 0.096));
    vec3 goldCol = paperTex(vec3(0.95, 0.76, 0.12), p * 1.5, 0.20);
    c = compositePaper(c, dMoon, dsMoon, goldCol, 0.002, 0.014, 0.55);

    // Golden 5-Pointed Paper Star
    vec2 sq = rot(-0.18 + 0.05 * sin(t * 0.8)) * (q - vec2(0.005, 0.025));
    vec2 sqs = rot(-0.18 + 0.05 * sin(t * 0.8)) * (q - vec2(0.013, 0.015));
    float dStar  = sdStar5(sq, 0.068, 0.46) - 0.004;
    float dsStar = sdStar5(sqs, 0.068, 0.46) - 0.004;
    vec3 starCol = paperTex(vec3(0.98, 0.80, 0.14), p * 1.8 + 2.0, 0.22);
    c = compositePaper(c, dStar, dsStar, starCol, 0.002, 0.014, 0.55);

    // Flanking small pink textured moons
    c = drawSmallSphere(p, c, vec2(0.16, 0.87), 0.024, vec3(0.84, 0.46, 0.54));
    c = drawSmallSphere(p, c, vec2(0.55, 0.88), 0.022, vec3(0.86, 0.48, 0.56));
    return c;
}

vec3 drawRingedPlanet(vec2 p, vec3 c, vec2 pos, float rad, float tilt) {
    vec2 q  = rot(tilt) * (p - pos);
    vec2 qs = rot(tilt) * (p - pos - vec2(0.008, -0.012));

    float er  = length(vec2(q.x * 0.42, q.y * 1.55));
    float ers = length(vec2(qs.x * 0.42, qs.y * 1.55));
    float dRing  = abs(er - rad * 0.86) - rad * 0.16;
    float dsRing = abs(ers - rad * 0.86) - rad * 0.16;

    float ringBands = 0.78 + 0.22 * sin(er / rad * 45.0);
    vec3 ringCol = paperTex(vec3(0.76, 0.62, 0.44) * ringBands, p * 2.0, 0.18);

    if (q.y > 0.0) {
        c = compositePaper(c, dRing, dsRing, ringCol * 0.85, 0.002, 0.012, 0.4);
    }

    float dBody  = length(q) - rad;
    float dsBody = length(qs) - rad;
    float bands = sin(q.y / rad * 11.0 + 0.4 * vnoise(q * 40.0));
    vec3 bodyCol = mix(vec3(0.78, 0.58, 0.34), vec3(0.92, 0.78, 0.54), 0.5 + 0.5 * bands);
    bodyCol *= clamp(0.8 - 0.3 * (q.x / rad) + 0.25 * (q.y / rad), 0.35, 1.15);
    bodyCol = paperTex(bodyCol, p * 1.7, 0.18);
    c = compositePaper(c, dBody, dsBody, bodyCol, 0.002, 0.015, 0.45);

    if (q.y <= 0.0) {
        c = compositePaper(c, dRing, dsRing, ringCol, 0.002, 0.010, 0.35);
    }
    return c;
}

vec3 drawJupiter(vec2 p, vec3 c, vec2 pos, float rad, float tilt) {
    vec2 q  = rot(tilt) * (p - pos);
    vec2 qs = rot(tilt) * (p - pos - vec2(0.008, -0.012));

    float dBody  = length(q) - rad;
    float dsBody = length(qs) - rad;

    vec2 uv = q / rad;
    float z = sqrt(max(0.0, 1.0 - dot(uv, uv)));
    float lon = atan(uv.x, max(z, 0.05));

    // Great Red Spot coordinates in southern hemisphere
    vec2 spotCenter = vec2(0.20, -0.26);
    vec2 dSpotVec = (uv - spotCenter) / vec2(0.32, 0.20);
    float spotDist = length(dSpotVec);

    // Smoothly deflect cloud bands around the Great Red Spot + subtle eddy turbulence
    float deflect = 0.38 * (uv.y - spotCenter.y) * exp(-spotDist * spotDist * 1.5);
    float turb = 0.045 * fbm(vec2(lon * 3.2, uv.y * 8.5) + 2.3);
    float lat = uv.y + deflect + turb;

    // Classic Jupiter cream zones & terracotta/ochre belts
    vec3 cream = vec3(0.94, 0.88, 0.75);
    vec3 ochre = vec3(0.83, 0.62, 0.39);
    vec3 rust  = vec3(0.69, 0.33, 0.19);
    vec3 polar = vec3(0.46, 0.40, 0.36);

    float bandPattern = sin(lat * 15.0);
    vec3 bodyCol = mix(ochre, cream, smoothstep(-0.4, 0.4, bandPattern));

    // Prominent North & South Equatorial Belts
    float neb = exp(-pow((lat - 0.18) * 10.5, 2.0));
    float seb = exp(-pow((lat + 0.24) * 9.5, 2.0));
    bodyCol = mix(bodyCol, rust, clamp(neb * 0.85 + seb * 0.9, 0.0, 1.0));

    // Polar shading
    bodyCol = mix(bodyCol, polar, smoothstep(0.62, 0.98, abs(uv.y)));

    // Great Red Spot with pale cream collar
    float collar = smoothstep(1.35, 1.0, spotDist) * smoothstep(0.75, 1.05, spotDist);
    bodyCol = mix(bodyCol, cream, collar * 0.65);
    float spotMask = smoothstep(1.0, 0.50, spotDist);
    vec3 spotCol = vec3(0.80, 0.26, 0.15) * (0.86 + 0.14 * sin(spotDist * 14.0));
    bodyCol = mix(bodyCol, spotCol, spotMask);

    // Directional paper-sphere shading + cardstock grain
    float light = clamp(0.80 - 0.28 * uv.x + 0.25 * uv.y, 0.35, 1.12);
    bodyCol = paperTex(bodyCol * light, p * 1.8, 0.18);

    return compositePaper(c, dBody, dsBody, bodyCol, 0.002, 0.016, 0.45);
}

// --- Giant Ornate Wavy-Rayed Mosaic Sun ---
vec3 drawMosaicSun(vec2 p, vec3 c, vec2 sunPos, float scale) {
    float t = iTime * SPEED;
    vec2 q = (p - sunPos) / scale;
    vec2 qs = (p - sunPos - vec2(0.010, -0.014) * scale) / scale;

    float r = length(q);
    float a = atan(q.y, q.x) + t * 0.025;

    const float N = 34.0;
    float sector = 2.0 * PI / N;
    float wave = 0.042 * sin((r - 0.16) * 44.0 - t * 1.2);
    float localA = mod(a + wave + 0.5 * sector, sector) - 0.5 * sector;
    float arcDist = abs(localA) * r;

    float tRay = clamp((r - 0.155) / (0.295 - 0.155), 0.0, 1.0);
    float halfW = (0.5 * sector * 0.162) * (1.0 - pow(tRay, 0.85));
    float dRays = max(max(arcDist - halfW, r - 0.295), 0.145 - r);
    float dDisc = r - 0.164;
    float dSun  = min(dDisc, dRays) * scale;

    float rs = length(qs);
    float dsSun = (rs - 0.265) * scale;
    c = mix(c, c * 0.5, smoothstep(0.035 * scale, -0.02 * scale, dsSun));

    vec3 rayCol = mix(vec3(0.96, 0.66, 0.12), vec3(0.84, 0.42, 0.07), tRay);
    float vein = smoothstep(0.0032, 0.0008, arcDist) * smoothstep(0.95, 0.1, tRay);
    float edgeLine = smoothstep(0.0035, 0.001, abs(arcDist - halfW));
    rayCol = mix(rayCol, vec3(0.32, 0.13, 0.02), 0.65 * max(vein, edgeLine));
    rayCol = paperTex(rayCol, p * 1.5, 0.18);

    float ringIdx = floor(r * 135.0);
    float ringF = fract(r * 135.0);
    float tiles = max(8.0, floor(ringIdx * 6.283));
    float tileF = fract((a / (2.0 * PI)) * tiles);
    float bead = smoothstep(0.10, 0.28, ringF) * smoothstep(0.94, 0.76, ringF)
    * smoothstep(0.10, 0.28, tileF) * smoothstep(0.94, 0.76, tileF);

    vec3 discBase = mix(vec3(0.92, 0.48, 0.06), vec3(1.0, 0.80, 0.16), smoothstep(0.0, 0.13, r));
    discBase = mix(discBase, vec3(0.95, 0.55, 0.08), smoothstep(0.12, 0.164, r));
    float accentRings = smoothstep(0.004, 0.001, abs(r - 0.162))
    + 0.5 * smoothstep(0.004, 0.001, abs(r - 0.115))
    + 0.4 * smoothstep(0.004, 0.001, abs(r - 0.072));
    vec3 discCol = mix(discBase * 0.68, discBase * 1.06, bead);
    discCol = mix(discCol, vec3(0.38, 0.15, 0.02), clamp(accentRings, 0.0, 1.0) * 0.75);
    discCol = paperTex(discCol, p * 2.0, 0.12);

    vec3 sunCol = mix(rayCol, discCol, smoothstep(0.002, -0.002, dDisc * scale));
    c = mix(c, sunCol, smoothstep(0.0022, -0.0022, dSun));
    return c;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    float aspect = iResolution.x / iResolution.y;
    vec2 p = vec2((uv.x - 0.5) * aspect + 0.8889, uv.y);

    // 1. Space Sky, Nebula & Stars
    vec3 c = drawSky(p, fragCoord);

    // 2. Upper-Left Vortex, Crescent Moon & Star
    c = drawVortexMoonStar(p, c);

    // 3. Mid-Space Saturn, Background Jupiter & Top-Right Moon
    c = drawRingedPlanet(p, c, vec2(0.755, 0.69), 0.046, -0.46);
    c = drawJupiter(p, c, vec2(0.925, 0.865), 0.034, -0.18);
    c = drawSmallSphere(p, c, vec2(1.56, 0.86), 0.032, vec3(0.88, 0.83, 0.68));

    // 4. Back Scalloped Hill Layers (Behind the Giant Sun)
    float hBackRed = 0.66 - 0.25 * smoothstep(0.0, 1.05, p.x) + 0.22 * smoothstep(1.20, 1.78, p.x);
    vec3 backRedCol = mix(vec3(0.48, 0.04, 0.10), vec3(0.76, 0.36, 0.18), smoothstep(1.15, 1.65, p.x));
    c = drawHillLayer(p, c, hBackRed, 5.2, 0.3, 0.2, backRedCol);

    float hPlum = 0.58 - 0.20 * smoothstep(0.0, 0.95, p.x) + 0.16 * smoothstep(1.25, 1.78, p.x);
    vec3 plumCol = mix(vec3(0.22, 0.05, 0.22), vec3(0.46, 0.04, 0.32), smoothstep(0.55, 1.05, p.x));
    plumCol = mix(plumCol, vec3(0.38, 0.05, 0.12), smoothstep(1.25, 1.60, p.x));
    c = drawHillLayer(p, c, hPlum, 6.0, 1.7, 0.7, plumCol);

    // 5. Giant Mosaic Sun (Unobstructed)
    c = drawMosaicSun(p, c, vec2(1.26, 0.645), 1.0);

    // 6. Mid & Front Sweeping Scalloped Cloud-Hills
    float hOchre = 0.50 - 0.22 * smoothstep(0.05, 0.95, p.x) + 0.18 * smoothstep(1.25, 1.78, p.x);
    vec3 ochreCol = mix(vec3(0.72, 0.55, 0.22), vec3(0.68, 0.58, 0.46), smoothstep(1.1, 1.5, p.x));
    c = drawHillLayer(p, c, hOchre, 6.4, 3.1, 0.4, ochreCol);

    float hOrange = 0.43 - 0.19 * smoothstep(0.0, 1.0, p.x) + 0.12 * smoothstep(1.35, 1.78, p.x);
    c = drawHillLayer(p, c, hOrange, 7.2, 4.6, 0.8, vec3(0.80, 0.35, 0.14));

    float hMaroon = 0.06 + 0.22 * smoothstep(0.90, 1.78, p.x);
    c = drawHillLayer(p, c, hMaroon, 7.4, 2.2, 0.3, vec3(0.36, 0.09, 0.14));

    float hCream = 0.35 - 0.27 * smoothstep(0.0, 1.12, p.x) - 0.12 * smoothstep(1.12, 1.45, p.x);
    c = drawHillLayer(p, c, hCream, 6.8, 5.4, 0.5, vec3(0.90, 0.81, 0.63));

    // Subtle paper vignette
    c *= 0.92 + 0.08 * smoothstep(0.0, 0.45, uv.x * (1.0 - uv.x) * 4.0);

    fragColor = vec4(pow(clamp(c, 0.0, 1.0), vec3(0.95)), 1.0);
}
