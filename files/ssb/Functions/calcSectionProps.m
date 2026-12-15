function[I,A] = calcSectionProps(tb,b1,d1,b2,d2)
% calculates moment of inertia and cross sectional area
% types 1-5
I = 0;
A = 0;
 if tb == 1
I = (b1 * d1^3) / 12;
A = b1*d1;
 elseif tb == 2
     I = (b1 * d1^3 - b2 * d2^3) / 12;
     A = b1 * d1 - b2 * d2;
 elseif tb == 3
     I = (pi * d1^4) / 64;
     A = (pi * d1^2) / 4;
 elseif tb == 4
     I = (pi * (d1^4 - d2^4)) / 64;
     A = (pi * (d1^2 - d2^2)) / 4;
 elseif tb == 5
     I = (b1 * d1^3) / 36;
     A = 0.5 * b1 * d1;
 end