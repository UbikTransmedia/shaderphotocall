/* "Merry Christmas!" by @kishimisu (2022) - https://www.shadertoy.com/view/mllGzB
 [ *256 chars]

 An happy christmas tree !

 */
void
mainImage
(out vec4 O,
 vec2 F) { vec2
     r=iResolution.xy;
     O *= 0.; for (float
     i=0.,y, t=iTime*.04;i
     <150.;O+=.05/abs(length
     (1.3*(F+F-r)/r.y+vec2(cos
     (i*4.+t*40.)*(y*.5+.5), y)*
     (1.+sin(y*10.)*.2))/.01+cos(t
     +i)-1.)*(y+3.)*(cos(i++/2.+vec4
     (4,1,0,0))+1.))y=sin
     (i*
     .1+
     t);}


     /* De-obfuscated version:
      *
      v oid* mainImage(out vec4 O, vec2 F) {
      vec2 r = iResolution.xy; O *= 0.;
      for (float i=0.,y, t=iTime*.04; i<150.; O +=
          .05/abs(length(1.3*(F+F-r)/r.y+
          vec2(cos(i*4.+t*40.)*(y*.5+.5),y) * (1.+sin(y*10.)*.2))
          /.01+cos(t+i)-1.)*(y+3.)*(cos(i++/2.+vec4(4,1,6,0))+1.)
          ) y = sin(i*.1+t);
      } */
