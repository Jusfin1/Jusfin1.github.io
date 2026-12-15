function [bendstr,shearstr]= calcStresses(tb,b1,d1,b2,d2,I,A,M,V)
shearstr=0;
disfromouter=0;
if tb==1
    disfromouter=d1/2;
    shearstr=1.5*V/A;
elseif tb==2
    disfromouter=d1/2;
    Q=(b1*d1^2-b2*d2^2)/8;
    shearstr=V*Q/(I*(b1-b2));
elseif tb==3
    disfromouter=d1/2;
    shearstr=(4/3)*V/A;
elseif tb==4
    ro=d1/2;
    ri=d2/2;
    disfromouter=ro;
    shearstr=(4*V/A*3)*(ro^2*ro*ri+ri^2)/(ro^2+ri^2);
elseif tb==5
    disfromouter=2*d1/3;
    shearstr=1.5*V/A;
end
bendstr=M*disfromouter/I;
end